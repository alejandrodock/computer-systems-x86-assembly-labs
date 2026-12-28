               page    60,132
TITLE		Codigo ASCII
sceen	equ    0b800h
x0	equ   5
y0	equ   6
xinc	equ   3
;---------------------------------------------------------------
pila	segment	stack
	db		128  dup('pila')
pila	ends
;---------------------------------------------------------------
codigo	segment
program	proc	far
	assume	cs:codigo,ds:codigo,ss:pila
	push	ds
	sub	ax,ax
	push	ax
	push	cs
	pop	ds
	mov	ax,sceen
	mov	es,ax
	mov	di,(y0-5)*160 + 2*x0 + 20
	mov	si,0
tit1:
	mov	al,titulo1[si]
	cmp	al,'$'
	je	esctit2
	mov	es:[di],al
	inc	si
	add	di,2
	jmp	tit1
;--- ESCRIBE TITULO DOS
esctit2:
	mov	di,(y0-4)*160 + 2*x0 + 20
	mov	si,0
tit2:
	mov	al,titulo2[si]
	cmp	al,'$'
	je	bucles
	mov	es:[di],al
	inc	si
	add	di,2
	jmp	tit2
;-- bucles columnas
bucles:
	mov	cx,16
cols:
	mov	bl,16
	sub	bl,cl
	mov	al,bl
	mov	dl,xinc*2
	mul	dl
	mov	di,ax
	add	di,(y0-2)*160 + 2*x0
	mov	ah,0
	mov	al,bl
	mov	si,ax
	mov	al,lista[si]
	mov	es:[di],al
;-- bucles filas
	push	cx
	mov	cx,16
fils:
	mov	bh,16
	sub	bh,cl
	cmp	bl,0
	jne	posic
	mov	ah,0
	mov	al,bh
	mov	si,160
	mul	si
	mov	di,ax
	add	di,y0*160 + 2*(x0-4)
	mov	ah,0
	mov	al,bh
	mov	si,ax
	mov	al,lista[si]
	mov	es:[di],al

posic:
	mov	ah,0
	mov	al,bh
	mov	si,160
	mul	si
	mov	di,ax
	mov	al,bl
	mov	dl,xinc*2
	mul	dl
	add	di,ax
	add	di,y0*160 + 2*x0
	inc	n
	mov	al,n
	mov	es:[di],al
	loop	fils
	pop	cx
	loop	cols
fin:
	mov	ah,0
	int	16h
	ret
	db	-1
lista	db	'0123456789abcdef'
titulo1	db	'tabla de caracteres ASCII$'
titulo2	db	'XY, X = columna, Y = filas$'
n       db  0
program	endp
;-----------------------------------------------------
codigo	ends
	end     program
