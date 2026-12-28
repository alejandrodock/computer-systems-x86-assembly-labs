        page 60,132
title   De ASCII a Binario hexadecimal
;-----------------------------------------------------
pila    segment stack
        dw	32 dup('la')
pila    ends
;-----------------------------------------------------
datos   segment
valasc  db     '1234'
valbin  dw     0
lonasc  dw     4
facmul  dw     1
datos   ends
;-----------------------------------------------------
codigo segment
inicio proc   far
       assume cs:codigo,ss:pila,ds:datos
       push   ds
       sub    ax,ax
       push   ax
       mov    ax,datos
       mov    ds,ax

       call   ascbin
       ret
inicio endp
;------------Convierte de ASCII a Binario-------------
;               ----------------------------
ascbin proc
       mov     cx,0ah       ;factor de multiplicacion
       lea     si,valasc    ;inicializa valor ASCII
       mov     bx,lonasc    ;longitud del valor ASCII
bina:
       mov     al,[si+bx-1] ;selecciona Car. ASCII
       and     ax,000fh     ;y borra los 3's
       mul     facmul       ;por factor de 10
       add     valbin,ax    ;suma a valor binario
       mov     ax,facmul    ;obtiene nuevo
       mul     cx           ;factor de 10
       mov     facmul,ax
       dec     bx           ;otro Car. ASCII
       jnz     bina
       ret
ascbin endp
;-----------------------------------------------------
codigo ends
       end	inicio

