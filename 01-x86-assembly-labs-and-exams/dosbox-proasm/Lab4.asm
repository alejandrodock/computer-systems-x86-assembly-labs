;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN-903
; LABORATORIO N.º 4
; GRUPO G01
;------------------------------------------------------------------
page    65,132
title   PROGRAMACION ESTRUCTURADA
;----------------------------------------------------------
if1
           include    c:macro.ccn
endif
extrn	sumar:far 
extrn 	restar:far 
extrn 	multip:far 
extrn 	divid:far 
extrn 	binasc:far 
extrn 	ascbin:far 
extrn 	vdesb:far
;---------------------Segmento de pila----------------
;                     ----------------
pila    segment para stack 'stack'
        dw      32   dup(?)
pila    ends
;---------------------Segmento de datos---------------
;                     -----------------
datos   segment para 'data'
count   dw      0                       ; Cualquier conteo, cualquier puntero
cuaDat  db      01,218,00,196,01,191    ; Datos del cuadro
        db      01,179,00,032,01,179
        db      01,192,00,196,01,217
;---------
posCua  dw      030ah,070ch             ; Cuadro, pantalla
        dw      0a0ch,0a11h,0a16h,0a1bh ; teclas (fila, columna)
        dw      0d0ch,0d11h,0d16h,0d1bh
        dw      100ch,1011h,1016h,101bh
        dw      130ch,1311h,1316h,131bh
        dw      040Ch                   ; (Salir)
;---------
sizCua  dw      1612h,1201h             ; Cuadro, pantalla, teclas
        dw      17 dup(0301h)           ; Ancho y alto
;---------
Num     db      20h,20h,'789/456*123-0.=+X'
;---------
myName  db      'G01-Lab4',24h
oper    db      20h,20h
aString db      10 dup(20h),24h           ; Cualquier cadena para imprimir
cnt     dw      0
num1    dw      0,0,0
num2    dw      0,0,0
resul   dw      0,0,0,0,0,0
aux     dw      0
msje    db      ' Error      ',24h
decim   db      '.00000$'
datos   ends
;---------------------Segmento de código--------------
;                     ------------------
codigo  segment para 'code'
program proc    far
        inicie  codigo,datos,pila,datos

        call    inFace    ; Dibuja la interfaz
       	iMouse		  ; Inicializa el ratón
        
	lea     di,aString
otro:   mov     ah,01h      
        int     16h       ; Verificar estado del teclado
        jz      lmou
        letec		  ; Leer tecla presionada
        jmp     verif
lmou:   mov     ax,3      ; Estado del ratón, CX=Col, DX=fila
        int     33h       ; B2=Centro, B1=Derecho, B0=Izquierdo
        cmp     bx,1      ; Si clic izquierdo
        jne     otro
        call    moKey     ; Obtener un número de una tecla
verif:  call    kBoard    ; Verificar los valores del teclado
        cmp     al,'X'    ; Si clic en 'X'
        jne     otro

salir:  mov     ax,2      ; Ocultar el cursor del ratón
        int     33h
        ret
program endp
;-----------------------Verificar los valores del teclado------------------
;                       -------------------------
kBoard  proc
        cmp     al,'X'
        je      kb7
        cmp     al,'+'
        je      kb2
        cmp     al,'-'
        je      kb2
        cmp     al,'*'
        je      kb2
        cmp     al,'/'
        je      kb2
        cmp     al,'='
        je      kb5
        cmp     al,'0'       ; Si 0 <= AL <= 9
        jb      kb7          ; entonces
        cmp     al,'9'       ; concatenar AL a aString
        ja      kb7          ; para escribir
kb0:    cmp     oper,'='
        jne     kb1
        call    boastr
kb1:    mov     dx,080fh     ; Si es un numero
        lea     si,aString
        cmp     cnt,10	     ; se verifica que se introdujeron menos de 10 digitos
        je      kb7
        mov     bx,cnt
        mov     [si+bx],al   ; y se concatena el numero introducido
        inc     cnt
        wrStri
	jmp     kb7
kb2:    call    myOper	; Guarda el primer numero y el tipo de operacion
        jmp     kb7
kb5:    call    myResul	; Guarda el segundo numero y realiza la operacion
        jmp     kb7
kb7:    push    ax
        mov     ax,3	; Antes de volver
clkp:   int     33h 	; Se verifica que se dejo de pulsar
        cmp     bx,0    ; el boton izquierdo del raton
        jne     clkp	; Si sigue pulsado se vulve a verificar hasta dejar de pulsar
        pop     ax
        ret
kBoard  endp
;--------------------------Teclado con ratón---------------------
;                          -------------------
; desde la posición del ratón, devuelve el valor del teclado en AL
;
moKey   proc
        mov     count,36      ; Número de teclas en la calculadora
        mov     si,4          ; Apunta a la esquina superior izquierda
        mov     di,2          ; Apunta al número de la tecla
        mov     ax,cx
        mov     cx,3
        shr     ax,cl         ; Columna
        shr     dx,cl         ; Fila
        xchg    dh,dl
        or      ax,dx         ; AH = Fila, AL = Columna del ratón
Mo1:    mov     bx,posCua[si] ; Esquina superior izquierda
        mov     cx,bx
        add     cx,0204h      ; Esquina inferior derecha
        cmp     al,bl         ; BL <= AL <= CL
        jb      Mo2
        cmp     al,cl
        ja      Mo2
        cmp     ah,bh         ; BH <= AH <= CH
        jb      Mo2
        cmp     ah,ch
        ja      Mo2
        mov     al,Num[di]    ; Obtener el número de una tecla
        jmp     Mo3
Mo2:    inc     si
        inc     si
        inc     di
        cmp     si,count
        jbe     Mo1
Mo3:    ret
moKey   endp
;-----------------Borrar Pantalla de Calculadora------------------
boastr  proc
        push    ax
        lea     di,oper
        mov     cx,12
        mov     al,20h
        rep     stosb
        mov     cnt,0
        mov     dx,080dh
        lea     si,oper
        wrStri
        mov     dx,0813h
 	wrStri
        pop     ax
        ret
boastr  endp
;--------------------------Dibuja la interfaz----------------------
;                          ------------------
inFace  proc
        boPan         ; Limpia la pantalla
        mov     count,19      ; Número de elementos en la calculadora
        mov     si,0
        mov     di,0
inF1:   mov     dx,posCua[si] ; Posición de cada cuadro
        mov     cx,sizCua[si] ; Tamaño de cada cuadro
        call    cuadro
        mov     dx,posCua[si]
        add     dx,0102h      ; Posición de cada número
        pocur
        mov     al,Num[di]
        mov     cx,1
        puChar
        inc     si
        inc     si
        inc     di
        dec     count
        jnz     inF1
        mov     dx,0514h
        lea     si,myName
        wrStri
        ret
inFace  endp
;----------------------Dibuja elementos de la calculadora----------------
;                      ----------------------------
cuadro  proc
        pocur
        lea     bx,cuaDat
        mov     byte ptr [bx+02],ch ; Ancho
        mov     byte ptr [bx+08],ch
        mov     byte ptr [bx+14],ch
        xor     ch,ch               ; Alto
        linea
        add     bx,6                ; siguiente línea
cu01:   inc     dh
        pocur
        linea
        loop    cu01
        add     bx,6
        inc     dh
        pocur
        linea
        ret
cuadro  endp
;------------------------------------------------------------------
myOper  proc
        mov     oper,al
	lea 	si,aString
	lea	di,num1
	mov	cx,cnt
	lea	bx,aux
call	ascbin
	lea 	di,aString
	mov	cx,10
	mov	al,20h
	rep	stosb
	mov	cnt,0
        mov     dx,080dh
	lea 	si,oper
        wrStri
        ret
myOper  endp
;------------------------------------------------------------------
myResul proc
	lea 	si,aString
	lea	di,num2
	mov	cx,cnt
	lea	bx,aux
	call	ascbin
	lea si, num1
	lea di, resul
	lea bx, num2 
	mov	al,oper
	cmp	al,'+'
	je	sumr
	cmp	al,'-'
	je	resr
	cmp	al,'*'
	je	mulr
	cmp	al,'/'
	je	divr
	jmp	noOp

sumr:	call 	sumar
	lea	di,resul
	call 	vdesb
	cmp	ax,0
	je	finr
	jmp	msj0

resr:	lea	bx,oper
	call 	restar
	jmp 	finr

mulr:	call 	multip
	call 	vdesbm
	cmp	ax,0
	je	finr

msj0:	lea 	si,msje
	jmp	msj1
divr:	call 	divid
	call	despdec

finr:  	lea 	si,resul
	lea	di,Astring
	lea	bx,oper
	call	binasc
	lea     si,oper
msj1:	mov     dx,080dh
	mov     oper,'='
        wrStri
noOp:	ret
myResul endp
;-------Verificar desvorde en multiplicacion--------------------
vdesbm	proc
	mov	ax,resul[10]
	or	ax,resul[8]
	or	ax,resul[6]
	cmp	ax,0
	jne	salmul
	lea	di,resul
	call 	vdesb
salmul:	ret
vdesbm  endp
;------Calculary desplegar los decimales de la divicion-----------------
despdec proc
	mov     cx,5		; Queremos 5 decimales
	lea     di,decim	; Apuntar a donde guardaremos los decimales
	inc     di
calc_dec:
    	mov     ax, dx          ; Mover el remainder a AX
    	mov     dx, 0           ; Limpiar DX para la multiplicación
    	push    bx
    	mov     bx, 10          ; Multiplicar por 10
    	mul     bx              ; AX = AX * 10
    	pop     bx
    	div     bx              ; Dividir por el divisor original
    	or      al,30h          ; Convertir a ASCII
    	stosb                   ; Almacenar el dígito decimal
    	loop    calc_dec
	mov     dx,0819h
	lea     si,decim
	wrStri
	ret
despdec	endp
;------------------------------------------------------------------
codigo  ends
        end     program
