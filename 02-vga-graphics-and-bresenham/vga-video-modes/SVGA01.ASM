title	Paleta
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
;
; Memoria(X,Y) = 0xA0000 + ( RX * Y ) + X
;-------------------------------------------------------------------------
;	                 definicion de constantes y simbolos
;	                 -----------------------------------
amarillo	=	6
azul		=	9
verde		=	10
celeste		=	11
amarilloB	=	14
blanco		=	15
NCX			equ 25	; Maximo numero de cuadros en X
NCY			equ	11	; Maximo numero de cuadros en Y
;-------------------------------------------------------------------------
pila	segment	para stack 'stack'
		dw	64 dup(?)
pila	ends
;-------------------------------------------------------------------------
datos	segment	para 'data'
longx	dw	20		; Ancho y
longy	dw	20		; largo de cada cuadro
posx	dw	10		; esquina superior
posy	dw	10		; izquierda de un cuadro
auxx	dw	0
auxy	dw	0
Ncuax	dw	0		; Cantidad de cuadros en X
Ncuay	dw	0		; Cantidad de cuadros en Y
vian	dw	?		;video antiguo
color	db	?
texto	db	'Cualquier tecla para salir..!$'
datos	ends
;-------------------------------------------------------------------------
codigo	segment para 'code'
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
		
		push 	posx		; Guarda valores
		push	posy		; iniciales de posx y posy
		mov		color,00
otro:
		mov		dx,posy
		mov		cx,posx
		call	cuadro
		inc		color
		mov		ax,longx	; Actualiza posx
		add		posx,ax		; para dibujar un nuevo cuadro
		inc		Ncuax		; Nuevo cuadro de otro color
		cmp		Ncuax,NCX
		jne		otro
		
		pop		posy		; Recupera
		pop		posx		; posx y posy
		mov		ax,longy	; siguiente
		add		posy,ax		; fila de cuadros
		mov		Ncuax,0		; Nueva fila de cuadros
		inc		Ncuay
		cmp		Ncuay,NCY
		push 	posx		; Guarda
		push	posy		; posx y posy
		jne		otro
		pop		posx		; desempilar
		pop		posy		; posx y posy
		
		mov		dx,1835h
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
;                              Dibuja un cuadro
;                              ----------------
cuadro	proc
cua01:
		call	linea
		mov		cx,posx
		mov		ax,posy
		add		ax,longy
		inc		dx
		cmp		dx,ax	; Control cantidad de lineas
		jne		cua01
		ret
cuadro	endp
;-------------------------------------------------------------------------
;                            Dibuja una linea
;                            ----------------
linea	proc
li01:		
		call	pixel
		mov		ax,longx
		add		ax,posx
		inc		cx
		cmp		cx,ax	; Control ancho de linea
		jne		li01
		ret
linea	endp
;-------------------------------------------------------------------------
;	                            pone un pixel
;	                            -------------
pixel	proc
		push	ax
		mov     ah,0ch		; Pone un pixel
		mov     bh,00		; de color
		mov		al,color	; en la posición
		int     10h			; CX, DX
		pop		ax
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
;	                          Escribe un texto
;	                          ----------------
Mensaje	proc
		mov	ah,9
		int	21h
		ret
Mensaje	endp
;-------------------------------------------------------------------------
codigo	ends
		end	program