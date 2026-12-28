.386
.387
; Escribe en pantalla el numero real -1964.9898
;-----------------------------------------------------
pila    segment para stack 'stack'
        dw      30 dup(0)
pila    ends
;-----------------------------------------------------
datos   segment para 'data'
real    dd  -1964.9898
temp    dw  ?
entero  dw  ?
fracc   dd  ?
diez    dd  10.0          ; Constante para multiplicar por 10
digito  dw  ?             ; Variable para almacenar el dígito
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
        fist    entero    ; Almacena parte entera
        fld     real
        fabs
        fsub
        fabs
        fstp    fracc     ; Almacena parte fraccionaria
        fwait
        mov     ax,entero
        mov     cx,0      ; Primera conversion
        mov     bx,10
ER2:
        inc     cx
        xor     dx,dx
        div     bx
        add     dl,'0'    ; Convierte a ASCII
        push    dx        ; y guarda en la pila
        or      ax,ax     ; Si ax = 0 cambia bandera Z
        jne     ER2
ER3:
        pop     dx        ; Saca de la pila el numero
        call    Pocar     ; ASCII y lo imprime
        loop    ER3
        mov     dl,'.'
        call    Pocar

; Parte fraccionaria
	mov     cx, 4		; Numero de digitos decimales a mostrar
ER4:
	fld     fracc		; Cargar la parte fraccionaria
	fmul    diez		; Multiplicar por 10
	fst     fracc		; Guardar el resultado para la siguiente iteracion
	frndint		      ; Redondear al entero mas cercano
	fistp   digito	; Almacenar el digito entero
	fld     fracc		; Cargar la parte fraccionaria
	fild    digito	; Cargar el digito como float
	fsub		        ; Restar el digito entero para obdiezer la nueva fraccion
	fstp    fracc		; Guardar la nueva parte fraccionaria
	mov     ax, digito
	add     al, '0'	; Convertir el digito a ASCII
	mov     dl, al
	call    Pocar		; Imprimir el digito
	loop    ER4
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

