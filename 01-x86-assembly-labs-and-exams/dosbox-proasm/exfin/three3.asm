;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; SISTEMA DE RECONSTRUCCIÓN DE PAQUETES IP FRAGMENTADOS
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
longitudReconstruido db 0            ; Longitud del paquete reconstruido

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
        ; Mostrar menú principal
        lea     dx, msgMenu
        call    Escribe
        
        ; Leer opción
        lea     dx, opcionBuffer
        call    LeerCadena
        
        ; Convertir opción a número
        lea     dx, opcionBuffer
        call    ConvertirDecimal
        
        ; Procesar opción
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
        
        ; Calcular y guardar offset (2 bytes)
        mov     ax, si
        mov     dx, 8
        div     dx                  ; Convertir a unidades de 8 bytes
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
        mov     cx, ax              ; CX = longitud de datos
        mov     tempNum, ax         ; Guardar para usar después
        
        lea     bx, paqueteOriginal ; BX = dirección del paquete original
        add     bx, si              ; BX += offset en paquete original
        
        xor     dx, dx              ; DX = contador para copia
CopiarDatos:
        mov     al, [bx + dx]
        mov     byte ptr [fragmentos + di + dx], al
        inc     dx
        cmp     dx, cx
        jae     FinCopia
        jmp     CopiarDatos
FinCopia:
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
        shr     al, 2               ; Desplazar a bit 0
        call    EscribirNumero
        
        ; Mostrar datos
        lea     dx, msgDatos
        call    Escribe
        
        ; Calcular dirección de los datos
        mov     ax, word ptr [fragmentos + di + 5]  ; AX = longitud de datos
        mov     cx, ax
        lea     si, fragmentos
        add     si, di
        add     si, 6               ; SI = dirección de los datos
        
        ; Mostrar cada byte como carácter
        xor     dx, dx              ; DX = contador
MostrarDatos:
        cmp     dx, cx
        jae     FinMostrarDatos
        
        mov     al, [si + dx]
        mov     dl, al              ; Guardar carácter
        push    dx                  ; Preservar contador
        mov     ah, 02h             ; Función 02h: escribir carácter
        int     21h
        pop     dx                  ; Recuperar contador
        inc     dx
        jmp     MostrarDatos
        
FinMostrarDatos:
        ; Avanzar al siguiente fragmento
        add     di, estructuraFragmento
        inc     bl
        cmp     bl, fragmentosCreados
        jb      MostrarSiguiente
        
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
        mov     cx, fragmentosCreados
        dec     cx                  ; CX = fragmentosCreados - 1 (para bucle externo)
        jz      SaltarOrdenar       ; Si solo hay un fragmento, saltar ordenamiento
        
        ; Ordenar fragmentos por offset (bubble sort)
        mov     bp, offset fragmentos  ; BP = base de fragmentos
        mov     ax, ds
        mov     es, ax              ; ES:BP = fragmentos

OrdenarExterno:
        push    cx                  ; Guardar contador externo
        xor     si, si              ; SI = índice del primer fragmento a comparar

OrdenarInterno:
        ; Obtener offset del fragmento actual
        mov     ax, word ptr es:[bp + si + 3]    ; Offset actual
        mov     bx, si
        add     bx, estructuraFragmento
        mov     dx, word ptr es:[bp + bx + 3]    ; Offset siguiente

        cmp     ax, dx
        jbe     NoIntercambiar
        
        ; Intercambiar fragmentos
        push    cx
        mov     cx, estructuraFragmento
        lea     di, tempStr         ; Usar tempStr como buffer temporal
        
        ; Copiar fragmento SI a buffer temporal
        push    si
        xor     bx, bx
CopiarTemp:
        push    bx
        mov     bx, si
        add     bx, [esp]           ; bx = si + bx
        mov     al, byte ptr es:[bp + bx]
        pop     bx
        mov     byte ptr [di + bx], al
        inc     bx
        cmp     bx, cx
        jb      CopiarTemp
        
        ; Copiar fragmento siguiente a posición actual
        mov     bx, si
        mov     si, estructuraFragmento
        add     si, bx
        xor     dx, dx
CopiarSiguiente:
        push    dx
        mov     dx, si
        add     dx, [esp]           ; dx = si + dx
        mov     al, byte ptr es:[bp + dx]
        pop     dx
        push    dx
        mov     dx, bx
        add     dx, [esp]           ; dx = bx + dx
        mov     byte ptr es:[bp + dx], al
        pop     dx
        inc     dx
        cmp     dx, cx
        jb      CopiarSiguiente
        
        ; Copiar buffer temporal a posición siguiente
        xor     dx, dx
CopiarOriginal:
        mov     al, byte ptr [di + dx]
        push    dx
        mov     dx, si
        add     dx, [esp]           ; dx = si + dx
        mov     byte ptr es:[bp + dx], al
        pop     dx
        inc     dx
        cmp     dx, cx
        jb      CopiarOriginal
        
        pop     si
        pop     cx
        
NoIntercambiar:
        add     si, estructuraFragmento
        mov     ax, fragmentosCreados
        dec     ax
        mov     bx, estructuraFragmento
        mul     bl
        cmp     si, ax
        jb      OrdenarInterno
        
        pop     cx
        loop    OrdenarExterno

SaltarOrdenar:
        ; Ahora los fragmentos están ordenados por offset
        ; Reconstruir el paquete copiando los datos en orden
        mov     bp, offset fragmentos  ; BP = base de fragmentos
        mov     ax, ds
        mov     es, ax              ; ES:BP = fragmentos
        
        xor     si, si              ; SI = índice en paquete reconstruido
        xor     di, di              ; DI = índice en buffer de fragmentos
        xor     bx, bx              ; BX = contador de fragmentos
        
ReconstruirSiguiente:
        ; Copiar datos del fragmento al buffer de reconstrucción
        mov     cl, byte ptr es:[bp + di + 5]  ; CL = longitud de datos
        xor     ch, ch              ; CH = 0 (CX = longitud)
        
        push    di
        add     di, 6               ; DI = dirección de los datos en el fragmento
        
        xor     dx, dx              ; DX = contador para copia
CopiarReconstruccion:
        mov     al, byte ptr es:[bp + di + dx]
        mov     byte ptr [paqueteReconstruido + si], al
        inc     si
        inc     dx
        cmp     dx, cx
        jb      CopiarReconstruccion
        
        pop     di
        
        ; Avanzar al siguiente fragmento
        add     di, estructuraFragmento
        inc     bl
        cmp     bl, fragmentosCreados
        jb      ReconstruirSiguiente
        
        ; Guardar longitud del paquete reconstruido
        mov     longitudReconstruido, si
        
        ; Mostrar mensaje de éxito
        lea     dx, msgReconstruido
        call    Escribe
        
        ; Mostrar paquete original
        lea     dx, msgPaqueteOrig
        call    Escribe
        
        lea     si, paqueteOriginal
        mov     cx, longitudPaquete
        call    MostrarBuffer
        
        ; Mostrar paquete reconstruido
        lea     dx, msgPaqueteRecon
        call    Escribe
        
        lea     si, paqueteReconstruido
        mov     cl, longitudReconstruido
        xor     ch, ch
        call    MostrarBuffer
        
        jmp     MenuPrincipal

Salir:
        mov     ah, 4Ch
        int     21h
        ret

;-----------------------------------------------------------------
; Procedimientos auxiliares
;-----------------------------------------------------------------

; Mostrar un buffer de caracteres
; Entrada: SI = dirección del buffer, CX = longitud
MostrarBuffer proc
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        
        xor     bx, bx              ; BX = contador
MostrarBufferLoop:
        cmp     bx, cx
        jae     FinMostrarBuffer
        
        mov     dl, [si + bx]
        mov     ah, 02h             ; Función 02h: escribir carácter
        int     21h
        
        inc     bx
        jmp     MostrarBufferLoop
        
FinMostrarBuffer:
        ; Salto de línea al final
        mov     dl, 0Dh
        mov     ah, 02h
        int     21h
        mov     dl, 0Ah
        int     21h
        
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
MostrarBuffer endp

; Escribir un número en decimal
; Entrada: AX = número a escribir
EscribirNumero proc
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        
        ; Convertir número a string
        lea     si, tempStr
        add     si, 5               ; Empezar desde el final del buffer
        mov     byte ptr [si], 0    ; Terminar con null
        
        mov     bx, 10              ; Divisor = 10 (base decimal)
        mov     cx, 0               ; Contador de dígitos
        
ConvertirLoop:
        dec     si                  ; Mover puntero
        xor     dx, dx              ; Limpiar DX para división
        div     bx                  ; AX / 10: AX = cociente, DX = residuo
        add     dl, '0'             ; Convertir residuo a ASCII
        mov     [si], dl            ; Guardar dígito
        inc     cx                  ; Incrementar contador
        
        test    ax, ax              ; ¿AX = 0?
        jnz     ConvertirLoop       ; Si no, continuar
        
        ; Mostrar string resultante
        mov     dx, si
        mov     ah, 09h
        int     21h
        
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
EscribirNumero endp

;-----------------------------------------------------------------
; Escribir cadenas
;-----------------------------------------------------------------
Escribe proc
        mov     ah, 09h
        int     21h
        ret
Escribe endp

;-----------------------------------------------------------------
; Leer cadenas
;-----------------------------------------------------------------
LeerCadena proc
        mov     ah, 0Ah
        int     21h
        
        ; Agregar salto de línea después de la entrada
        mov     ah, 02h
        mov     dl, 0Dh
        int     21h
        mov     dl, 0Ah
        int     21h
        
        ret
LeerCadena endp

;-----------------------------------------------------------------
; Convertir cadena a número decimal
;-----------------------------------------------------------------
ConvertirDecimal proc
        xor     ax, ax        ; AX = 0
        xor     cx, cx        ; CX = 0 (acumulador para el resultado)
        mov     si, dx        ; Copiar el puntero del buffer a SI
        add     si, 2         ; Saltar el primer byte del buffer (longitud)
ConvLoop:
        lodsb                ; Cargar el siguiente byte en AL
        cmp     al, 0Dh      ; Verificar si es el fin de la cadena
        je      ConvDone
        cmp     al, '0'      ; Validar si es un número
        jb      ConvError    ; Error si es menor a '0'
        cmp     al, '9'
        ja      ConvError    ; Error si es mayor a '9'
        sub     al, '0'      ; Convertir carácter ASCII a valor numérico
        mov     bx, 10       ; Multiplicador base 10
        xchg    ax, cx       ; Intercambiar AX y CX
        mul     bx           ; AX = CX * 10
        add     al, cl       ; Sumar el dígito actual
        mov     cx, ax       ; Guardar en CX el nuevo acumulador
        xchg    ax, cx       ; Restaurar registros
        jmp     ConvLoop
ConvDone:
        mov     al, cl       ; Resultado final en AL
        ret
ConvError:
        lea     dx, msgOpcionInv   ; Mostrar mensaje de error
        call    Escribe
        xor     al, al       ; Retornar 0 como valor inválido
        ret
ConvertirDecimal endp

program endp
;-----------------------------------------------------------------
codigo  ends
        end     program