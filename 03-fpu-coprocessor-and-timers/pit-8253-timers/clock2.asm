pila    segment stack
        dw 100 dup(0)
pila    ends
;----------------------------------------------------------
datos	segment
valasc	db	10 dup(0)
valbin	dw	0,0
diez	db	10		; a ASCII
Desp	dw	9

num	db	0ch,12h,12h,12h,12h,0ch,00h	; 0
	db	04h,0ch,14h,04h,04h,1eh,00h	; 1
	db	0ch,12h,02h,0ch,10h,1eh,00h	; 2
	db	1ch,02h,0ch,02h,12h,0ch,00h	; 3
	db	02h,12h,12h,1eh,02h,02h,00h	; 4
	db	1eh,10h,1ch,02h,02h,1ch,00h	; 5
	db	0eh,10h,1ch,12h,12h,0ch,00h	; 6
	db	1eh,02h,04h,08h,08h,08h,00h	; 7
	db	0ch,12h,0ch,12h,12h,0ch,00h	; 8
	db	0ch,11h,11h,0eh,01h,1ch,00h	; 9
	db	00h,04h,04h,00h,04h,04h,00h	; :

pix	db	0	; 'o' para dibujar
			; 20h para borrar
x       db	0	; Para controlar las posiciones de bit
y       db	0
fil     dw	0	; Para controlar posiciones de un caracter
col     dw	0
posx	dw	0	; Para controlar posiciones de los carateres
posy    dw	0
CA      dw	0	; CA=0 caracter, CA=1 atributo
atrib   db	1ch
Tick	dw	0	; Variables de tiempo
Cont	db	0
K	equ	0	; Constante para manejar el retardo
PoNum	=	0	; Para posicionar numero en pantalla
mensaje	db	'Salir con cualquier tecla...$'
datos   ends
;----------------------------------------------------------
codigo	segment
program	proc	far
        assume	ss:pila,ds:datos,cs:codigo
        push	ds
        sub	ax,ax
        push	ax
        mov	ax,datos
        mov	ds,ax
        mov	ax,0b800h	; Parrafo del segmento*16
        mov	es,ax
	call	bopan
	lea	dx,mensaje
	mov	ah,09
	int	21h
otro:
	call	cuenta
	mov	ah,0bh		; lee estado
	int	21h		; de teclado
	cmp	al,0ffh
	jne	otro
        ret
program endp
;----------------------------------------------------------
cuenta	proc
	mov	posy,10
	mov	posx,70
	mov	Desp,9
	mov	ah,0
	int	1ah
	mov	valbin+2,dx	;guardar contador cx:dx
	mov	valbin,cx
	lea	di,valbin+2
	mov	ax,[di]
	lea	si,valasc	; Convierte
	add	si,Desp		; de binario
	call	binasc		; a ASCII
	dec	di
	mov	ax,[di]
	call	binasc
	call	letra		; Dibuja
	mov	cont,9
cue1:
	dec	Desp		; cinco
	sbb	posx,7
	call	letra		; caracteres
	dec	cont
	cmp	cont,0
	jne	cue1
	call	retardo
	mov	posx,70		; Borra cinco
	mov	Desp,9
	call	bolet
	mov	cont,9		; cinco
cue2:
	dec	Desp
	sbb	posx,7
	call	bolet		; caracteres
	dec	cont
	cmp	cont,0
	jne	cue2
	ret
cuenta	endp
;----------------------------------------------------------
;                   Despliega el contador
;                   ---------------------
letra	proc
	lea	si,num		;escribir caracter
	mov	ax,7
	lea	bx,valasc
	add	bx,Desp
	mul	byte ptr[bx]
	add 	si,ax
	mov	pix,'o'
	call	font
	ret
letra	endp
;----------------------------------------------------------
;                      borra contador
;                      --------------
bolet	proc
	lea	si,num		;borrar caracter
	mov	ax,7
	lea	bx,valasc
	add	bx,Desp
	mul	byte ptr[bx]
	add 	si,ax
	mov	pix,20h
	call	font
	ret
bolet	endp
;----------------------------------------------------------
;              Convierte de binario a ASCII
;              ----------------------------
binasc	proc
	mov     cx,0ah	;factor de division
bias1:
	cmp     ax,0ah	;si Nro. binario < 10
	jb      bias2	;terminar
	xor     dx,dx	;divide dx:ax
	div     cx	;entre cx
	mov     [si],dl	;guarda resto
	dec     si
	jmp     bias1
bias2:
	mov     [si],al	;guarda ultimo cociente
	ret
binasc	endp
;----------------------------------------------------------
;             Dibuja un caracter en pantalla
;             ------------------------------
font	proc
	mov	bx,posy
	mov	cx,posx
	mov	fil,bx
        mov	y,7	; Fila del caracter
fo1:
        mov	x,8	; Columna del caracter
        mov	col,cx
        mov	al,[si]
fo2:
        shl	al,1
        jnc	fo3
        call	punto
fo3:
        inc	col
        dec	x
        cmp	x,0
        jne	fo2
        inc	si
        inc	fil
        dec	y
        cmp	y,0
        jne	fo1
		ret
font	endp
;----------------------------------------------------------
;                Dibuja un punto en pantalla
;                ---------------------------
punto   proc
        push	ax
	push	bx
        mov	CA,0	; Caracter
        call	pomem
        mov	al,pix
        mov	es:[bx+di],al
        mov	CA,1	; Atributo
        call	pomem
        mov	al,atrib
        mov	es:[bx+di],al
	pop	bx
        pop	ax
        ret
punto   endp
;----------------------------------------------------------
;      Calcula Dir. de memoria para una fila y cocumna
;      -----------------------------------------------
pomem   proc
        mov	ax,fil	; Nro.fila*(Ancho de fila)*2
        mov	bx,160
        mul	bx
        mov	bx,ax
        mov	di,col	; Nro.Columna*2
        shl	di,1
        add	di,CA	; Mas CA
        ret
pomem   endp
;----------------------------------------------------------
;                    Borra la pantalla
;                    -----------------
bopan   proc
	mov		ah,atrib
	mov		al,20h
        mov		cx,80*25
        mov		di,0
        rep		stosw
        ret
bopan   endp
;----------------------------------------------------------
;                     Genera un retardo
;                     -----------------
retardo	proc
	push	cx
	mov	ah,0	; Lee reloj del sistema en CX:DX
	int     1ah
	mov	Tick,dx	; Modificar el Tick
	add	Tick,K
r1:
	mov     ah,0
	int     1ah
	cmp     dx,Tick
	jbe     r1
	pop	cx
	ret
retardo	endp
;----------------------------------------------------------
codigo  ends
        end  program
