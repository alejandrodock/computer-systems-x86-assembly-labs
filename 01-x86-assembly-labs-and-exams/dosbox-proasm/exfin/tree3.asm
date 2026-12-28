;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; SISTEMA DE VALIDACIÓN DE SUBREDES
; Basado en RFC 950 y RFC 3021
;-----------------------------------------------------------------
;            Segmento de pila
;-----------------------------------------------------------------
pila    segment para stack 'stack'
        dw 512 dup(0)       ; Espacio ampliado para la pila
pila    ends

;-----------------------------------------------------------------
;            Segmento de datos
;-----------------------------------------------------------------
datos   segment para 'data'
; Mensajes de entrada
msgBanner    db 'SISTEMA DE VALIDACION DE SUBREDES - RFC 950/3021',0Dh,0Ah,'$'
msgIP1       db 'Ingrese primer octeto de IP (1-223): ',0Dh,0Ah,'$'
msgIP2       db 'Ingrese segundo octeto de IP (0-255): ',0Dh,0Ah,'$'
msgIP3       db 'Ingrese tercer octeto de IP (0-255): ',0Dh,0Ah,'$'
msgIP4       db 'Ingrese cuarto octeto de IP (0-255): ',0Dh,0Ah,'$'
msgMask      db 'Ingrese bits de mascara de subred (1-32): ',0Dh,0Ah,'$'

; Mensajes de salida
msgClaseA    db 'IP Clase A detectada (Rango: 1-127)',0Dh,0Ah,'$'
msgClaseB    db 'IP Clase B detectada (Rango: 128-191)',0Dh,0Ah,'$'
msgClaseC    db 'IP Clase C detectada (Rango: 192-223)',0Dh,0Ah,'$'
msgSubnet    db 'SUBRED DETECTADA - Mascara personalizada aplicada',0Dh,0Ah,'$'
msgNoSubnet  db 'NO ES SUBRED - Usando mascara por defecto',0Dh,0Ah,'$'
msgRFC3021   db 'ENLACE PUNTO A PUNTO /31 detectado (RFC 3021)',0Dh,0Ah,'$'
msgNetAddr   db 'Direccion de red: ',0Dh,0Ah,'$'
msgBroadcast db 'Direccion de broadcast: ',0Dh,0Ah,'$'
msgHostRange db 'Rango de hosts validos: ',0Dh,0Ah,'$'
msgError     db 'ERROR: Entrada invalida',0Dh,0Ah,'$'
msgInvalidIP db 'ERROR: IP fuera de rango valido',0Dh,0Ah,'$'

; Buffers de entrada
IP1Buffer    db 4, 0, 4 dup(0)    ; Buffer primer octeto
IP2Buffer    db 4, 0, 4 dup(0)    ; Buffer segundo octeto
IP3Buffer    db 4, 0, 4 dup(0)    ; Buffer tercer octeto
IP4Buffer    db 4, 0, 4 dup(0)    ; Buffer cuarto octeto
MaskBuffer   db 3, 0, 3 dup(0)    ; Buffer para bits de máscara

; Variables de trabajo
IP1          db 0                  ; Primer octeto
IP2          db 0                  ; Segundo octeto
IP3          db 0                  ; Tercer octeto
IP4          db 0                  ; Cuarto octeto
SubnetBits   db 0                  ; Bits de máscara de subred
ClassMaskA   db 8                  ; Máscara Clase A (/8)
ClassMaskB   db 16                 ; Máscara Clase B (/16)
ClassMaskC   db 24                 ; Máscara Clase C (/24)

; Variables para cálculos de red
NetworkAddr  db 4 dup(0)           ; Dirección de red calculada
BroadcastAddr db 4 dup(0)          ; Dirección de broadcast
FirstHost    db 4 dup(0)           ; Primera dirección de host
LastHost     db 4 dup(0)           ; Última dirección de host
TempMask     db 4 dup(0)           ; Máscara temporal para cálculos

; Tabla de máscaras por bits
MaskTable    db 0, 0, 0, 0         ; /0  = 0.0.0.0
             db 128, 0, 0, 0       ; /1  = 128.0.0.0
             db 192, 0, 0, 0       ; /2  = 192.0.0.0
             db 224, 0, 0, 0       ; /3  = 224.0.0.0
             db 240, 0, 0, 0       ; /4  = 240.0.0.0
             db 248, 0, 0, 0       ; /5  = 248.0.0.0
             db 252, 0, 0, 0       ; /6  = 252.0.0.0
             db 254, 0, 0, 0       ; /7  = 254.0.0.0
             db 255, 0, 0, 0       ; /8  = 255.0.0.0
             db 255, 128, 0, 0     ; /9  = 255.128.0.0
             db 255, 192, 0, 0     ; /10 = 255.192.0.0
             db 255, 224, 0, 0     ; /11 = 255.224.0.0
             db 255, 240, 0, 0     ; /12 = 255.240.0.0
             db 255, 248, 0, 0     ; /13 = 255.248.0.0
             db 255, 252, 0, 0     ; /14 = 255.252.0.0
             db 255, 254, 0, 0     ; /15 = 255.254.0.0
             db 255, 255, 0, 0     ; /16 = 255.255.0.0
             db 255, 255, 128, 0   ; /17 = 255.255.128.0
             db 255, 255, 192, 0   ; /18 = 255.255.192.0
             db 255, 255, 224, 0   ; /19 = 255.255.224.0
             db 255, 255, 240, 0   ; /20 = 255.255.240.0
             db 255, 255, 248, 0   ; /21 = 255.255.248.0
             db 255, 255, 252, 0   ; /22 = 255.255.252.0
             db 255, 255, 254, 0   ; /23 = 255.255.254.0
             db 255, 255, 255, 0   ; /24 = 255.255.255.0
             db 255, 255, 255, 128 ; /25 = 255.255.255.128
             db 255, 255, 255, 192 ; /26 = 255.255.255.192
             db 255, 255, 255, 224 ; /27 = 255.255.255.224
             db 255, 255, 255, 240 ; /28 = 255.255.255.240
             db 255, 255, 255, 248 ; /29 = 255.255.255.248
             db 255, 255, 255, 252 ; /30 = 255.255.255.252
             db 255, 255, 255, 254 ; /31 = 255.255.255.254
             db 255, 255, 255, 255 ; /32 = 255.255.255.255

datos   ends

;-----------------------------------------------------------------
;            Segmento de código
;-----------------------------------------------------------------
codigo  segment para 'code'
program proc    far
        assume  ss:pila,ds:datos,cs:codigo
        mov     ax, pila
        mov     ss, ax       
        mov     sp, offset pila + 1024
        mov     ax, datos
        mov     ds, ax        

        ; Mostrar banner del sistema
        lea     dx, msgBanner
        call    Escribe

        ; Obtener dirección IP completa
        call    ObtenerDireccionIP
        
        ; Obtener máscara de subred
        call    ObtenerMascaraSubred
        
        ; Validar entradas
        call    ValidarEntradas
        
        ; Determinar clase de red
        call    DeterminarClase
        
        ; Verificar si es subred
        call    VerificarSubred
        
        ; Calcular direcciones de red
        call    CalcularDirecciones
        
        ; Mostrar resultados
        call    MostrarResultados

        ; Finalizar programa
        mov     ah, 4Ch
        int     21h
        ret

;-----------------------------------------------------------------
; Obtener dirección IP completa
;-----------------------------------------------------------------
ObtenerDireccionIP proc
        ; Primer octeto
        lea     dx, msgIP1
        call    Escribe
        lea     dx, IP1Buffer
        call    LeerCadena
        lea     dx, IP1Buffer
        call    ConvertirDecimal
        mov     IP1, al
        
        ; Segundo octeto
        lea     dx, msgIP2
        call    Escribe
        lea     dx, IP2Buffer
        call    LeerCadena
        lea     dx, IP2Buffer
        call    ConvertirDecimal
        mov     IP2, al
        
        ; Tercer octeto
        lea     dx, msgIP3
        call    Escribe
        lea     dx, IP3Buffer
        call    LeerCadena
        lea     dx, IP3Buffer
        call    ConvertirDecimal
        mov     IP3, al
        
        ; Cuarto octeto
        lea     dx, msgIP4
        call    Escribe
        lea     dx, IP4Buffer
        call    LeerCadena
        lea     dx, IP4Buffer
        call    ConvertirDecimal
        mov     IP4, al
        
        ret
ObtenerDireccionIP endp

;-----------------------------------------------------------------
; Obtener máscara de subred
;-----------------------------------------------------------------
ObtenerMascaraSubred proc
        lea     dx, msgMask
        call    Escribe
        lea     dx, MaskBuffer
        call    LeerCadena
        lea     dx, MaskBuffer
        call    ConvertirDecimal
        mov     SubnetBits, al
        ret
ObtenerMascaraSubred endp

;-----------------------------------------------------------------
; Validar entradas
;-----------------------------------------------------------------
ValidarEntradas proc
        ; Validar primer octeto (1-223 para unicast)
        cmp     IP1, 1
        jb      ErrorValidacion
        cmp     IP1, 223
        ja      ErrorValidacion
        
        ; Validar octetos 2-4 (0-255)
        cmp     IP2, 255
        ja      ErrorValidacion
        cmp     IP3, 255
        ja      ErrorValidacion
        cmp     IP4, 255
        ja      ErrorValidacion
        
        ; Validar bits de máscara (1-32)
        cmp     SubnetBits, 1
        jb      ErrorValidacion
        cmp     SubnetBits, 32
        ja      ErrorValidacion
        
        ret

ErrorValidacion:
        lea     dx, msgError
        call    Escribe
        jmp     FinalizarPrograma
ValidarEntradas endp

;-----------------------------------------------------------------
; Determinar clase de red
;-----------------------------------------------------------------
DeterminarClase proc
        mov     al, IP1
        
        ; Verificar Clase A (1-127)
        cmp     al, 127
        jbe     EsClaseA
        
        ; Verificar Clase B (128-191)
        cmp     al, 191
        jbe     EsClaseB
        
        ; Verificar Clase C (192-223)
        cmp     al, 223
        jbe     EsClaseC
        
        ; IP inválida
        lea     dx, msgInvalidIP
        call    Escribe
        jmp     FinalizarPrograma

EsClaseA:
        lea     dx, msgClaseA
        call    Escribe
        ret

EsClaseB:
        lea     dx, msgClaseB
        call    Escribe
        ret

EsClaseC:
        lea     dx, msgClaseC
        call    Escribe
        ret
DeterminarClase endp

;-----------------------------------------------------------------
; Verificar si es subred
;-----------------------------------------------------------------
VerificarSubred proc
        mov     al, IP1
        mov     bl, SubnetBits
        
        ; Determinar máscara por defecto según clase
        cmp     al, 127
        jbe     VerificarA
        cmp     al, 191
        jbe     VerificarB
        jmp     VerificarC

VerificarA:
        cmp     bl, ClassMaskA
        jg      EsSubred
        jmp     NoEsSubred

VerificarB:
        cmp     bl, ClassMaskB
        jg      EsSubred
        jmp     NoEsSubred

VerificarC:
        cmp     bl, ClassMaskC
        jg      EsSubred
        jmp     NoEsSubred

EsSubred:
        ; Verificar RFC 3021 (/31)
        cmp     bl, 31
        je      EsRFC3021
        lea     dx, msgSubnet
        call    Escribe
        ret

EsRFC3021:
        lea     dx, msgRFC3021
        call    Escribe
        ret

NoEsSubred:
        lea     dx, msgNoSubnet
        call    Escribe
        ret
VerificarSubred endp

;-----------------------------------------------------------------
; Calcular direcciones de red
;-----------------------------------------------------------------
CalcularDirecciones proc
        ; Obtener máscara de la tabla
        call    ObtenerMascaraDeLaTabla
        
        ; Calcular dirección de red (IP AND Máscara)
        mov     al, IP1
        and     al, TempMask[0]
        mov     NetworkAddr[0], al
        
        mov     al, IP2
        and     al, TempMask[1]
        mov     NetworkAddr[1], al
        
        mov     al, IP3
        and     al, TempMask[2]
        mov     NetworkAddr[2], al
        
        mov     al, IP4
        and     al, TempMask[3]
        mov     NetworkAddr[3], al
        
        ; Calcular dirección de broadcast
        call    CalcularBroadcast
        
        ; Calcular rangos de host
        call    CalcularRangosHost
        
        ret
CalcularDirecciones endp

;-----------------------------------------------------------------
; Obtener máscara de la tabla según bits
;-----------------------------------------------------------------
ObtenerMascaraDeLaTabla proc
        mov     al, SubnetBits
        mov     bl, 4              ; 4 bytes por entrada
        mul     bl                 ; AL * 4 = offset en tabla
        mov     si, ax
        
        ; Copiar máscara desde tabla
        mov     al, MaskTable[si]
        mov     TempMask[0], al
        mov     al, MaskTable[si+1]
        mov     TempMask[1], al
        mov     al, MaskTable[si+2]
        mov     TempMask[2], al
        mov     al, MaskTable[si+3]
        mov     TempMask[3], al
        
        ret
ObtenerMascaraDeLaTabla endp

;-----------------------------------------------------------------
; Calcular dirección de broadcast
;-----------------------------------------------------------------
CalcularBroadcast proc
        ; Para RFC 3021 (/31), no hay broadcast tradicional
        cmp     SubnetBits, 31
        je      BroadcastRFC3021
        
        ; Broadcast = Red OR (NOT Máscara)
        mov     al, NetworkAddr[0]
        mov     bl, TempMask[0]
        not     bl
        or      al, bl
        mov     BroadcastAddr[0], al
        
        mov     al, NetworkAddr[1]
        mov     bl, TempMask[1]
        not     bl
        or      al, bl
        mov     BroadcastAddr[1], al
        
        mov     al, NetworkAddr[2]
        mov     bl, TempMask[2]
        not     bl
        or      al, bl
        mov     BroadcastAddr[2], al
        
        mov     al, NetworkAddr[3]
        mov     bl, TempMask[3]
        not     bl
        or      al, bl
        mov     BroadcastAddr[3], al
        
        ret

BroadcastRFC3021:
        ; En /31, la dirección "broadcast" es el otro extremo
        mov     al, NetworkAddr[0]
        mov     BroadcastAddr[0], al
        mov     al, NetworkAddr[1]
        mov     BroadcastAddr[1], al
        mov     al, NetworkAddr[2]
        mov     BroadcastAddr[2], al
        mov     al, NetworkAddr[3]
        inc     al                  ; +1 para el otro extremo
        mov     BroadcastAddr[3], al
        ret
CalcularBroadcast endp

;-----------------------------------------------------------------
; Calcular rangos de host
;-----------------------------------------------------------------
CalcularRangosHost proc
        ; Primer host = Dirección de red + 1
        mov     al, NetworkAddr[0]
        mov     FirstHost[0], al
        mov     al, NetworkAddr[1]
        mov     FirstHost[1], al
        mov     al, NetworkAddr[2]
        mov     FirstHost[2], al
        mov     al, NetworkAddr[3]
        inc     al
        mov     FirstHost[3], al
        
        ; Para /31, ambas direcciones son hosts
        cmp     SubnetBits, 31
        je      HostsRFC3021
        
        ; Último host = Dirección de broadcast - 1
        mov     al, BroadcastAddr[0]
        mov     LastHost[0], al
        mov     al, BroadcastAddr[1]
        mov     LastHost[1], al
        mov     al, BroadcastAddr[2]
        mov     LastHost[2], al
        mov     al, BroadcastAddr[3]
        dec     al
        mov     LastHost[3], al
        
        ret

HostsRFC3021:
        ; En /31, último host = dirección de broadcast
        mov     al, BroadcastAddr[0]
        mov     LastHost[0], al
        mov     al, BroadcastAddr[1]
        mov     LastHost[1], al
        mov     al, BroadcastAddr[2]
        mov     LastHost[2], al
        mov     al, BroadcastAddr[3]
        mov     LastHost[3], al
        ret
CalcularRangosHost endp

;-----------------------------------------------------------------
; Mostrar resultados
;-----------------------------------------------------------------
MostrarResultados proc
        ; Mostrar dirección de red
        lea     dx, msgNetAddr
        call    Escribe
        call    MostrarDireccion
        lea     si, NetworkAddr
        call    ImprimirIP
        
        ; Mostrar dirección de broadcast
        lea     dx, msgBroadcast
        call    Escribe
        lea     si, BroadcastAddr
        call    ImprimirIP
        
        ; Mostrar rango de hosts
        lea     dx, msgHostRange
        call    Escribe
        lea     si, FirstHost
        call    ImprimirIP
        lea     dx, msgGuion
        call    Escribe
        lea     si, LastHost
        call    ImprimirIP
        
        ret
MostrarResultados endp

;-----------------------------------------------------------------
; Imprimir dirección IP
;-----------------------------------------------------------------
ImprimirIP proc
        ; Imprimir primer octeto
        mov     al, [si]
        call    ImprimirNumero
        lea     dx, msgPunto
        call    Escribe
        
        ; Imprimir segundo octeto
        mov     al, [si+1]
        call    ImprimirNumero
        lea     dx, msgPunto
        call    Escribe
        
        ; Imprimir tercer octeto
        mov     al, [si+2]
        call    ImprimirNumero
        lea     dx, msgPunto
        call    Escribe
        
        ; Imprimir cuarto octeto
        mov     al, [si+3]
        call    ImprimirNumero
        lea     dx, msgNewLine
        call    Escribe
        
        ret
ImprimirIP endp

;-----------------------------------------------------------------
; Variables adicionales para impresión
;-----------------------------------------------------------------
msgPunto     db '.',0Dh,0Ah,'$'
msgGuion     db ' - ',0Dh,0Ah,'$'
msgNewLine   db 0Dh,0Ah,'$'
TempStr      db 4 dup(0),'$'

;-----------------------------------------------------------------
; Imprimir número decimal
;-----------------------------------------------------------------
ImprimirNumero proc
        xor     ah, ah
        mov     bl, 100
        div     bl              ; AL = centenas, AH = resto
        
        cmp     al, 0
        je      SkipCentenas
        add     al, '0'
        mov     dl, al
        mov     ah, 02h
        int     21h

SkipCentenas:
        mov     al, ah          ; Resto en AL
        xor     ah, ah
        mov     bl, 10
        div     bl              ; AL = decenas, AH = unidades
        
        add     al, '0'
        mov     dl, al
        mov     ah, 02h
        int     21h
        
        add     ah, '0'
        mov     dl, ah
        mov     ah, 02h
        int     21h
        
        ret
ImprimirNumero endp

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
        xor     ax, ax        ; AX = 0
        xor     cx, cx        ; CX = 0 (acumulador para el resultado)
        mov     si, dx        ; Copiar el puntero del buffer a SI
        add     si, 2         ; Saltar los primeros dos bytes del buffer

ConvLoop:
        lodsb                ; Cargar el siguiente byte en AL
        cmp     al, 0Dh      ; Verificar si es el fin de la cadena
        je      ConvDone
        cmp     al, '0'      ; Validar si es un número
        jb      ConvError    ; Error si es menor a '0'
        cmp     al, '9'
        ja      ConvError    ; Error si es mayor a '9'
        sub     al, '0'      ; Convertir carácter ASCII a valor numérico
        
        ; Multiplicar acumulador por 10 y sumar dígito actual
        mov     bx, cx       ; Guardar valor actual
        mov     cx, 10
        mov     ax, bx
        mul     cx           ; AX = valor anterior * 10
        mov     cx, ax       ; CX = resultado
        mov     al, [si-1]   ; Recuperar dígito
        sub     al, '0'
        add     cx, ax       ; Sumar dígito actual
        jmp     ConvLoop

ConvDone:
        cmp     cx, 255      ; Validar rango para octetos
        ja      ConvError    ; Error si es mayor a 255
        mov     ax, cx       ; Resultado final en AX
        ret

ConvError:
        lea     dx, msgError ; Mostrar mensaje de error
        call    Escribe
        xor     ax, ax       ; Retornar 0 como valor inválido
        ret
ConvertirDecimal endp

;-----------------------------------------------------------------
; Finalizar programa con limpieza
;-----------------------------------------------------------------
FinalizarPrograma:
        mov     ah, 4Ch
        int     21h

MostrarDireccion proc
        ret
MostrarDireccion endp

;-----------------------------------------------------------------
codigo  ends
        end     program
