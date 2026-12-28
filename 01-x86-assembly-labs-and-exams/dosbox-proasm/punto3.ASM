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
datos      segment para 'data'

; Definición de 9 zonas de 16 bytes cada una, todas inicializadas con 0
zona1      db      16 dup(0)
zona2      db      16 dup(0)
zona3      db      16 dup(0)
zona4      db      16 dup(0)
zona5      db      16 dup(0)
zona6      db      16 dup(0)
zona7      db      16 dup(0)
zona8      db      16 dup(0)
zona9      db      16 dup(0)
cadena     db      "Dios es amor" ; Cadena de texto "Dios es amor"

datos      ends
;----------------------------------------------------------
codigo     segment para 'code'
programa   proc    far
           assume  ss:pila,cs:codigo,ds:datos,es:datos

           push    ds           ; Guarda el valor actual del segmento de datos
           xor     ax, ax       ; Limpia el registro AX (equivalente a mov ax, 0)
           push    ax           ; Empuja AX (0) al stack para establecer SS:SP en la pila
           mov     ax, datos    ; Carga el segmento de datos en AX
           mov     es, ax       ; Establece ES al segmento de datos
           mov     ds, ax       ; Establece DS al segmento de datos

           lea     di, zona1    ; Carga la dirección de la primera zona en DI
           lea     si, cadena   ; Carga la dirección de la cadena en SI
           mov     bx, 9        ; Inicializa BX con 9, el número de zonas

siguiente: lea     si, cadena   ; Carga de nuevo la dirección de la cadena en SI
           mov     cx, 6        ; Inicializa CX con 6, la longitud de la cadena en palabras (12 caracteres)
   
copiar:    lodsw                ; Carga una palabra de la cadena en AX y avanza SI
           stosw                ; Almacena la palabra en DI y avanza DI
           loop    copiar       ; Repite 6 veces para copiar la cadena completa

           add     di, 4        ; Avanza DI en 4 bytes para saltar el espacio reservado
           dec     bx           ; Decrementa BX (contador de zonas)
           jne     siguiente    ; Si BX no es 0, repite para la siguiente zona

           retf                 ; Retorno de la función far
programa   endp
codigo     ends
           end     programa
;----------------------------------------------------------
;----------------------------------------------------------
codigo     ends
           end     programa