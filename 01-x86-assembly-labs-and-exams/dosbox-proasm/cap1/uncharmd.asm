page    65,132
title   TITULO DEL inicio
;------------------------------------------------------------------
;                           Segmento de pila
;                           ----------------
pila    segment para stack 'stack'
        dw      32   dup(?)
pila    ends
;------------------------------------------------------------------
;                           Segmento de código
;                           -----------------
codigo  segment para 'code'
inicio  proc    far
        assume  ss:pila,cs:codigo
        ; Limpiar la pantalla
        mov  ax,0600h   ; AH=06 (desplazar), AL=0 (limpiar)
        mov  bh,07h     ; Atributo (blanco sobre negro)
        mov  cx,0000h   ; Esquina superior izquierda
        mov  dx,184Fh   ; Esquina inferior derecha
        int  10h

        ; Posicionar el cursor
        mov  ax,0200h   ; AH=02 (posicionar cursor)
        mov  dx,0C28h   ; DH=12 (fila), DL=40 (columna)
        mov  bh,00h     ; Página 0
        int  10h

        ; Escribir el carácter 'J'
        mov  ax,0900h+'J' ; AH=09 (escribir carácter), AL='J'
        mov  bx,0007h   ; BH=0 (página), BL=07 (atributo)
        mov  cx,1       ; Repetir 1 vez
        int  10h

        ; Esperar una tecla
        mov  ah,07h
        int  21h

        ; Terminar
        mov  ax,4C00h   ; AH=4C (terminar), AL=0 (código de salida)
        int  21h
inicio  endp
;------------------------------------------------------------------
codigo  ends
        end     inicio