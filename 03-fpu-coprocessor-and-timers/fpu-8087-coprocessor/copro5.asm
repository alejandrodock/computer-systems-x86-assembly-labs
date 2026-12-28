.386
.387
;Grafica la funcion y = sen(x)
;-------------------------------------------------------------------------
pila	segment para stack 'stack'
	dw	30 dup(0)
pila	ends
;-------------------------------------------------------------------------
datos	segment para 'data'
MAXX	equ	640
MAXY	equ	480
GREEN	=	10
WHITE	=	07
YELLOW	=	14
CICLO	equ	360
DELTA	equ	1
N	equ	CICLO/DELTA	;numero de muestras
DESX	equ	60		;desplazamiento en el eje x
DESY	equ	MAXY/2		;desplazamiento en el eje y
seriex	dw	N dup(0)	;angulos en el eje x
seriey	dw	N dup(0)	;sen(angulo)
tem	dw	0
vian	dw	0
datos	ends
;-------------------------------------------------------------------------
codigo	segment use16
program	proc    far
	assume  ss:pila,ds:datos,cs:codigo,es:datos
	push	ds
	sub	ax,ax
	push	ax
	mov	ax,datos
	mov	ds,ax
	mov	cx,N		;numero de puntos a generar
	mov	si,0
	mov	ax,0
SEXY1:
	mov	seriex[si],ax	;crea las series
	call	senox		;x, sen(x)
	add	ax,DELTA
	inc	si
	inc	si
	loop	SEXY1
	call	omovi
	mov	al,12h		;pone modo de video 640x480, 16 colores
	call	pmovi
	call	ejes
	mov	cx,N		;numero de puntos a graficar
	mov	si,0
GRAF1:
	push	cx
	mov	cx,seriex[si]	;filas
	add	cx,DESX		;desplazamiento en x
	mov	dx,seriey[si]	;columnas
	neg	dx
	add	dx,DESY		;nivel DC
	mov     al,GREEN
	call	punto
	inc	si
	inc	si
	pop	cx
	loop	GRAF1
	mov	ah,08h		;lee de teclado
	int	21h
	mov	ax,vian		;repone video original
	call	pmovi
	ret
program	endp
;-------------------------------------------------------------------------
;                         Calcula el seno de un angulo
;                         ----------------------------
senox	proc
	finit
	fild	seriex[si]	;calcula angulo-90
	mov	tem,90
	fild	tem
	fsubp	st(1),st
	fldpi			;convierte angulo a radianes
	fmulp	st(1),st
	mov	tem,180
	fild	tem
	fdiv
	fsin			;calcula sen(x) = cos(x-90)
	mov	tem,maxy/4	;escalamos el resultado
	fild	tem		;para graficar
	fmulp	st(1),st
	frndint
	fistp	seriey[si]	;guardamos valor de sen(x)
	ret
senox	endp
;-------------------------------------------------------------------------
;                            Obtiene modo de video
;                            ---------------------
omovi   proc
        mov     ah,0fh
        int     10h
        mov     vian,ax
        ret
omovi   endp
;-------------------------------------------------------------------------
;                             Pone modo de video
;                             ------------------
pmovi  	proc
       	mov     ah,00
       	int     10h
       	ret
pmovi  	endp
;-------------------------------------------------------------------------
;                               pone un punto
;                               -------------
punto  	proc
       	mov     ah,0ch
       	mov     bh,00          ;pagina 0
       	int     10h
       	ret
punto  	endp
;-------------------------------------------------------------------------
ejes	proc
	mov	cx,0		;eje x
	mov	dx,MAXY/2
	mov	al,YELLOW
EJE1:
	call	punto
	inc	cx
	cmp	cx,MAXX
	jne	EJE1

	mov	dx,0		;eje y
	mov	cx,MAXX/2
	mov	al,YELLOW
EJE2:
	call	punto
	inc	dx
	cmp	dx,MAXY
	jne	EJE2
	ret
ejes	endp
;-------------------------------------------------------------------------
codigo	ends
	end     program

