title	Paleta
;-----------modo VBE (función VESA-BIOS 4F02h)--------
;           ----------------------------------
;RX   x RY  x colores	BX (resolucion)
;--------------------------------------
;640  x 480 x 256       0101h
;800  x 600 x 256       0103h
;1024 x 768 x 256       0105h
;640  x 480 x 64K       0111h
;320  x 200 x 16M       010Fh
;640  x 480 x 16M       0112h
;
; Memoria(X,Y) = 0xA0000 + ( RX * Y ) + X
;----------definicion de constantes y simbolos--------
;          -----------------------------------
amarillo  = 6
azul      = 9
verde     = 10
celeste   = 11
amarilloB = 14
blanco    = 15
NCX       equ 25 ; Maximo numero de cuadros en X
NCY       equ 11 ; Maximo numero de cuadros en Y
;-----------------------------------------------------
pila	segment	para stack 'stack'
		dw	64 dup(?)
pila	ends
;-----------------------------------------------------
datos	segment	para 'data'
longx	dw	20  ; Ancho y
longy	dw	20  ; largo de cada cuadro
posx	dw	10  ; esquina superior
posy	dw	10  ; izquierda de un cuadro
auxx	dw	0
auxy	dw	0
Ncuax	dw	0   ; Cantidad de cuadros en X
Ncuay	dw	0   ; Cantidad de cuadros en Y
vian	dw	?   ;video antiguo
color	db	?
texto	db	'Click izquierdo EXIT..!$'

menu1   db      "X$"
valasc  db      4 dup(0),"$"
valbin  dw      ?
datos	ends
;-----------------------------------------------------
codigo  segment para 'code'
program proc    far
        assume  ss:pila,ds:datos,cs:codigo,es:datos
        push    ds
        sub     ax,ax
        push    ax
        mov     ax,datos
        mov     ds,ax
        mov     es,ax
        mov     ah,0fh   ; Obtiene modo de video
        int     10h			; y
        mov     vian,ax  ; lo guarda
        mov     ax,4F02h ; modo 4F02h
        mov     bx,0105h ; 1024x768x256
        int     10h

        mov     ax,posx  ; Guarda valores
        mov     auxx,ax  ; iniciales 
        mov     ax,posy  ; de posx
        mov     auxy,ax  ; y posy
        mov     color,00
otro:
        mov     dx,posy
        mov     cx,posx
        call    cuadro
        inc     color
        mov     ax,longx  ; Actualiza posx
        add     posx,ax   ; para dibujar un nuevo cuadro
        inc     Ncuax     ; Nuevo cuadro de otro color
        cmp     Ncuax,NCX
        jne     otro
        mov     ax,auxx   ; recupera
        mov     posx,ax   ; posx
        mov     ax,auxy   ; y
        mov     posy,ax   ; posy
        mov     ax,longy  ; siguiente
        add     posy,ax   ; fila de cuadros
        mov     Ncuax,0   ; Nueva fila de cuadros
        inc     Ncuay
        cmp     Ncuay,NCY
        mov     ax,posx   ; Guarda valores
        mov     auxx,ax   ; actualizados
        mov     ax,posy   ; de posx
        mov     auxy,ax   ; y posy
        jne     otro

        mov     dx,1835h
        call    pocur
        lea     dx,texto
        call    mensaje

        call    IniRat
        call    ZoRat
        call    CurRat
otro1:
        call    PyEsRat   ;Posicion y estado del raton
        push    bx        ;se guardan en la pila
        push    dx                
        mov     valbin,cx
        call    BinAsc
        mov     dx,1935h
        call    PoCur
        lea     dx,valasc
        call    Mensaje
        pop     dx
        mov     valbin,dx
        call    BinAsc
        mov     dx,1940h
        call    PoCur
        lea     dx,valasc
        call    Mensaje

        pop     bx
        cmp     bx,1
        jne     otro1
        call    nCurRat
		
        mov     ax,vian   ; retorna a video antiguo
        mov     ah,00
        int     10h
        ret
program endp
;--------------------Dibuja un cuadro-----------------
;                    ----------------
cuadro  proc
cua01:  call    linea
        mov     cx,posx
        mov     ax,posy
        add     ax,longy
        inc     dx
        cmp     dx,ax     ; Control cantidad de lineas
        jne     cua01
        ret
cuadro  endp
;--------------------Dibuja una linea-----------------
;                    ----------------
linea   proc
li01:   call     pixel
        mov      ax,longx
        add      ax,posx
        inc      cx
        cmp      cx,ax    ; Control ancho de linea
        jne      li01
        ret
linea   endp
;---------------------pone un pixel-------------------
;                     -------------
pixel   proc
        push     ax
        mov      ah,0ch   ; Pone un pixel
        mov      bh,00    ; de color
        mov      al,color ; en la posición
        int      10h      ; CX, DX
        pop      ax
        ret
pixel   endp
;---------------------Poner cursor--------------------
;                     ------------
PoCur   proc
        mov      ah,2
        mov      bh,0
        int      10h
        ret
PoCur   endp
;-------------------Escribe un texto------------------
;                   ----------------
Mensaje proc
        mov      ah,9
        int      21h
        ret
Mensaje endp
;----------------Inicializa driver del raton----------
;                ---------------------------
IniRat  proc
        mov     ax,0
        int     33h
        ret
IniRat  endp
;--------------Despliega el cursor del raton----------
;              -----------------------------
CurRat  proc
        mov     ax,1
        int     33h
        ret
CurRat  endp
;---------------Oculta el cursor del raton------------
;               --------------------------
nCurRat proc
        mov     ax,2
        int     33h
        ret
nCurRat endp
;---------Lee la posicion y el estado del raton-------
;         -------------------------------------
;BX = 0000 0000 0000 0000
;                     |||
;                     ||+--> Boton Iz
;                     |+---> Boton Der
;                     +----> Boton Cen
PyEsRat	proc
        mov     ax,3 ; CX = posx, DX = posy
        int     33h  ; BX = Estado
        ret
PyEsRat endp
;------Define la Zona de desplazamiento del raton-----
;      ------------------------------------------
ZoRat   proc
        mov     ax,7    ;horizontal
        mov     cx,0
        mov     dx,1024
        int     33h
        mov     ax,8    ;vertical
        mov     cx,0
        mov     dx,768
        int     33h
        ret
ZoRat   endp
;--------------Convierte de Binario a ASCII-----------
;              ----------------------------
BinAsc  proc
        cld
        lea     di,valasc   ; Limpia valasc
        mov     cx,4
        mov     al,20h
        rep stosb
        mov     cx,0ah      ;factor de division
        lea     si,valasc+3
        mov     ax,valbin
BiAsc1: cmp     ax,0ah      ;si Nro. binario < 10
        jb      BiAsc2      ;terminar
        xor     dx,dx       ;divide dx:ax
        div     cx          ;entre cx
        or      dl,30h      ;guarda resto
        mov     [si],dl     ;como ascii
        dec     si
        jmp     BiAsc1
BiAsc2: or      al,30h      ;guarda ultimo cociente
        mov     [si],al     ;como ascii
        ret
BinAsc  endp
;-----------------------------------------------------
codigo  ends
        end     program