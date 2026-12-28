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
msgIP1  db 'Ingrese el primer octeto de la IP (0-255):',0Dh,0Ah,'$'
msgIP2  db 'Ingrese el segundo octeto de la IP (0-255):',0Dh,0Ah,'$'
msgIP3  db 'Ingrese el tercer octeto de la IP (0-255):',0Dh,0Ah,'$'
msgIP4  db 'Ingrese el cuarto octeto de la IP (0-255):',0Dh,0Ah,'$'
msgMask db 'Ingrese la mascara de red (1-32 bits):',0Dh,0Ah,'$'
msgA    db 'La IP pertenece a una red de Clase A.',0Dh,0Ah,'$'
msgB    db 'La IP pertenece a una red de Clase B.',0Dh,0Ah,'$'
msgC    db 'La IP pertenece a una red de Clase C.',0Dh,0Ah,'$'
msgD    db 'La IP pertenece a una red de Clase D (Multicast).',0Dh,0Ah,'$'
msgE    db 'La IP pertenece a una red de Clase E (Experimental).',0Dh,0Ah,'$'
msgSub  db 'La IP pertenece a una subred.',0Dh,0Ah,'$'
msgNoSub db 'La IP no pertenece a una subred.',0Dh,0Ah,'$'
msgRFC3021 db 'La mascara es compatible con RFC 3021 (31 bits).',0Dh,0Ah,'$'
msgNetAddr db 'Direccion de red: $'
msgBcastAddr db 'Direccion de broadcast: $'
msgHostsCount db 'Numero de hosts disponibles: $'
msgSubnetsCount db 'Numero de subredes: $'
msgErr  db 'Entrada invalida.',0Dh,0Ah,'$'
msgInvalidIP db 'La IP ingresada no pertenece a ninguna clase valida.',0Dh,0Ah,'$'
msgCRLF db 0Dh,0Ah,'$'
msgDot  db '.$'

IPbuffer db 4, 0, 4 dup(0)    ; Buffer para entrada de octetos
MaskBuffer db 3, 0, 3 dup(0)  ; Buffer para la máscara

IP1     db 0                  ; Primer octeto de la IP
IP2     db 0                  ; Segundo octeto de la IP
IP3     db 0                  ; Tercer octeto de la IP
IP4     db 0                  ; Cuarto octeto de la IP
NetMask db 0                  ; Máscara en notación CIDR (bits)

ClassMaskA db 8               ; Máscara por defecto para Clase A
ClassMaskB db 16              ; Máscara por defecto para Clase B
ClassMaskC db 24              ; Máscara por defecto para Clase C

MaskOct1 db 0                 ; Primer octeto de la máscara
MaskOct2 db 0                 ; Segundo octeto de la máscara
MaskOct3 db 0                 ; Tercer octeto de la máscara
MaskOct4 db 0                 ; Cuarto octeto de la máscara

NetAddr1 db 0                 ; Primer octeto de la dirección de red
NetAddr2 db 0                 ; Segundo octeto de la dirección de red
NetAddr3 db 0                 ; Tercer octeto de la dirección de red
NetAddr4 db 0                 ; Cuarto octeto de la dirección de red

BcastAddr1 db 0               ; Primer octeto de la dirección de broadcast
BcastAddr2 db 0               ; Segundo octeto de la dirección de broadcast
BcastAddr3 db 0               ; Tercer octeto de la dirección de broadcast
BcastAddr4 db 0               ; Cuarto octeto de la dirección de broadcast

HostsCount dw 0               ; Número de hosts disponibles
SubnetsCount dw 0             ; Número de subredes
TempWord dw 0                 ; Variable temporal para cálculos
NumBuffer db 6 dup(0),'$'     ; Buffer para convertir números a cadenas
ClaseActual db 0              ; Variable para almacenar la clase (A=1, B=2, C=3, etc.)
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

; Obtener la dirección IP completa (4 octetos)
        lea     dx, msgIP1
        call    Escribe
        lea     dx, IPbuffer
        call    LeerCadena
        lea     dx, IPbuffer
        call    ConvertirDecimal
        mov     IP1, al

        lea     dx, msgIP2
        call    Escribe
        lea     dx, IPbuffer
        call    LeerCadena
        lea     dx, IPbuffer
        call    ConvertirDecimal
        mov     IP2, al

        lea     dx, msgIP3
        call    Escribe
        lea     dx, IPbuffer
        call    LeerCadena
        lea     dx, IPbuffer
        call    ConvertirDecimal
        mov     IP3, al

        lea     dx, msgIP4
        call    Escribe
        lea     dx, IPbuffer
        call    LeerCadena
        lea     dx, IPbuffer
        call    ConvertirDecimal
        mov     IP4, al

; Obtener la máscara de red
        lea     dx, msgMask
        call    Escribe
        lea     dx, MaskBuffer
        call    LeerCadena
        lea     dx, MaskBuffer
        call    ConvertirDecimal
        mov     NetMask, al

; Validar entradas
        call    ValidarEntradas
        
; Calcular la máscara de red en formato decimal
        call    CalcularMascara

; Determinar clase de red y procesar
        call    DeterminarClase
        
; Procesar según la clase
        call    ProcesarClase
        
; Calcular y mostrar resultados
        call    CalcularResultados
        
        jmp     Fin

Fin:
        mov     ah, 4Ch
        int     21h
        ret

;-----------------------------------------------------------------
; Validar todas las entradas
;-----------------------------------------------------------------
ValidarEntradas proc
        cmp     IP1, 255
        ja      EntradaInvalida
        cmp     IP2, 255
        ja      EntradaInvalida
        cmp     IP3, 255
        ja      EntradaInvalida
        cmp     IP4, 255
        ja      EntradaInvalida
        cmp     NetMask, 32
        ja      EntradaInvalida
        ret
        
EntradaInvalida:
        lea     dx, msgErr
        call    Escribe
        jmp     Fin
ValidarEntradas endp

;-----------------------------------------------------------------
; Determinar clase de red
;-----------------------------------------------------------------
DeterminarClase proc
        mov     ClaseActual, 0
        
        cmp     IP1, 127
        jbe     EsClaseA
        cmp     IP1, 191
        jbe     EsClaseB
        cmp     IP1, 223
        jbe     EsClaseC
        cmp     IP1, 239
        jbe     EsClaseD
        cmp     IP1, 255
        jbe     EsClaseE
        
        ; Clase inválida
        lea     dx, msgInvalidIP
        call    Escribe
        jmp     Fin
        
EsClaseA:
        mov     ClaseActual, 1
        lea     dx, msgA
        call    Escribe
        ret
        
EsClaseB:
        mov     ClaseActual, 2
        lea     dx, msgB
        call    Escribe
        ret
        
EsClaseC:
        mov     ClaseActual, 3
        lea     dx, msgC
        call    Escribe
        ret
        
EsClaseD:
        mov     ClaseActual, 4
        lea     dx, msgD
        call    Escribe
        ret
        
EsClaseE:
        mov     ClaseActual, 5
        lea     dx, msgE
        call    Escribe
        ret
DeterminarClase endp

;-----------------------------------------------------------------
; Procesar según la clase
;-----------------------------------------------------------------
ProcesarClase proc
        cmp     ClaseActual, 4
        jae     NoVerificarSubred  ; Clases D y E no tienen subredes
        
        ; Verificar si es subred para clases A, B, C
        cmp     ClaseActual, 1
        je      VerifClaseA
        cmp     ClaseActual, 2
        je      VerifClaseB
        cmp     ClaseActual, 3
        je      VerifClaseC
        ret
        
VerifClaseA:
        mov     al, ClassMaskA
        jmp     CompararMascara
        
VerifClaseB:
        mov     al, ClassMaskB
        jmp     CompararMascara
        
VerifClaseC:
        mov     al, ClassMaskC
        
CompararMascara:
        cmp     NetMask, al
        jbe     NoEsSubred
        
        lea     dx, msgSub
        call    Escribe
        
        ; Verificar RFC 3021
        cmp     NetMask, 31
        jne     NoVerificarSubred
        lea     dx, msgRFC3021
        call    Escribe
        ret
        
NoEsSubred:
        lea     dx, msgNoSub
        call    Escribe
        
NoVerificarSubred:
        ret
ProcesarClase endp

;-----------------------------------------------------------------
; Calcular todos los resultados
;-----------------------------------------------------------------
CalcularResultados proc
        call    CalcularDirecciones
        call    CalcularHosts
        call    CalcularSubredes
        call    MostrarTodosResultados
        ret
CalcularResultados endp

;-----------------------------------------------------------------
; Calcular direcciones de red y broadcast
;-----------------------------------------------------------------
CalcularDirecciones proc
        ; Calcular dirección de red
        mov     al, IP1
        and     al, MaskOct1
        mov     NetAddr1, al
        
        mov     al, IP2
        and     al, MaskOct2
        mov     NetAddr2, al
        
        mov     al, IP3
        and     al, MaskOct3
        mov     NetAddr3, al
        
        mov     al, IP4
        and     al, MaskOct4
        mov     NetAddr4, al

        ; Calcular dirección de broadcast usando XOR
        mov     al, MaskOct1
        xor     al, 0FFh        ; Complemento usando XOR
        mov     bl, al
        mov     al, NetAddr1
        or      al, bl
        mov     BcastAddr1, al
        
        mov     al, MaskOct2
        xor     al, 0FFh
        mov     bl, al
        mov     al, NetAddr2
        or      al, bl
        mov     BcastAddr2, al
        
        mov     al, MaskOct3
        xor     al, 0FFh
        mov     bl, al
        mov     al, NetAddr3
        or      al, bl
        mov     BcastAddr3, al
        
        mov     al, MaskOct4
        xor     al, 0FFh
        mov     bl, al
        mov     al, NetAddr4
        or      al, bl
        mov     BcastAddr4, al
        
        ret
CalcularDirecciones endp

;-----------------------------------------------------------------
; Calcular número de hosts
;-----------------------------------------------------------------
CalcularHosts proc
        mov     cl, 32
        sub     cl, NetMask
        
        cmp     cl, 0
        je      HostsCero
        
        mov     ax, 1
        
LoopHosts:
        shl     ax, 1
        dec     cl
        jnz     LoopHosts
        
        sub     ax, 2          ; Restar direcciones de red y broadcast
        cmp     ax, 0
        jge     GuardarHosts
        
HostsCero:
        xor     ax, ax
        
GuardarHosts:
        mov     HostsCount, ax
        ret
CalcularHosts endp

;-----------------------------------------------------------------
; Calcular número de subredes
;-----------------------------------------------------------------
CalcularSubredes proc
        mov     SubnetsCount, 0
        
        ; Solo para clases A, B, C
        cmp     ClaseActual, 3
        ja      FinSubredes
        
        mov     al, NetMask
        
        cmp     ClaseActual, 1
        je      SubredA
        cmp     ClaseActual, 2
        je      SubredB
        cmp     ClaseActual, 3
        je      SubredC
        jmp     FinSubredes
        
SubredA:
        sub     al, ClassMaskA
        jmp     CalcSubredes
        
SubredB:
        sub     al, ClassMaskB
        jmp     CalcSubredes
        
SubredC:
        sub     al, ClassMaskC
        
CalcSubredes:
        cmp     al, 0
        jle     FinSubredes
        
        mov     cl, al
        mov     ax, 1
        
LoopSubredes:
        shl     ax, 1
        dec     cl
        jnz     LoopSubredes
        
        mov     SubnetsCount, ax
        
FinSubredes:
        ret
CalcularSubredes endp

;-----------------------------------------------------------------
; Mostrar todos los resultados
;-----------------------------------------------------------------
MostrarTodosResultados proc
        ; Mostrar dirección de red
        lea     dx, msgNetAddr
        call    Escribe
        
        mov     al, NetAddr1
        call    MostrarNumero
        lea     dx, msgDot
        call    Escribe
        
        mov     al, NetAddr2
        call    MostrarNumero
        lea     dx, msgDot
        call    Escribe
        
        mov     al, NetAddr3
        call    MostrarNumero
        lea     dx, msgDot
        call    Escribe
        
        mov     al, NetAddr4
        call    MostrarNumero
        lea     dx, msgCRLF
        call    Escribe

        ; Mostrar dirección de broadcast
        lea     dx, msgBcastAddr
        call    Escribe
        
        mov     al, BcastAddr1
        call    MostrarNumero
        lea     dx, msgDot
        call    Escribe
        
        mov     al, BcastAddr2
        call    MostrarNumero
        lea     dx, msgDot
        call    Escribe
        
        mov     al, BcastAddr3
        call    MostrarNumero
        lea     dx, msgDot
        call    Escribe
        
        mov     al, BcastAddr4
        call    MostrarNumero
        lea     dx, msgCRLF
        call    Escribe

        ; Mostrar número de hosts
        lea     dx, msgHostsCount
        call    Escribe
        mov     ax, HostsCount
        call    MostrarNumeroWord
        lea     dx, msgCRLF
        call    Escribe

        ; Mostrar número de subredes
        lea     dx, msgSubnetsCount
        call    Escribe
        mov     ax, SubnetsCount
        call    MostrarNumeroWord
        lea     dx, msgCRLF
        call    Escribe
        
        ret
MostrarTodosResultados endp

;-----------------------------------------------------------------
; Calcular máscara de red en formato decimal
;-----------------------------------------------------------------
CalcularMascara proc
    mov     cl, NetMask
    
    ; Inicializar octetos de máscara
    mov     MaskOct1, 0
    mov     MaskOct2, 0
    mov     MaskOct3, 0
    mov     MaskOct4, 0
    
    cmp     cl, 0
    je      FinMascara
    
    ; Procesar cada octeto secuencialmente
    call    ProcesarOcteto1
    call    ProcesarOcteto2
    call    ProcesarOcteto3
    call    ProcesarOcteto4
    
FinMascara:
    ret

; Subprocedimiento para primer octeto
ProcesarOcteto1:
    cmp     cl, 8
    jbe     Parcial1
    mov     MaskOct1, 0FFh
    sub     cl, 8
    ret
    
Parcial1:
    mov     bl, 8
    sub     bl, cl
    mov     al, 0FFh
    mov     cl, bl
    shl     al, cl
    mov     MaskOct1, al
    mov     cl, 0  ; Ya no quedan bits
    ret

; Subprocedimiento para segundo octeto
ProcesarOcteto2:
    cmp     cl, 0
    je      FinOcteto2
    cmp     cl, 8
    jbe     Parcial2
    mov     MaskOct2, 0FFh
    sub     cl, 8
    ret
    
Parcial2:
    mov     bl, 8
    sub     bl, cl
    mov     al, 0FFh
    mov     cl, bl
    shl     al, cl
    mov     MaskOct2, al
    mov     cl, 0  ; Ya no quedan bits
FinOcteto2:
    ret

; Subprocedimiento para tercer octeto
ProcesarOcteto3:
    cmp     cl, 0
    je      FinOcteto3
    cmp     cl, 8
    jbe     Parcial3
    mov     MaskOct3, 0FFh
    sub     cl, 8
    ret
    
Parcial3:
    mov     bl, 8
    sub     bl, cl
    mov     al, 0FFh
    mov     cl, bl
    shl     al, cl
    mov     MaskOct3, al
    mov     cl, 0  ; Ya no quedan bits
FinOcteto3:
    ret

; Subprocedimiento para cuarto octeto
ProcesarOcteto4:
    cmp     cl, 0
    je      FinOcteto4
    cmp     cl, 8
    jbe     Parcial4
    mov     MaskOct4, 0FFh
    ret
    
Parcial4:
    mov     bl, 8
    sub     bl, cl
    mov     al, 0FFh
    mov     cl, bl
    shl     al, cl
    mov     MaskOct4, al
FinOcteto4:
    ret

CalcularMascara endp

;-----------------------------------------------------------------
; Mostrar un número de 8 bits en decimal
;-----------------------------------------------------------------
MostrarNumero proc
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        
        xor     ah, ah
        mov     bx, 10
        lea     si, NumBuffer
        add     si, 5
        mov     byte ptr [si], '$'
        dec     si
        
ConvNum:
        xor     dx, dx
        div     bx
        add     dl, '0'
        mov     [si], dl
        dec     si
        test    ax, ax
        jnz     ConvNum
        
        inc     si
        mov     dx, si
        call    Escribe
        
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
MostrarNumero endp

;-----------------------------------------------------------------
; Mostrar un número de 16 bits en decimal
;-----------------------------------------------------------------
MostrarNumeroWord proc
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        
        mov     bx, 10
        lea     si, NumBuffer
        add     si, 5
        mov     byte ptr [si], '$'
        dec     si
        
ConvNumWord:
        xor     dx, dx
        div     bx
        add     dl, '0'
        mov     [si], dl
        dec     si
        test    ax, ax
        jnz     ConvNumWord
        
        inc     si
        mov     dx, si
        call    Escribe
        
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret
MostrarNumeroWord endp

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
        lea     dx, msgCRLF
        call    Escribe
        ret
LeerCadena endp

;-----------------------------------------------------------------
; Convertir cadena a número decimal
;-----------------------------------------------------------------
ConvertirDecimal proc
        push    si
        push    bx
        
        xor     cx, cx        ; CX = 0 (acumulador para el resultado)
        mov     si, dx        ; Copiar el puntero del buffer a SI
        add     si, 2         ; Saltar longitud del buffer
        
ConvDecLoop:
        lodsb                ; Cargar el siguiente byte en AL
        cmp     al, 0Dh      ; Verificar si es el fin de la cadena
        je      ConvDecDone
        cmp     al, '0'      ; Validar si es un número
        jb      ConvDecError ; Error si es menor a '0'
        cmp     al, '9'
        ja      ConvDecError ; Error si es mayor a '9'
        
        sub     al, '0'      ; Convertir carácter ASCII a valor numérico
        xor     ah, ah
        push    ax           ; Guardar el dígito actual
        mov     ax, cx       ; Mover el acumulador a AX
        mov     bx, 10
        mul     bx           ; AX = CX * 10
        mov     cx, ax       ; Guardar el resultado en CX
        pop     ax           ; Recuperar el dígito actual
        add     cx, ax       ; Sumar el dígito al acumulador
        jmp     ConvDecLoop
        
ConvDecDone:
        cmp     cx, 255      ; Validar rango
        ja      ConvDecError ; Error si es mayor a 255
        mov     al, cl       ; Resultado final en AL
        pop     bx
        pop     si
        ret
        
ConvDecError:
        lea     dx, msgErr   ; Mostrar mensaje de error
        call    Escribe
        xor     al, al       ; Retornar 0 como valor inválido
        pop     bx
        pop     si
        ret
ConvertirDecimal endp

program endp
codigo  ends
        end     program