.386	;habilita las instrucciones
.387	;del coprocesador matematico
title	Circunferencia
;-------------------------------------------------------------------------
;                     modo VBE (función VESA-BIOS 4F02h)
;                     ----------------------------------
;RX   x RY  x colores	BX (resolucion)
;--------------------------------------
;640  x 480 x 256		0101h
;800  x 600 x 256		0103h
;1024 x 768 x 256		0105h
;640  x 480 x 64K		0111h
;320  x 200 x 16M		010Fh
;640  x 480 x 16M		0112h
;-------------------------------------------------------------------------
; Memoria(X,Y) = 0xA0000 + ( RX * Y ) + X
;-------------------------------------------------------------------------
;	x = radio*cos(theta)
;	y = radio*sen(theta)		(x)^2 + (y)^2 = (radio)^2
;-------------------------------------------------------------------------
;	                 definicion de constantes y simbolos
;	                 -----------------------------------
N			equ	1	;360 muestras si N=1
longx		equ 1024
longy		equ	768
despX		equ	longx/2		;desplazamiento en el eje x
despY		equ	longy/2		;desplazamiento en el eje y
amarillo	=	6
azul		=	9
verde		=	10
celeste		=	11
amarilloB	=	14
blanco		=	15
;-------------------------------------------------------------------------
pila	segment	para stack 'stack'
		dw	64 dup(?)
pila	ends
;-------------------------------------------------------------------------
datos	segment	para 'data'
radio	dw	380	;Varie el radio
coorX	dw	360/N dup(?)
coorY	dw	360/N dup(?)
theta	dw	?	;theta hasta 360º o 0º
factor	dw	?	;factor para conversion de theta en radianes
vian	dw	?	;video antiguo
color	db	?
texto	db	'Cualquier tecla para salir..!$'
datos	ends
;-------------------------------------------------------------------------
codigo	segment use16	para 'code'
program	proc	far
		assume	ss:pila,ds:datos,cs:codigo,es:datos
		push	ds
		sub		ax,ax
		push	ax
		mov		ax,datos
		mov		ds,ax
		mov		es,ax
		mov     ah,0fh		; Obtiene modo de video
		int     10h			; y
		mov     vian,ax		; lo guarda
		mov		ax,4F02h	; modo VBE (función VESA-BIOS 4F02h)
		mov		bx,0105h	; 1024x768x256
		int		10h
		mov		cx,255
		mov		color,0
otro:		
		call	vector
		inc		color
		call	plot
		sub		radio,1
		loop	otro
		mov		dx,1832h
		call	pocur
		lea		dx,texto
		call	mensaje
		mov		ah,07h		; espera una tecla para terminar
		int		21h
		mov		ax,vian		; retorna a video antiguo
		mov     ah,00
		int     10h
		ret
program	endp
;-------------------------------------------------------------------------
;      calcula las coordenadas X e Y a partir del radio y el theta
;      -----------------------------------------------------------
polarXY	proc
		finit				;inicializa todo ST
		fild	theta[si]	;carga theta a ST(0) apuntado por SI
		fldpi				;carga pi=3.14159.. a ST(0)
		fmul	st,st(1)	;multiplica ST(0)*ST(1)=ST(0)
		mov		factor,180
		fild	factor[si]	;carga factor=180 a ST(0) apuntado por SI
		fdivr	st,st(1)	;calcula division inversa ST(0)=1/(ST(0)/ST(1))
		fsincos				;calcula coseno y seno de ST(0)
		fild	radio[si]	;carga radio a ST(0) apuntado por SI
		fmul	st,st(1)	;multiplica ST(0)*ST(1)=ST(0)
		frndint				;pone a entero ST(0)
		fistp	coorX[di]	;deposita a coorX ST(0) apuntado por DI
		fild	radio[si]	;carga radio a ST(0) apuntado por SI
		fmul	st,st(2)	;multiplica ST(0)*ST(2)=ST(0)
		frndint				;pone a entero ST(0)
		fistp	coorY[di]	;deposita a coorY ST(0) apuntado por DI
		ret
polarXY	endp
;-------------------------------------------------------------------------
;               Genera X e Y como vectores [x0,x1,x2,...]
;               --------------------------------------------
vector	proc
		push	cx
		mov		cx,360/N	;numero de puntos a generar
		mov		si,0
		mov		di,0
		mov		ax,0
pro1:
		mov		theta,ax
		call	polarXY		;calcula los puntos de la
		add		ax,N		;circunferencia en forma polarXY
		inc		di
		inc		di
		loop	pro1
		pop		cx
		ret
vector	endp		
;-------------------------------------------------------------------------
;	                    grafica los puntos generados
;	                    ----------------------------
plot	proc
		push	cx
		mov		cx,360/N		;numero de puntos a plot
		mov		si,0
plo1:
		push	cx
		mov		cx,coorX[si]	; Cambia el origen
		add		cx,despX		; de las coordenadas
		mov		dx,coorY[si]	; X e Y del extremo superior
		neg		dx				; izquierdo al
		add		dx,despY		; dentro de la pantalla
		mov     al,color
		call	pixel
		inc		si
		inc		si
		pop		cx
		loop	plo1
		pop		cx
		ret
plot	endp
;-------------------------------------------------------------------------
;	                            pone un pixel
;	                            -------------
pixel	proc
		mov     ah,0ch
		mov     bh,00
		int     10h
		ret
pixel	endp
;-------------------------------------------------------------------------
;	                            Poner cursor
;	                            ------------
PoCur	proc
		mov		ah,2
		mov		bh,0
		int		10h
		ret
PoCur	endp
;-------------------------------------------------------------------------
;	                       Despliega en pantalla
;	                       ---------------------
Mensaje	proc
		mov	ah,9
		int	21h
		ret
Mensaje	endp
;-------------------------------------------------------------------------
codigo	ends
		end	program