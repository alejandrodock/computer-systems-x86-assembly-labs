       page 60,132
title  EXJUMP Ilustracion de JUMP para bucles
;-----------------------------------------------------
pila   segment stack
       dw      32 dup('la')
pila   ends
;-----------------------------------------------------
datos  segment
asc1   db     '13091973'
bcd1   db     '0000'
datos  ends
;-----------------------------------------------------
codigo segment
inicio proc    far
       assume  cs:codigo,ss:pila,ds:datos
       push    ds
       sub     ax,ax
       push    ax
       mov     ax,datos
       mov     ds,ax
       lea     si,asc1+6
       lea     di,bcd1+3
       call    as2bcd
       ret
inicio endp
;----------------as2bcd de ASCII a BCD----------------
;                ---------------------
as2bcd proc
       mov     cl,04   ; para el desplazamiento
       mov     dx,04   ; cantidad de bytes BCD
a2b:
       mov     ax,[si]
       xchg    ah,al
       shl     al,cl   ; Convierte de
       shl     ax,cl   ; ASCII a BCD enpaquetado
       mov     [di],ah ; y guarda
       dec     si
       dec     si
       dec     di
       dec     dx
       jnz     a2b
       ret
as2bcd endp
;-----------------------------------------------------
codigo ends
       end     inicio
