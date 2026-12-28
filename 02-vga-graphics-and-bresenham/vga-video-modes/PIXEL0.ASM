        page     60,132
title   GRAPH    Modos graficos
;--------------------------------------------------------------
pila segment para stack 'stack'
        dw      32 dup(?)
pila ends
;--------------------------------------------------------------
datos  segment para 'data'
fila    dw      80
columna	dw      100
vian	dw      00          ;video antiguo
color   db      10
datos  ends
;--------------------------------------------------------------
codigo  segment para 'code'
begin   proc    far
        assume  ss:pila,ds:datos,cs:codigo
        push    ds
        sub     ax,ax
        push    ax
        mov     ax,datos
        mov     ds,ax

        call    omovi	;Obtiene modo de video
	mov     al,13h	;Modo 13h 320x200x256
        call    pmovi
        call    linea
	mov	ah,7
	int	21h
	mov	al,07	;Modo texto 80x25	
	call	pmovi
        ret
begin   endp
;--------------------------------------------------------------
;                       Dibuja una linea
;                       ----------------
linea  proc
        mov     dx,fila
        mov     cx,columna
otro:
        call    pixel       ;un pixel
        inc     cx
        cmp     cx,150
        jne     otro
        ret
linea  endp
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
pixel   proc
        mov     ah,0ch
        mov     al,color
        mov     bh,00          ;pagina
        int     10h
        ret
pixel   endp
;--------------------------------------------------------------
codigo  ends
        end     begin