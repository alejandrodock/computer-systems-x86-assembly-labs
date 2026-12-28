;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; SISTEMA DE COMPUTACIÓN PARA SUBREDES - RFC 950 y 3021
; Implementación mejorada con soporte para RFC 3021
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
msgBanner   db 'Sistema de Computacion para Subredes - RFC 950/3021',0Dh,0Ah,'$'
msgIP       db 'Ingrese el primer octeto de la IP (0-255):',0Dh,0Ah,'$'
msgMask     db 'Ingrese la mascara de red (1-32 bits):',0Dh,0Ah,'$'
msgResults  db 0Dh,0Ah,'=== RESULTADOS DEL ANALISIS ===',0Dh,0Ah,'$'

; Mensajes de clasificación
msgA        db 'Clase: A (Rango: 0-127)',0Dh,0Ah,'$'
msgB        db 'Clase: B (Rango: 128-191)',0Dh,0Ah,'$'
msgC        db 'Clase: C (Rango: 192-223)',0Dh,0Ah,'$'
msgD        db 'Clase: D - Multicast (Rango: 224-239)',0Dh,0Ah,'$'
msgE        db 'Clase: E - Reservada (Rango: 240-255)',0Dh,0Ah,'$'

; Mensajes de subred
msgSub      db 'Estado: SUBRED DETECTADA',0Dh,0Ah,'$'
msgNoSub    db 'Estado: RED PRINCIPAL (Sin subredes)',0Dh,0Ah,'$'
msgP2P      db 'Tipo: Enlace Punto a Punto (RFC 3021)',0Dh,0Ah,'$'
msgStdSub   db 'Tipo: Subred Estandar (RFC 950)',0Dh,0Ah,'$'

; Mensajes de error
msgErr      db 'ERROR: Entrada invalida. Reintente.',0Dh,0Ah,'$'
msgInvalidIP db 'ERROR: IP fuera del rango valido para hosts.',0Dh,0Ah,'$'
msgSeparator db '----------------------------------------',0Dh,0Ah,'$'

; Buffers de entrada
IPbuffer    db 4, 0, 4 dup(0)    ; Buffer para el primer octeto
MaskBuffer  db 4, 0, 4 dup(0)    ; Buffer para la máscara

; Variables de trabajo
FirstOctet  db 0                 ; Almacena el valor del primer octeto
NetMask     db 0                 ; Almacena el valor de la máscara
ClassMaskA  db 8                 ; Máscara por defecto para Clase A
ClassMaskB  db 16                ; Máscara por defecto para Clase B
ClassMaskC  db 24                ; Máscara por defecto para Clase C
RFC3021Mask db 31                ; Máscara RFC 3021 para punto a punto
datos   ends
;-----------------------------------------------------------------
;            Segmento de código
;-----------------------------------------------------------------
codigo  segment para 'code'
program proc    far
        assume  ss:pila,ds:datos,cs:codigo
        
        ; Inicializar segmentos
        mov     ax, pila
        mov     ss, ax       
        mov     sp, offset pila
        mov     ax, datos
        mov     ds, ax        

        ; Mostrar banner del sistema
        lea     dx, msgBanner
        call    Escribe
        lea     dx, msgSeparator
        call    Escribe

        ; Solicitar entrada del usuario
        call    SolicitarDatos
        
        ; Validar entradas
        call    ValidarEntradas
        cmp     al, 0
        je      Fin
        
        ; Mostrar resultados
        lea     dx, msgResults
        call    Escribe
        
        ; Determinar y mostrar clase
        call    DeterminarClase
        
        ; Verificar y mostrar tipo de subred
        call    VerificarSubred
        
        lea     dx, msgSeparator
        call    Escribe

Fin:
        mov     ah, 4Ch
        int     21h
        ret

;-----------------------------------------------------------------
; Procedimiento para solicitar datos del usuario
;-----------------------------------------------------------------
SolicitarDatos proc
        lea     dx, msgIP
        call    Escribe
        lea     dx, IPbuffer
        call    LeerCadena
        lea     dx, IPbuffer
        call    ConvertirDecimal
        mov     FirstOctet, al

        lea     dx, msgMask
        call    Escribe
        lea     dx, MaskBuffer
        call    LeerCadena
        lea     dx, MaskBuffer
        call    ConvertirDecimal
        mov     NetMask, al
        ret
SolicitarDatos endp

;-----------------------------------------------------------------
; Procedimiento para validar entradas
;-----------------------------------------------------------------
ValidarEntradas proc
        cmp     FirstOctet, 255
        ja      ErrorValidacion
        cmp     NetMask, 32
        ja      ErrorValidacion
        cmp     NetMask, 1
        jb      ErrorValidacion
        mov     al, 1           ; Validación exitosa
        ret
        
ErrorValidacion:
        lea     dx, msgErr
        call    Escribe
        mov     al, 0           ; Error en validación
        ret
ValidarEntradas endp

;-----------------------------------------------------------------
; Procedimiento para determinar clase de IP
;-----------------------------------------------------------------
DeterminarClase proc
        cmp     FirstOctet, 127
        jbe     ClaseA
        cmp     FirstOctet, 191
        jbe     ClaseB
        cmp     FirstOctet, 223
        jbe     ClaseC
        cmp     FirstOctet, 239
        jbe     ClaseD
        jmp     ClaseE
        
ClaseA:
        lea     dx, msgA
        call    Escribe
        mov     al, ClassMaskA
        mov     bl, 'A'
        jmp     ClaseDeterminada
        
ClaseB:
        lea     dx, msgB
        call    Escribe
        mov     al, ClassMaskB
        mov     bl, 'B'
        jmp     ClaseDeterminada
        
ClaseC:
        lea     dx, msgC
        call    Escribe
        mov     al, ClassMaskC
        mov     bl, 'C'
        jmp     ClaseDeterminada
        
ClaseD:
        lea     dx, msgD
        call    Escribe
        mov     al, 0           ; No aplica para multicast
        mov     bl, 'D'
        jmp     ClaseDeterminada
        
ClaseE:
        lea     dx, msgE
        call    Escribe
        mov     al, 0           ; No aplica para reservada
        mov     bl, 'E'
        
ClaseDeterminada:
        ; AL contiene máscara por defecto, BL contiene clase
        ret
DeterminarClase endp

;-----------------------------------------------------------------
; Procedimiento para verificar tipo de subred
;-----------------------------------------------------------------
VerificarSubred proc
        ; Solo verificar subredes para clases A, B, C
        cmp     bl, 'D'
        je      NoAplicaSubred
        cmp     bl, 'E'
        je      NoAplicaSubred
        
        ; Verificar si es RFC 3021 (máscara de 31 bits)
        cmp     NetMask, 31
        je      RFC3021Detectado
        
        ; Comparar con máscara por defecto de la clase
        cmp     NetMask, al
        ja      SubredDetectada
        
        ; No es subred
        lea     dx, msgNoSub
        call    Escribe
        jmp     FinVerificacion
        
RFC3021Detectado:
        lea     dx, msgSub
        call    Escribe
        lea     dx, msgP2P
        call    Escribe
        jmp     FinVerificacion
        
SubredDetectada:
        lea     dx, msgSub
        call    Escribe
        lea     dx, msgStdSub
        call    Escribe
        jmp     FinVerificacion
        
NoAplicaSubred:
        ; Las clases D y E no usan el concepto tradicional de subredes
        jmp     FinVerificacion
        
FinVerificacion:
        ret
VerificarSubred endp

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
        ret
LeerCadena endp

;-----------------------------------------------------------------
; Convertir cadena a número decimal
;-----------------------------------------------------------------
ConvertirDecimal proc
        xor     ax, ax          ; AX = 0
        xor     bx, bx          ; BX = 0 (acumulador)
        mov     si, dx          ; SI apunta al buffer
        add     si, 2           ; Saltar longitud y cantidad
        
ConvLoop:
        lodsb                   ; Cargar siguiente byte en AL
        cmp     al, 0Dh         ; ¿Fin de cadena?
        je      ConvDone
        cmp     al, '0'         ; ¿Es dígito válido?
        jb      ConvError
        cmp     al, '9'
        ja      ConvError
        
        sub     al, '0'         ; Convertir ASCII a número
        mov     cl, al          ; Guardar dígito actual
        mov     ax, bx          ; Cargar acumulador
        mov     dx, 10          ; Multiplicador
        mul     dx              ; AX = AX * 10
        add     ax, cx          ; Sumar dígito actual
        mov     bx, ax          ; Actualizar acumulador
        jmp     ConvLoop
        
ConvDone:
        cmp     bx, 255         ; Validar rango
        ja      ConvError
        mov     al, bl          ; Resultado en AL
        ret
        
ConvError:
        lea     dx, msgErr
        call    Escribe
        xor     al, al          ; Retornar 0
        ret
ConvertirDecimal endp

;-----------------------------------------------------------------
codigo  ends
        end     program
