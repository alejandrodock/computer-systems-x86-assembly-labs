title	Paleta
;-------------------------------------------------------------------------
;                     modo VBE (función VESA-BIOS 4F02h)
;                     ----------------------------------
;RX   x RY  x colores	BX (resolucion)
;--------------------------------------
;640  x 480 x 256	0101h
;800  x 600 x 256	0103h
;1024 x 768 x 256	0105h
;640  x 480 x 64K	0111h
;320  x 200 x 16M	010Fh
;640  x 480 x 16M	0112h
;
; Memoria(X,Y) = 0xA0000 + ( RX * Y ) + X
;-------------------------------------------------------------------------
;	                 definicion de constantes y simbolos
;	                 -----------------------------------
longx		equ 	100	; Ancho y
longy		equ	100	; largo de cada cuadro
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
posx	dw	0
posy	dw	0
vian	dw	?	;video antiguo
color	db	?
texto	db	'Cualquier tecla para salir..!$'
datos	ends
;-------------------------------------------------------------------------
codigo	segment para 'code'
program	proc	far
		assume	ss:pila,ds:datos,cs:codigo,es:datos
		push	ds
		sub	ax,ax
		push	ax
		mov	ax,datos
		mov	ds,ax
		mov	es,ax
		mov     ah,0fh		; Obtiene modo de video
		int     10h			; y
		mov     vian,ax		; lo guarda
		mov	ax,4F02h	; modo VBE (función VESA-BIOS 4F02h)
		mov	bx,0105h	; 1024x768x256
		int	10h

		mov	cx,0
		mov	dx,0
		mov	color,AmarilloB
		call	cuadro
		
		mov	dx,1835h
		call	pocur
		lea	dx,texto
		call	mensaje
		mov	ah,07h		; espera una tecla para terminar
		int	21h
		mov	ax,vian		; retorna a video antiguo
		mov     ah,00
		int     10h
		ret
program	endp
;-------------------------------------------------------------------------
cuadro	proc
cua01:
		call	linea
		mov	cx,0
		inc	dx
		cmp	dx,longy	; Control cantidad de lineas
		jne	cua01
		ret
cuadro	endp
;-------------------------------------------------------------------------
linea	proc
li01:		
		call	pixel
		inc	cx
		cmp	cx,longx	; Control ancho de linea
		jne	li01
		ret
linea	endp
;-------------------------------------------------------------------------
;	                            pone un pixel
;	                            -------------
pixel	proc
		mov     ah,0ch		; Pone un pixel
		mov     bh,00		; de color
		mov	al,color	; en la posición
		int     10h		; CX, DX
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
