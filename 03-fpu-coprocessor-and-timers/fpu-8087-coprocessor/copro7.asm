.286
.287
; Lee un numero real desde teclado
;-------------------------------------------------------------------------
pila	segment para stack 'stack'
		dw	30 dup(0)
pila	ends
;-------------------------------------------------------------------------
datos	segment para 'data'
signo	db	?
temp	dw	?
diez	dd	10.0
datos	ends
;-------------------------------------------------------------------------
codigo	segment para 'code'
program	proc    far
	assume  ss:pila,ds:datos,cs:codigo,es:datos
	push    ds
	sub     ax,ax
	push    ax
	mov     ax,datos
	mov     ds,ax
	fldz
	mov	signo,0
	call	CoCar
	cmp	al,'-'
	jne	LE1
	mov	signo,0ffh
	jmp	LE3
LE1:
	cmp	al,'+'
	je	LE3
	cmp	al,'0'
	jb	LE2
	cmp	al,'9'
	ja	LE2
	jmp	LE4
LE2:
	ret
LE3:
	call	CoCar
LE4:
	cmp	al,'.'
	je	LE7
	cmp	al,'0'
	jb	LE5
	cmp	al,'9'
	ja	LE5
	fmul	diez
	xor	ah,ah
	sub	al,'0'
	mov	temp,ax
	fiadd	temp
	jmp	LE3
LE5:
	cmp	signo,0
	jne	LE6
	ret
LE6:
	fchs
	ret
LE7:
	fld1
	fdiv	diez
LE8:
	call	CoCar
	cmp	al,'0'
	jb	LE9
	cmp	al,'9'
	ja	LE9
	xor	ah,ah
	sub	al,'0'
	mov	temp,ax
	fild	temp
	fmul	st,st(1)
	fadd	st(2),st
	fcomp
	fdiv	diez
	jmp	LE8
LE9:
	fcomp
	jmp	LE5
program	endp
;-------------------------------------------------------------------------
;                   Consigue un caracter desde teclado
;                   ----------------------------------
CoCar	proc
	mov	ah,6
	mov	dl,0ffh
	int	21h
	jz	CoCar
	ret
CoCar	endp
;-------------------------------------------------------------------------
codigo	ends
	end	program

