;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; NOMBRE: IVAN ALEJANDRO MENDOZA MENDOZA
;-----------------------------------------------------------------
;            Segmento de pila
;-----------------------------------------------------------------
pila    segment para stack 'stack'
        dw 256 dup(0)       ; Espacio para la pila
pila    ends
;-----------------------------------------------------------------
;            Segmento de datos
;-----------------------------------------------------------------
datos   segment para 'data'
; Mensajes del sistema
msgBienvenida   db 'SISTEMA DE RECONSTRUCCION DE PAQUETES IP FRAGMENTADOS',0Dh,0Ah,'$'
msgMenu         db 0Dh,0Ah,'1. Simular fragmentacion de paquete',0Dh,0Ah
                db '2. Mostrar fragmentos',0Dh,0Ah
                db '3. Reconstruir paquete',0Dh,0Ah
                db '4. Salir',0Dh,0Ah
                db 'Seleccione una opcion: $'
msgOpcionInv    db 0Dh,0Ah,'Opcion invalida. Intente nuevamente.',0Dh,0Ah,'$'
msgSimulando    db 0Dh,0Ah,'Simulando fragmentacion de paquete...',0Dh,0Ah,'$'
msgFragmentado  db 0Dh,0Ah,'Paquete fragmentado exitosamente.',0Dh,0Ah,'$'
msgNoFragmentos db 0Dh,0Ah,'No hay fragmentos para mostrar. Primero simule la fragmentacion.',0Dh,0Ah,'$'
msgNoReconst    db 0Dh,0Ah,'No hay fragmentos para reconstruir. Primero simule la fragmentacion.',0Dh,0Ah,'$'
msgReconstruido db 0Dh,0Ah,'Paquete reconstruido exitosamente.',0Dh,0Ah,'$'
msgFragmento    db 0Dh,0Ah,'Fragmento #$'
msgID           db 0Dh,0Ah,'  ID: $'
msgOffset       db 0Dh,0Ah,'  Offset: $'
msgFlags        db 0Dh,0Ah,'  Flags: $'
msgDF           db ' DF=$'
msgMF           db ' MF=$'
msgDatos        db 0Dh,0Ah,'  Datos: $'
msgPaqueteOrig  db 0Dh,0Ah,'Paquete original:',0Dh,0Ah,'$'
msgPaqueteRecon db 0Dh,0Ah,'Paquete reconstruido:',0Dh,0Ah,'$'

; Buffers para entrada
opcionBuffer    db 2, 0, 2 dup(0)    ; Buffer para opción del menú

; Datos del paquete original
paqueteOriginal db 'Este es un paquete de datos que sera fragmentado y luego reconstruido por el sistema'
longitudPaquete equ $ - paqueteOriginal

; Datos para fragmentación
MAX_FRAGMENTOS  equ 5                ; Máximo número de fragmentos
fragmentosCreados db 0               ; Contador de fragmentos creados
tamanoMTU       equ 20               ; Tamaño máximo de transmisión (simulado)
idPaquete       dw 1234              ; ID del paquete (16 bits)

; Estructura para almacenar fragmentos
; Cada fragmento tiene: ID (2 bytes), Flags (1 byte), Offset (2 bytes), Longitud (1 byte), Datos (20 bytes max)
estructuraFragmento equ 26           ; Tamaño total de la estructura
fragmentos      db MAX_FRAGMENTOS * estructuraFragmento dup(0) ; Buffer para fragmentos

; Buffer para paquete reconstruido
paqueteReconstruido db 100 dup(0)    ; Buffer para el paquete reconstruido
longitudReconstruido dw 0            ; Longitud del paquete reconstruido (CORREGIDO: db -> dw)

; Variables temporales
tempNum         dw 0                 ; Variable temporal para conversiones
tempStr         db 6 dup(0)          ; Buffer temporal para strings
datos   ends
;-----------------------------------------------------------------
;            Segmento de código
;-----------------------------------------------------------------
codigo  segment para 'code'
program proc    far
        assume  ss:pila,ds:datos,cs:codigo
        mov     ax, pila
        mov     ss, ax       
        mov     sp, offset pila
        mov     ax, datos
        mov     ds, ax        

        ; Mostrar mensaje de bienvenida
        lea     dx, msgBienvenida
        call    Escribe

MenuPrincipal:
        ; Limpiar buffer de entrada antes de mostrar menú
        call    LimpiarBufferEntrada
        
        ; Mostrar menú principal
        lea     dx, msgMenu
        call    Escribe
        
        ; Leer opción
        lea     dx, opcionBuffer
        call    LeerCadena
        
        ; Convertir opción a número
        lea     dx, opcionBuffer
        call    ConvertirDecimal
        
        ; Procesar opción (CORREGIDO: Saltos largos)
        cmp     al, 1
        jne     Not1
        jmp     SimularFragmentacion
Not1:   cmp     al, 2
        jne     Not2
        jmp     MostrarFragmentos
Not2:   cmp     al, 3
        jne     Not3
        jmp     ReconstruirPaquete
Not3:   cmp     al, 4
        jne     Not4
        jmp     Salir
Not4:
        ; Opción inválida
        lea     dx, msgOpcionInv
        call    Escribe
        jmp     MenuPrincipal

SimularFragmentacion:
        ; Mostrar mensaje
        lea     dx, msgSimulando
        call    Escribe
        
        ; Inicializar contador de fragmentos
        mov     fragmentosCreados, 0
        
        ; Calcular número de fragmentos necesarios
        mov     ax, longitudPaquete
        xor     dx, dx
        mov     bx, tamanoMTU
        div     bx                  ; AX = cociente, DX = residuo
        
        cmp     dx, 0
        je      SinResiduo
        inc     ax                  ; Si hay residuo, necesitamos un fragmento más
SinResiduo:
        ; Limitar al máximo de fragmentos
        cmp     ax, MAX_FRAGMENTOS
        jbe     NumFragmentosOK
        mov     ax, MAX_FRAGMENTOS
NumFragmentosOK:
        mov     cx, ax              ; CX = número de fragmentos
        
        ; Inicializar variables para fragmentación
        xor     si, si              ; SI = índice en paquete original
        xor     di, di              ; DI = índice en buffer de fragmentos
        xor     bx, bx              ; BX = contador de fragmentos
        
CrearFragmentos:
        ; Verificar si hemos alcanzado el máximo de fragmentos
        cmp     bl, MAX_FRAGMENTOS
        jae     FinSimulacion
        
        ; Guardar ID del paquete (2 bytes)
        mov     ax, idPaquete
        mov     word ptr [fragmentos + di], ax
        add     di, 2
        
        ; Calcular y guardar flags (1 byte)
        ; Bit 0 = Reservado (0)
        ; Bit 1 = DF (0 = puede fragmentarse)
        ; Bit 2 = MF (1 = hay más fragmentos, 0 = último fragmento)
        mov     al, 0               ; Inicializar flags
        
        ; Verificar si es el último fragmento
        mov     dx, cx
        dec     dx
        cmp     bl, dl
        je      UltimoFragmento
        or      al, 4               ; Establecer MF = 1 (bit 2)
UltimoFragmento:
        mov     byte ptr [fragmentos + di], al
        inc     di
        
        ; CORRECCIÓN CLAVE: Calcular offset correctamente
        push    bx                  ; Preservar contador de fragmentos
        mov     ax, si              ; Offset en bytes
        xor     dx, dx              ; Limpiar DX para división
        mov     bx, 8               ; Divisor (8 bytes por unidad)
        div     bx                  ; AX = cociente (offset en unidades)
        pop     bx                  ; Recuperar contador
        mov     word ptr [fragmentos + di], ax
        add     di, 2
        
        ; Calcular longitud de datos para este fragmento
        mov     ax, longitudPaquete
        sub     ax, si              ; Bytes restantes
        
        cmp     ax, tamanoMTU
        jbe     LongitudOK
        mov     ax, tamanoMTU       ; Limitar a MTU
LongitudOK:
        ; Guardar longitud (1 byte)
        mov     byte ptr [fragmentos + di], al
        inc     di
        
        ; Copiar datos del paquete original
        push    cx
        push    si                  ; Preservar SI original
        mov     cx, ax              ; CX = longitud de datos
        mov     tempNum, ax         ; Guardar para usar después
        
        xor     bx, bx              ; BX = contador para copia
CopiarDatos:
        cmp     bx, cx
        jae     FinCopiarDatos
        push    si
        add     si, bx              ; SI = offset en paquete original
        mov     al, [paqueteOriginal + si]
        pop     si
        mov     byte ptr [fragmentos + di + bx], al
        inc     bx
        jmp     CopiarDatos
        
FinCopiarDatos:
        pop     si                  ; Restaurar SI original
        
        ; Actualizar índices
        add     di, 20              ; Avanzar al siguiente fragmento (20 bytes para datos)
        add     si, tempNum         ; Avanzar en el paquete original
        
        ; Incrementar contador de fragmentos
        inc     bl
        mov     fragmentosCreados, bl
        
        pop     cx
        dec     cx
        jnz     CrearFragmentos
        
FinSimulacion:
        ; Mostrar mensaje de éxito
        lea     dx, msgFragmentado
        call    Escribe
        
        ; Limpiar buffer de entrada antes de volver al menú
        call    LimpiarBufferEntrada
        jmp     MenuPrincipal

MostrarFragmentos:
        ; Verificar si hay fragmentos
        cmp     fragmentosCreados, 0
        jne     HayFragmentos
        
        ; No hay fragmentos
        lea     dx, msgNoFragmentos
        call    Escribe
        jmp     MenuPrincipal
        
HayFragmentos:
        ; Mostrar información de cada fragmento
        xor     bx, bx              ; BX = contador de fragmentos
        xor     di, di              ; DI = índice en buffer de fragmentos
        
MostrarSiguiente:
        ; Mostrar número de fragmento
        lea     dx, msgFragmento
        call    Escribe
        
        mov     al, bl
        inc     al                  ; Mostrar 1-based
        call    EscribirNumero
        
        ; Mostrar ID
        lea     dx, msgID
        call    Escribe
        
        mov     ax, word ptr [fragmentos + di]
        call    EscribirNumero
        
        ; Mostrar offset
        lea     dx, msgOffset
        call    Escribe
        
        mov     ax, word ptr [fragmentos + di + 3]
        call    EscribirNumero
        
        ; Mostrar flags
        lea     dx, msgFlags
        call    Escribe
        
        ; Mostrar DF
        lea     dx, msgDF
        call    Escribe
        
        mov     al, byte ptr [fragmentos + di + 2]
        and     al, 2               ; Aislar bit DF
        shr     al, 1               ; Desplazar a bit 0
        call    EscribirNumero
        
        ; Mostrar MF
        lea     dx, msgMF
        call    Escribe
        
        mov     al, byte ptr [fragmentos + di + 2]
        and     al, 4               ; Aislar bit MF
        mov     cl, 2
        shr     al, cl              ; CORREGIDO: Usar CL para desplazamiento
        call    EscribirNumero
        
        ; Mostrar datos
        lea     dx, msgDatos
        call    Escribe
        
        ; Calcular dirección de los datos
        mov     al, byte ptr [fragmentos + di + 5]  ; AL = longitud de datos
        xor     ah, ah              ; AX = longitud
        mov     cx, ax
        
        ; Mostrar cada byte como carácter
        xor     si, si              ; SI = contador
MostrarDatos:
        cmp     si, cx
        jae     FinMostrarDatos
        
        push    si
        add     si, di
        add     si, 6               ; SI = offset en datos del fragmento
        mov     al, [fragmentos + si]
        pop     si
        
        push    si                  ; Preservar contador
        mov     ah, 02h             ; Función 02h: escribir carácter
        mov     dl, al              ; Carácter a mostrar
        int     21h
        pop     si                  ; Restaurar contador
        inc     si
        jmp     MostrarDatos
        
FinMostrarDatos:
        ; Avanzar al siguiente fragmento
        add     di, estructuraFragmento
        inc     bl
        cmp     bl, fragmentosCreados
        jae     FinMostrarFragmentos
        jmp     MostrarSiguiente
        
FinMostrarFragmentos:
        ; Limpiar buffer de entrada antes de volver al menú
        call    LimpiarBufferEntrada
        jmp     MenuPrincipal

ReconstruirPaquete:
        ; Verificar si hay fragmentos
        cmp     fragmentosCreados, 0
        jne     HayFragmentosRecon
        
        ; No hay fragmentos
        lea     dx, msgNoReconst
        call    Escribe
        jmp     MenuPrincipal
        
HayFragmentosRecon:
        ; Inicializar buffer de reconstrucción
        mov     cx, 100
        lea     di, paqueteReconstruido
        mov     al, 0
LimpiarBuffer:
        mov     byte ptr [di], al
        inc     di
        loop    LimpiarBuffer
        
        ; Reconstruir paquete ordenando fragmentos por offset
        mov     cl, fragmentosCreados
        xor     ch, ch
        dec     cx
        jnz     ContinuarOrdenar
        jmp     SaltarOrdenar
ContinuarOrdenar:
        
        ; Ordenar fragmentos por offset (bubble sort)
        mov     bp, offset fragmentos
        mov     ax, ds
        mov     es, ax

OrdenarExterno:
        push    cx
        xor     si, si

OrdenarInterno:
        ; Obtener offset del fragmento actual
        push    si
        add     si, 3
        mov     ax, word ptr [fragmentos + si]
        pop     si
        
        push    si
        add     si, estructuraFragmento
        add     si, 3
        mov     dx, word ptr [fragmentos + si]
        pop     si

        cmp     ax, dx
        jbe     NoIntercambiar
        
        ; Intercambiar fragmentos
        push    cx
        mov     cx, estructuraFragmento
        push    si
        push    di
        mov     di, offset tempStr
        xor     bx, bx
CopiarATemp:
        cmp     bx, cx
        jae     FinCopiarATemp
        push    si
        add     si, bx
        mov     al, [fragmentos + si]
        pop     si
        mov     [tempStr + bx], al
        inc     bx
        jmp     CopiarATemp
        
FinCopiarATemp:
        push    si
        add     si, estructuraFragmento
        xor     bx, bx
CopiarSigAActual:
        cmp     bx, cx
        jae     FinCopiarSigAActual
        push    si
        add     si, bx
        mov     al, [fragmentos + si]
        pop     si
        pop     di
        push    di
        push    si
        add     di, bx
        mov     [fragmentos + di], al
        pop     si
        pop     di
        push    di
        push    si
        inc     bx
        jmp     CopiarSigAActual
        
FinCopiarSigAActual:
        pop     si
        add     si, estructuraFragmento
        xor     bx, bx
CopiarTempASig:
        cmp     bx, cx
        jae     FinCopiarTempASig
        mov     al, [tempStr + bx]
        push    si
        add     si, bx
        mov     [fragmentos + si], al
        pop     si
        inc     bx
        jmp     CopiarTempASig
        
FinCopiarTempASig:
        pop     di
        pop     si
        pop     cx
        
NoIntercambiar:
        add     si, estructuraFragmento
        mov     al, fragmentosCreados
        xor     ah, ah
        dec     ax
        mov     bl, estructuraFragmento
        mul     bl
        cmp     si, ax
        jae     FinOrdenarInterno
        jmp     OrdenarInterno
FinOrdenarInterno:
        pop     cx
        dec     cx
        jz      SaltarOrdenar
        jmp     OrdenarExterno

SaltarOrdenar:
        ; Reconstruir paquete
        xor     si, si
        xor     di, di
        xor     bx, bx
        
ReconstruirSiguiente:
        push    di
        add     di, 5
        mov     cl, byte ptr [fragmentos + di]
        pop     di
        xor     ch, ch
        
        push    di
        add     di, 6
        xor     dx, dx
CopiarReconstruccion:
        cmp     dx, cx
        jae     FinCopiarReconstruccion
        push    di
        add     di, dx
        mov     al, byte ptr [fragmentos + di]
        pop     di
        mov     byte ptr [paqueteReconstruido + si], al
        inc     si
        inc     dx
        jmp     CopiarReconstruccion
        
FinCopiarReconstruccion:
        pop     di
        add     di, estructuraFragmento
        inc     bl
        cmp     bl, fragmentosCreados
        jb      ReconstruirSiguiente
        mov     longitudReconstruido, si
        
        ; Mostrar resultados
        lea     dx, msgReconstruido
        call    Escribe
        lea     dx, msgPaqueteOrig
        call    Escribe
        lea     si, paqueteOriginal
        mov     cx, longitudPaquete
        call    MostrarBuffer
        lea     dx, msgPaqueteRecon
        call    Escribe
        lea     si, paqueteReconstruido
        mov     cx, longitudReconstruido
        call    MostrarBuffer
        
        ; Limpiar buffer y volver al menú
        call    LimpiarBufferEntrada
        jmp     MenuPrincipal

Salir:
        mov     ah, 4Ch
        int     21h
        ret

;-----------------------------------------------------------------
; Procedimientos auxiliares
;-----------------------------------------------------------------

; Limpiar buffer de entrada
LimpiarBufferEntrada proc
    push ax
    push di
    mov di, offset opcionBuffer
    mov byte ptr [di], 2
    mov byte ptr [di+1], 0
    pop di
    pop ax
    ret
LimpiarBufferEntrada endp

FlushBuffer proc
    mov ah, 0Ch
    mov al, 00h
    int 21h
    ret
FlushBuffer endp

MostrarBuffer proc
    push ax
    push bx
    push cx
    push dx
    push si
    xor bx, bx
MostrarBufferLoop:
    cmp bx, cx
    jae FinMostrarBuffer
    mov dl, [si + bx]
    mov ah, 02h
    int 21h
    inc bx
    jmp MostrarBufferLoop
FinMostrarBuffer:
    mov dl, 0Dh
    mov ah, 02h
    int 21h
    mov dl, 0Ah
    int 21h
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
MostrarBuffer endp

EscribirNumero proc
    push ax
    push bx
    push cx
    push dx
    push si
    lea si, tempStr
    add si, 5
    mov byte ptr [si], 0
    mov bx, 10
    mov cx, 0
ConvertirLoop:
    dec si
    xor dx, dx
    div bx
    add dl, '0'
    mov [si], dl
    inc cx
    test ax, ax
    jnz ConvertirLoop
    mov dx, si
    mov ah, 09h
    int 21h
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
EscribirNumero endp

Escribe proc
    mov ah, 09h
    int 21h
    ret
Escribe endp

LeerCadena proc
    call FlushBuffer
    mov ah, 0Ah
    int 21h
    mov ah, 02h
    mov dl, 0Dh
    int 21h
    mov dl, 0Ah
    int 21h
    ret
LeerCadena endp

ConvertirDecimal proc
    xor ax, ax
    xor cx, cx
    mov si, dx
    add si, 2
ConvLoop:
    lodsb
    cmp al, 0Dh
    je ConvDone
    cmp al, '0'
    jb ConvError
    cmp al, '9'
    ja ConvError
    sub al, '0'
    mov bx, 10
    xchg ax, cx
    mul bx
    add al, cl
    mov cx, ax
    xchg ax, cx
    jmp ConvLoop
ConvDone:
    mov al, cl
    ret
ConvError:
    lea dx, msgOpcionInv
    call Escribe
    xor al, al
    ret
ConvertirDecimal endp

program endp
codigo  ends
end program