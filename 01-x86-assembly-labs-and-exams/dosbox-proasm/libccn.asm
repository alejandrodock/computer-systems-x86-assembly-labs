;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN-903
; LABORATORIO N.º 4
; GRUPO G01
;------------------------------------------------------------------
; Librerias para el programa Lab4.asm de Programacion Estructurada
;------------------------------------------------------------------
codigo	segment para 'code'
	assume  cs:codigo

	public	sumar, restar, multip, vdesb, divid, binasc, ascbin

;---------------Rutina de Suma de 3 words-------------
sumar   proc	far
    	; SI: puntero a num1, DI: puntero a resul
	clc
	mov 	cx,3
sum1:	lodsw
	adc 	ax,[si+4]
	stosw   
	loop 	sum1
	ret
sumar   endp
;---------------Rutina de Resta de 3 words------------
restar  proc	far
    	; SI: puntero a num1, DI: puntero a resul, BX: puntero a oper
	clc
	mov 	cx,3
res1:	lodsw
	sbb 	ax,[si+4]
	stosw   
	loop 	res1

	test 	ax,8000h	; Si el resultado es positivo	
	jz  	fres		; finaliza el programa

	mov byte ptr [bx+1],'-' ; Signo negativo
	mov 	cx,3         
	sub 	di,6
	
res2:	not 	word ptr [di]	; Negar todos los bits
	add 	di,2		; Avanzar al siguiente word
	loop 	res2

; Sumar 1 para completar el complemento a 2
	sub 	di,6
	add word ptr [di],1	; Sumar 1 para completar el complemento a 2
	adc word ptr [di+2],0
	adc word ptr [di+4],0   
fres:	ret
restar  endp
;---------------Rutina de multiplicación de 3words------------
multip  proc	far
    	; SI: puntero a num1, DI: puntero a resul, BX: puntero a num2
	mov	cx,6
	mov	ax,0
	rep 	stosw		; Inicializar el resultado a 0
	sub	di,12

    	mov 	ax,[si]
    	mul word ptr [bx]	; Multiplicar los words menos significativos
    	mov 	[di],ax
    	mov 	[di+2],dx

    ; Multiplicar word menos significativo de num1 por segundo word de num2
	mov 	ax,[si]
	mul word ptr [bx+2]
	add 	[di+2],ax
	adc 	[di+4],dx

    ; Multiplicar word menos significativo de num1 por word más significativo de num2
	mov 	ax,[si]
	mul word ptr [bx+4]
	add 	[di+4],ax
	adc 	[di+6],dx

    ; Multiplicar segundo word de num1 por word menos significativo de num2
	mov 	ax,[si+2]
	mul word ptr [bx]
	add 	[di+2],ax
	adc 	[di+4],dx
	adc word ptr [di+6],0

    ; Multiplicar segundo word de num1 por segundo word de num2
	mov 	ax,[si+2]
	mul word ptr [bx+2]
	add 	[di+4],ax
	adc 	[di+6],dx
	adc word ptr [di+8],0

    ; Multiplicar segundo word de num1 por word más significativo de num2
	mov 	ax,[si+2]
	mul word ptr [bx+4]
	add 	[di+6],ax
	adc 	[di+8],dx
	adc word ptr [di+10],0

    ; Multiplicar word más significativo de num1 por word menos significativo de num2
	mov	ax,[si+4]
	mul word ptr [bx]
	add 	[di+4],ax
	adc 	[di+6],dx
	adc word ptr [di+8],0
	adc word ptr [di+10],0

    ; Multiplicar word más significativo de num1 por segundo word de num2
	mov 	ax,[si+4]
	mul word ptr [bx+2]
	add 	[di+6],ax
	adc 	[di+8],dx
	adc word ptr [di+10],0

    ; Multiplicar los words más significativos
	mov 	ax,[si+4]
	mul word ptr [bx+4]
	add 	[di+8],ax
	adc 	[di+10],dx
	ret
multip  endp
;---------------Rutina de División------------
divid   proc	far
    ; SI: puntero a num1, DI: puntero a resul, BX: puntero a num2
	mov 	cx, 3
    	xor 	ax, ax
	rep 	stosw	; Inicializar el resultado a 0
	sub 	di, 6  	; Volver al inicio de resul

	mov 	bx,[bx]	; Cargar el divisor

	mov 	dx,0
	mov 	ax,[si+4]
	div 	bx		; Dividir el word más significativo
	mov 	[di+4],ax

	mov 	ax,[si+2]
	div 	bx		; Dividir el word del medio
	mov 	[di+2],ax

	mov 	ax,[si]
	div 	bx		; Dividir el word menos significativo
	mov 	[di],ax
	ret
divid	endp
;---------------Rutina de conversion BinAsc-------------
binasc  proc	far
    	; SI: puntero a resul, DI: puntero a Astring, BX: puntero a oper
	push	di
	add 	si,4
	mov 	cx,10
	mov 	al,20h
	rep 	stosb
	dec 	di
	mov 	cx,10
	push 	bx  	; Guardar puntero a oper
	mov 	bx,10
divi:	xor 	dx,dx
	push 	cx
	mov 	cx,3
divi1:	mov 	ax,[si]
	div 	bx
	mov 	[si],ax
	sub 	si,2
	loop 	divi1
	pop 	cx
	add 	si,6
	or  	dl,30h
	mov 	[di],dl
	dec 	di
	loop 	divi

	pop 	bx  	; Recuperar puntero a oper
	pop	di
	mov	si,di
	mov 	cx,9
borz:	lodsb   
	cmp 	al,30h
	jne 	fba
	mov 	al,20h
	stosb
	loop 	borz
fba:	dec 	di
	mov 	al,[bx+1]
	mov byte ptr [bx+1],20h
	stosb
	ret
binasc  endp
;--------------------Ascii de 10 dig a Bin de 3w-----------------------
ascbin  proc	far
    	; SI: puntero a Astring, DI: puntero a num, CX: cnt, BX: puntero a aux
	xor 	ax,ax
	mov 	[di+4],ax
	mov 	[di+2],ax
	mov 	[di],ax
	mov 	bp, 10  	; Usar BP para multiplicar
w1:	mov 	ax, [di]
	mul 	bp
	mov 	[di], ax
	mov 	[bx], dx  	; Guardar desbordamiento en aux

	mov 	ax,[di+2]
	mul 	bp
	add 	ax,[bx]  	; Sumar desbordamiento anterior
	mov 	[di+2],ax
	mov 	[bx],dx  	; Guardar nuevo desbordamiento

	mov 	ax,[di+4]
	mul 	bp
	add 	ax,[bx]
	mov 	[di+4],ax

	lodsb
	and 	al,0Fh
	add 	[di],ax
	adc word ptr [di+2],0
	adc 	word ptr [di+4],0
	loop 	w1
	
	ret
ascbin  endp
;---------------Rutina Verificar desborde------------
vdesb   proc	far
	; DI: puntero a resul
	mov 	ax,[di+4]
	cmp 	ax,2h
	ja  	desv
	jb  	ndesv
	mov 	ax,[di+2]
	cmp 	ax,540bh
	ja  	desv
	jb  	ndesv
	mov 	ax,[di]
	cmp 	ax,0e3ffh
	ja  	desv
ndesv:	mov 	ax,0		; Si no hay desborde ax=0
desv:	ret
vdesb   endp
;--------------------------------------------------
codigo     ends
           end
