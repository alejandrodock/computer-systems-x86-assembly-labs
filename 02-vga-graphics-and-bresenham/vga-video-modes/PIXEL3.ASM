        page     60,132
title   GRAPH    Modos graficos
;--------------------------------------------------------------
;                        Observaciones
;                        -------------
;Dibuja la bandera de BOLIVIA en el modo 12h de 640 filas x 480
;columnas. Para desplegar el mensaje se trata la pantalla  como
;de texto 80x25
;--------------------------------------------------------------
codigo   segment
         org    100h
         assume cs:codigo
inicio:
         jmp    programa
;--------------------------------------------------------------
;                     Definicion de datos
;                     -------------------
;Posicion
		fila    dw      010
		columna dw      580
;tamano
		finF   dw      020
		finC   dw      640

vian	dw      00          ;video antiguo
r		db      12          ;rojo
a		db      14          ;amarillo
v		db      02          ;verde
c		db      06          ;cafe
mensaje	db      'BOLIVIA',24h
salida	db      'digite f para terminar',24h
;--------------------------------------------------------------
programa:
        call    omovi       ;Obtiene modo de video
        mov     al,12h      ;modo de video
        call    pmovi       ;Pone modo de video

        mov     ax,fila
        push    ax

        mov     al,r
        call    dibujo

        call    posi
        mov     al,a
        call    dibujo

        call    posi
        mov     al,v
        call    dibujo

        pop     ax
        sub     ax,5
        mov     fila,ax

        call    palo
        mov     al,c
        call    dibujo
        mov     dx,0349h
        call    poner
        lea     dx,mensaje
        call    texto

        mov     dx,181dh
        call    poner
        lea     dx,salida
        call    texto

        call    fin
        int     20h
;--------------------------------------------------------------
;                       Dibuja una franja
;                       -----------------
dibujo  proc
        mov     dx,fila
otro1:
        mov     cx,columna
otro:
        call    punto       ;una linea
        inc     cx
        cmp     cx,finC
        jne     otro
        inc     dx
        cmp     dx,finF
        jne     otro1
        ret
dibujo  endp
;--------------------------------------------------------------
;                    Obtiene modo de video
;                    ---------------------
omovi   proc
        mov     ah,0fh
        int     10h
        mov     vian,ax
        ret
omovi   endp
;--------------------------------------------------------------
;                     Pone modo de video
;                     ------------------
pmovi   proc
        mov     ah,00
        int     10h
        ret
pmovi   endp
;--------------------------------------------------------------
;                        pone un punto
;                        -------------
punto   proc
        mov     ah,0ch
        mov     bh,00          ;pagina
        int     10h
        ret
punto   endp
;--------------------------------------------------------------
;                 Calcula posicion de color
;                 -------------------------
posi    proc
        mov     ax,finF
        mov     bx,fila
        mov     fila,ax
        sbb     ax,bx      ;finF - fila
        add     finF,ax
        ret
posi    endp
;--------------------------------------------------------------
;                         Dibuja el mastil
;                         ----------------
palo    proc
        add     ax,150
        mov     finF,ax
        mov     ax,columna
        mov     finC,ax
        sub     ax,3
        mov     columna,ax
        ret
palo    endp
;--------------------------------------------------------------
;            Pone el cursor para desplegar mensaje
;            -------------------------------------
poner   proc
        mov     ah,02
        int     10h
        ret
poner   endp
;--------------------------------------------------------------
;                    Despliega el mensaje
;                    --------------------
texto   proc
        mov     ah,09
        int     21h
        ret
texto   endp
;--------------------------------------------------------------
;                        Termina el programa
;                        -------------------
fin     proc
fin1:
        mov     ah,07
        int     21h
        cmp     al,'f'
        jne     fin1
        mov     ax,vian
        call    pmovi
        ret
fin     endp
;--------------------------------------------------------------
codigo  ends
        end     inicio