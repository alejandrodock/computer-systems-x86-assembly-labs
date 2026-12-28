pila    segment stack
        dw 100 dup(0)
pila    ends

datos   segment
color   db   14       ; Amarillo
datos   ends

codigo  segment
program proc far
        assume ss:pila,ds:datos,cs:codigo
        push ds
        xor  ax,ax          ; Más eficiente que sub ax,ax
        push ax
        mov  ax,datos
        mov  ds,ax
        mov  ax,0a000h
        mov  es,ax

        ; Obtener modo de video actual
        mov  ah,0fh
        int  10h
        mov  bx,ax          ; Guardar modo en BX

        ; Cambiar a modo 13h (320x200, 256 colores)
        mov  ax,13h
        int  10h

        ; Limpiar la pantalla (fondo negro)
        mov  di,0
        mov  cx,64000       ; 320 * 200 = 64000 píxeles
        xor  al,al          ; Color 0 (negro)
        rep  stosb

        ; Dibujar los píxeles en las esquinas
        mov  al,[color]     ; Cargar color (14, amarillo)

        ; Esquina superior izquierda (0,0)
        mov  di,0
        mov  es:[di],al

        ; Esquina superior derecha (319,0)
        mov  di,319
        mov  es:[di],al

        ; Esquina inferior derecha (319,199)
        mov  di,199*320+319 ; 199*320 + 319
        mov  es:[di],al

        ; Esquina inferior izquierda (0,199)
        mov  di,199*320     ; 199*320 + 0
        mov  es:[di],al

        ; Esperar una tecla
        mov  ah,07
        int  21h

        ; Restaurar modo de video
        mov  ax,bx
        int  10h

        ; Terminar
        mov  ah,4Ch
        int  21h
program endp
codigo  ends
        end  program