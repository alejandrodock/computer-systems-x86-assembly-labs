.386
.387
;Grafica la funcion y = sen(x)
;-----------------------------------------------------
pila    segment para stack 'stack'
        dw      30 dup(0)
pila    ends
;-----------------------------------------------------
datos   segment para 'data'
maxX    equ     360
minX    equ     0
maxY    equ     2
minY    equ     -2
ancho   equ     320
alto    equ     200 
N       equ     5     ;Cada N pixels un punto
DESX    equ     ancho ;desplazamiento absisa
DESY    equ     alto  ;desplazamiento ordenada
GREEN   =       10
WHITE   =       07
YELLOW  =       14
seriex  dw      maxX/N dup(0) ;angulos en el eje x
seriey  dw      maxX/N dup(0) ;sen(angulo)
temI    dw      0
temR    dd      0.0
vian    dw      0
ajusX   dd      0.0   ;ancho/(Xmax-Xmin)
ajusY   dd      0.0   ;alto/(Ymax-Ymin)
datos   ends
;-----------------------------------------------------
codigo	segment use16 para 'code'
program	proc    far
	assume  ss:pila,ds:datos,cs:codigo,es:datos
	push    ds
	sub     ax,ax
	push    ax
	mov     ax,datos
	mov     ds,ax

	call    ajusXY  ;ancho/(Xmax-Xmin) y alto/(Ymax-Ymin)
	call    vectors
	call    omovi
	mov     al,13h  ; 320x200x256
	call    pmovi
	call    ejes
	call    graf
	mov     ah,08h  ;lee de teclado
	int     21h
	mov     ax,vian ;repone video original
	call    pmovi
	ret
program	endp
;-----Ajusta x y sin(x) para dibujar en pantalla------
;     ------------------------------------------
ajusXY  proc
        mov     temI,maxX
        fild    temI       ;--+
        mov     temI,minX  ;  |
        fild    temI       ;  |
        fsubp   st(1),st   ;  |> Calcula
        mov     temI,ancho ;  |
        fild    temI       ;  |> ancho/(Xmax-Xmin)
        fxch    st(1)      ;  |
        fdivp   st(1),st   ;  |
        fstp    ajusX      ;--+ se guarda en ajusX
        mov     temI,maxY
        fild    temI       ;--+
        mov     temI,minY  ;  |
        fild    temI       ;  |
        fsubp   st(1),st   ;  |> Calcula
        mov     temI,alto  ;  |
        fild    temI       ;  |> alto/(Ymax-Ymin)
        fxch    st(1)      ;  |
        fdivp   st(1),st   ;  |
        fstp    ajusY      ;--+ se guarda en ajusY
        ret
ajusXY  endp
;------------Calcula los vectores x y sin(x)----------
;            -------------------------------
vectors proc
        mov     cx,maxX/N	;numero de puntos a generar
        mov     si,0
        mov     di,0
        mov     ax,0
SEXY1:
        mov     seriex[si],ax	;crea los vectores
        call    senox		;x y sen(x)
        add     ax,N
        inc     si
        inc     si
        loop    SEXY1
        ret
vectors endp
;------------Calcula el seno de un angulo-------------
;            ----------------------------
senox   proc
        finit
        fild    seriex[si] ;calcula (angulo-90)
        mov     temI,90
        fild    temI
        fsubp   st(1),st
        fldpi              ;convierte angulo a radianes
        fmulp   st(1),st
        mov     temI,180
        fild    temI
        fdiv
        fsin               ;calcula sen(x) = cos(x-90)
        fstp    temR
        mov     temI,minY  ; --+
        fild    temI       ;   |
        fld     temR       ;   |
        fxch    st(1)      ;   |> Calcula
        fsubp   st(1),st   ;   |
        fld     ajusY      ;   |> [(Y-Ymin)/(Ymax-Ymin)]*alto
        fmulp   st(1),st   ;   |
        frndint            ;   |
        fistp   seriey[si] ;---+ guarda el valor de sen(x)
        ret
senox   endp
;----------------Dibuja la senal sin(x)---------------
;                ----------------------
graf    proc
        mov     cx,maxX/N     ;numero de puntos a graficar
        mov     si,0
G01:    push    cx
        mov     temI,minX     ;--+ 
        fild    temI          ;  | 
        fild    seriex[si]    ;  |
        fxch    st(1)         ;  |>Calcula
        fsubp   st(1),st      ;  | 
        fld     ajusX         ;  |>[(x-xmin)/(Xmax-Xmin)]*ancho
        fmulp   st(1),st      ;  |
        frndint               ;  |
        fistp   temI          ;--+ guarda el valor de x
        mov     cx,temI
        add     cx,ancho      ; Desplazamiento en x
        mov     dx,seriey[si] ; columnas
        neg     dx
        add     dx,alto       ; Origen coordenada y
        mov     al,YELLOW
        call    punto
        inc     si
        inc     si
        pop     cx
        loop    G01
        ret
graf    endp
;-----------------Obtiene modo de video---------------
;                 ---------------------
omovi   proc
        mov     ah,0fh
        int     10h
        mov     vian,ax
        ret
omovi   endp
;------------------Pone modo de video-----------------
;                  ------------------
pmovi   proc
        mov     ah,00
        int     10h
        ret
pmovi  	endp
;---------------------pone un pixel-------------------
;                     -------------
punto   proc
        mov     ah,0ch
       	mov     bh,00     ;pagina 0
       	int     10h
       	ret
punto  	endp
;-----------------Dibuja las coordenadas--------------
;                 ----------------------
ejes    proc
        mov     cx,0      ; Absisa
        mov     dx,alto/2
        mov     al,WHITE
EJE1:   call    punto
        inc     cx
        cmp     cx,ancho
        jne     EJE1
        mov     dx,0      ; Ordenada
        mov     cx,ancho/2
        mov     al,WHITE
EJE2:   call    punto
        inc     dx
        cmp     dx,alto
        jne     EJE2
        ret
ejes    endp
;-----------------------------------------------------
codigo  ends
        end     program

