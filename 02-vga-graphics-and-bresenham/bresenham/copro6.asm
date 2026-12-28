.386
.387
; Escribe en pantalla el numero real -1964.9898
;-----------------------------------------------------
pila    segment para stack 'stack'
        dw      30 dup(0)
pila    ends
;-----------------------------------------------------
datos   segment para 'data'
real    dd	-1964.9898
temp    dw	?
entero  dw	?
fracc   dd	?
datos   ends
;-----------------------------------------------------
codigo  segment use16 para 'code'
program proc    far
        assume  ss:pila,ds:datos,cs:codigo,es:datos
        push    ds
        sub     ax,ax
        push    ax
        mov     ax,datos
        mov     ds,ax
        call    EsReal
        ret
program	endp
;-----------------------------------------------------
EsReal  proc
        fstcw   temp
        or      temp,0c00h
        fldcw   temp
        fld     real
        ftst
        fstsw   ax
        and     ax,4500h
        cmp     ax,0100h
        jne     ER1
        mov     dl,'-'
        call    Pocar
ER1:
        fabs
        frndint
        fist    entero    ;almacena parte entera
        fld     real
        fabs
        fsub
        fabs
        fstp    fracc     ;almacena parte fraccionaria
        fwait
        mov     ax,entero
        mov     cx,0      ;primera conversion
        mov     bx,10
ER2:
        inc     cx
        xor     dx,dx
        div     bx
        add     dl,'0'    ;convierte a ascii
        push    dx        ;y guarda en la pila
        or      ax,ax     ;si ax = 0 cambia bandera Z
        jne     ER2
ER3:
        pop     dx        ;saca de la pila el numero
        call    Pocar     ;ascii y lo imprime
        loop    ER3
        mov     dl,'.'
        call    Pocar
        mov     dx,word ptr fracc     ;lee parte
        mov     ax,word ptr fracc + 2 ;fraccionaria
        mov     cx,8
ER4:
        shl     ax,1     ;convierte a binario
        rcl     dx,1     ;la parte fraccionaria
        loop    ER4
        or      ax,8000h ;coloca el bit implicito
        mov     bx,10
ER5:
        mul     bx       ;convierte la parte
        push    ax       ;fraccionaria a
        add     dl,'0'   ;ascii
        call    Pocar
        pop     ax
        or      ax,ax
        jnz     ER5
        ret
EsReal  endp
;-----------------------------------------------------
;Escribe en la pantalla el caracter del registro dl
Pocar   proc
        mov     ah,6
        int     21h
        ret
Pocar   endp
;-----------------------------------------------------
codigo  ends
        end     program

