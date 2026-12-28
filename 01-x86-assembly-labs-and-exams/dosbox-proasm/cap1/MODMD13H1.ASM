pila    segment stack
        dw 100 dup(0)
pila    ends

datos   segment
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

        ; Dibujar las líneas
        mov  dx,0           ; posx (en lugar de posx)
        mov  cx,319         ; 319 líneas
otro:
        mov  di,dx          ; DI = posx
        add  di,2*320       ; DI = posx + (posy=2)*320
        mov  bx,100         ; Longitud de la línea
        mov  al,dl          ; Color = posx (0 a 318)
li1:
        mov  es:[di],al     ; Dibujar píxel
        add  di,320         ; Avanzar a la siguiente fila
        dec  bx
        jnz  li1
        inc  dx             ; Siguiente columna
        loop otro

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