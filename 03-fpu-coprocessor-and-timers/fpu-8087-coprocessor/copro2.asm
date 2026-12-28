.386
.387
;program para calcular el sen(x) = cos(x-90)
;----------------------------------------------------------
pila	segment para stack 'stack'
	dw	30 dup(0)
pila	ends
;----------------------------------------------------------
datos	segment para 'data'
angulo	dw	45
seno	dw	0	;seno(angulo)
tem	dw	0	;Temporal
datos	ends
;----------------------------------------------------------
codigo	segment para 'code'
;codigo	segment use16
program	proc    far
	assume  ss:pila,ds:datos,cs:codigo,es:datos
	push	ds
	sub	ax,ax
	push	ax
	mov	ax,datos
	mov	ds,ax
	finit
	fild	angulo	;-+ angulo = angulo-90
	mov	tem,90	; |
	fild	tem	; |
	fsubp	st(1),st;-+
	fldpi		;-+ angulo a radianes
	fmulp	st(1),st; |
	mov	tem,180	; |
	fild	tem	; |
	fdiv		;-+
	fsin		; sen(x) = cos(x-90)
	mov	tem,100	;-+ escalamos el resultado
	fild	tem	; | para graficar
	fmulp	st(1),st; |
	frndint		;-+
	fistp	seno	; guarda sen(x) escalado
	ret
program	endp
;----------------------------------------------------------
codigo	ends
	end     program

