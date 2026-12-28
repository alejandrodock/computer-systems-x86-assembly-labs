        page     60,132
title   GRAPH    Modos graficos
;--------------------------------------------------------------
pila segment para stack 'stack'
        dw      32 dup(?)
pila ends
;--------------------------------------------------------------
datos  segment para 'data'
fila    dw      80
columna dw      100
vian	dw      00          ;video antiguo
color   db      20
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
	mov     al,13h	;Modo
        call    pomovi	;Pone modo de video
        call    dibujo
	mov	ah,07
	int	21h
	mov	al,07
	call	pomovi
        ret
begin   endp
;--------------------------------------------------------------
;                       Dibuja un cuadro
;                       ----------------
dibujo  proc
        mov     dx,fila
otro1:
        mov     cx,columna
otro:
        call    pixel       ;una pixel
        inc     cx
        cmp     cx,150
        jne     otro
        inc     dx
        cmp     dx,150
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
pomovi	proc
        mov     ah,00
        int     10h
        ret
pomovi	endp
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