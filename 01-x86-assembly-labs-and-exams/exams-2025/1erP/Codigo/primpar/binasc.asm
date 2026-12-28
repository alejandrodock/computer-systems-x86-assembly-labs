       page 60,132
title  BIN_ASC De ascii a binario hexadecimal
;-----------------------------------------------------
pila   segment stack
       dw      32 dup('la')
pila   ends
;-----------------------------------------------------
datos  segment
valasc db     4 dup(0)
valbin dw     04d2h
datos  ends
;-----------------------------------------------------
codigo segment
inicio proc   far
       assume cs:codigo,ss:pila,ds:datos
       push   ds
       sub    ax,ax
       push   ax
       mov    ax,datos
       mov    ds,ax

       mov    cx,0ah        ;factor de division
       lea    si,valasc+3
       mov    ax,valbin
otro:
       cmp    ax,0ah        ;si Nro. binario < 10
       jb     fin           ;terminar
       xor    dx,dx         ;divide dx:ax
       div    cx            ;entre cx
       or     dl,30h        ;guarda resto
       mov    [si],dl       ;como ascii
       dec    si
       jmp    otro
fin:
       or     al,30h        ;guarda ultimo cociente
       mov    [si],al       ;como ascii
       ret
inicio endp
;-----------------------------------------------------
codigo ends
       end     inicio
           
