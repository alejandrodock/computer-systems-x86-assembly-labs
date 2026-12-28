        page    65,132
title   TITULO DEL inicio
;-----------------------------------------------------
if1
        include c:pi.jas
endif
;--------------------Segmento de pila-----------------
;                    ----------------
pila    segment para stack 'stack'
        dw      32   dup(?)
pila    ends
;-------------------Segmento de datos-----------------
;                   -----------------
datos  segment para 'data'
fibbo  dw 0,1,?
       myPI  ; El numero pi leido de c:pi.jas
datos  ends
;------------------Segmento de codigo-----------------
;                  ------------------
codigo segment para 'code'
inicio proc    far
       assume  ss:pila,ds:datos,cs:codigo,es:datos
       push    ds
       sub     ax,ax
       push    ax
       mov     ax,datos
       mov     ds,ax
       mov     ax,0B800h
       mov     es,ax

       mov     dx,0000
       call    pocur
       lea     dx,pi
       call    esCad

       mov     al,0Ah
       mov     di,fibbo[2]
       stosb
       mov     cx,17
otro:
       call    myFib
       mov     ax,fibbo[4]
       shr     ax,1
       jnc     otro1       ; if fibbo[n] it's odd
       mov     di,fibbo[4] ; change attrib
       mov     al,02h
       stosb
otro1:
       loop    otro
       ret
inicio endp
;---------------------Dibuja un menu------------------
;                     --------------
myFib  proc
       push    ax
       mov     ax,fibbo[0]
       add     ax,fibbo[2]
       mov     fibbo[4],ax
       mov     ax,fibbo[2]
       mov     fibbo[0],ax
       mov     ax,fibbo[4]
       mov     fibbo[2],ax
       pop     ax
       ret
myFib  endp
;--------------------Pone el cursor-------------------
;                    --------------
pocur  proc
       mov     ah,02
       mov     bh,00      ; Pagina
       int     10h
       ret
pocur  endp
;------------------Escribe una cadena-----------------
;                  ------------------
esCad  proc
       mov     ah,09
       int     21h
       ret
esCad  endp
;-----------------------------------------------------
codigo ends
       end     inicio
