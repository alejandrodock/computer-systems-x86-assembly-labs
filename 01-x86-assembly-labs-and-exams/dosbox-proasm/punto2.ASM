           page 60,132
title      TABLAS3 Explorando tablas
;----------------------------------------------------------
;                     Observaciones
;                     -------------
;----------------------------------------------------------
;                 Definicion de simbolos
;                 ----------------------
columnas   equ    80
filas      equ    25
pantalla   equ    filas*columnas
cr         equ    13
lf         equ    10
contador   equ    cx
mover      equ    mov

valor      =      10
valor      =valor + 1
;----------------------------------------------------------
pila       segment stack
           dw      32 dup('la')
pila       ends
;----------------------------------------------------------
datos segment para 'data'

;                Definicion de bytes con DB
;                --------------------------
valores    db      30,-15,20              ; Define tres bytes con los valores 30, -15 y 20.
byte1      db      255                    ; Define un byte con el valor 255.
byte2      db      -128                   ; Define un byte con el valor -128.
byte3      db      0dh                    ; Define un byte con el valor hexadecimal 0D (retorno de carro).
byte4      db      11110000b              ; Define un byte con el valor binario 11110000.
byte5      db      12*3                   ; Define un byte con el resultado de la multiplicación 12*3 (36).
           db      4 dup(0)               ; Define 4 bytes, todos con el valor 0.
           db      4 dup(?)               ; Reserva 4 bytes sin inicializar.
           db      4 dup(3 dup(4),7)      ; Define 4 grupos, cada uno con el valor 4 repetido 3 veces seguido de 7.
tabla      db      4,?,65                 ; Define tres bytes: 4, un byte sin inicializar y 65 (ASCII de 'A').
mensaje    db      "Dios es amor",lf,cr    ; Define una cadena de texto "Dios es amor" 
datos ends

codigo segment para 'code'
programa proc far
           assume  ss:pila,cs:codigo,ds:datos,es:datos  ; Configura los segmentos de pila, código y datos.

           push    ds                 ; Guarda el valor actual del registro DS en la pila.
           sub     ax,ax              ; Limpia el registro AX (equivalente a mov ax, 0).
           push    ax                 ; Empuja AX (que ahora es 0) en la pila.
           mov     ax,datos           ; Carga el segmento 'datos' en AX.
           mov     es,ax              ; Establece ES para que apunte al segmento 'datos'.
           mov     ds,ax              ; Establece DS para que apunte al segmento 'datos'.

           lea     si,mensaje         ; Carga la dirección de la cadena 'mensaje' en SI.
           lea     di,byte5           ; Carga la dirección del byte 'byte5' en DI.
           mov     cx,6               ; Configura el contador CX para copiar 6 palabras (12 bytes).
       rep movsw                      ; Repite la instrucción 'movsw' CX veces, copiando palabras desde [SI] a [DI].

           lea     si,byte5           ; Carga nuevamente la dirección de 'byte5' en SI.
           mov     cx,12              ; Configura CX con 12 para procesar 12 bytes.

siguiente: lodsb                      ; Carga el siguiente byte desde [SI] en AL y aumenta SI.
           cmp     al, 20h            ; Compara AL con 0x20 (ASCII del espacio).
           jne     difer              ; Si AL no es un espacio, salta a la etiqueta 'difer'.
           mov     al,[si]            ; Carga el byte en la posición SI en AL.
           and     al, 0DFh           ; Convierte la letra en mayúscula (AND con 0xDF limpia el bit 5, convirtiendo minúsculas a mayúsculas en ASCII).
           mov     [si], al           ; Guarda el valor de AL (la letra convertida) en [SI].
difer:     loop    siguiente          ; Decrementa CX, si no es 0, repite desde 'siguiente'.

           ret                        ; Retorna al llamador.

programa endp
;----------------------------------------------------------
;----------------------------------------------------------
codigo     ends
           end     programa