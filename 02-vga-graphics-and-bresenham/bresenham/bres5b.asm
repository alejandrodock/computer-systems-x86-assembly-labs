	page     60,132
title	Bresenham 
;-----------------------------------------------------
pila	segment para stack 'stack'
	dw      32 dup(?)
pila	ends
;-----------------------------------------------------
datos	segment para 'data'
;-------------------Variables Bresenham---------------
x1     dw      0    ; P1(x1,y1)
y1     dw      0
x2     dw      -100 ; P2(x2,y2)
y2     dw      0
x      dw      0    ; pixel a graficar
y      dw      0
inX    dw      0    ; Incrementos
inY    dw      0    ; inclinados
inXr   dw      0    ; Incrementos
inYr   dw      0    ; horizontal y vertical
DtaX   dw      0
DtaY   dw      0
dnS    dw      0
dnT    dw      0
dni    dw      0
;--------------------Variables adicionales------------
moVi   db      0
color  db      1
Xmax   equ     640
Ymax   equ     480
valP2  dw      200,0,183,81,134,149,62,190,-21,199
       dw      -100,173,-162,118,-196,42,-196,-42
       dw      -162,-118,-100,-173,-21,-199
       dw      62,-190,134,-149,183,-81
datos  ends
;-----------------------------------------------------
codigo segment para 'code'
begin  proc    far
       assume  ss:pila,ds:datos,cs:codigo
       push    ds
       sub     ax,ax
       push    ax
       mov     ax,datos
       mov     ds,ax
       mov     es,ax
        
       mov     ah,0fh  ; Obtiene modo de video
       int     10h
       mov     moVi,al
        
       mov     ah,0h   ; Pone modo de video
       mov     al,12h  ; 640x480*16
       int     10h
       mov     si,0
otro:
       mov     ax,valP2[si]
       mov     x2,ax
       mov     ax,valP2[si+2]
       mov     y2,ax
       call    liBres
       inc     color
       add     si,4
       mov     ah,07h  ; Estado de teclado
       int     21h
       cmp     al,'s'
       je      otro
       mov     ah,0    ; Pone video original
       mov     al,moVi ; y finaliza el programa
       int     10h
       ret
begin  endp
;--------------------Linea Bresenham------------------
;                    ---------------
liBres proc
       mov     ax,x2
       sub     ax,x1
       mov     DtaX,ax ;DtaX = x2-x1
       mov     ax,y2
       sub     ax,y1
       mov     DtaY,ax ;DtaY = y2-y1
       cmp     DtaY,0  ; DtaY >= 0 ?
       jnge    li04
       mov     inY,1
li01:
       cmp     DtaX,0  ; DtaX >= 0 ?
       jnge    li05
       mov     inX,1
li02:
       mov     ax,DtaX
       cmp     ax,DtaY
       jng     li06  ; DtaX >= DtaY?
       mov     inYr,0  ; InYr = 0
       mov     bx,inX
       mov     inXr,bx ; inXr = inX
li03:
       mov     ax,DtaY
       shl     ax,1    ; 2DtaY
       mov     dnS,ax  ; dnS = 2DtaY
       sub     ax,DtaX ; 2DtaY - DtaX
       mov     dni,ax  ; dni = 2DtaY - DtaX
       sub     ax,DtaX ; 2DtaY-2DtaX
       mov     dnT,ax  ; dnT = 2DtaY-2DtaX
       mov     ax,x1
       mov     x,ax    ; x = x1
       mov     ax,y1
       mov     y,ax    ; y = y1
       jmp     li07
li04:
       neg     DtaY    ; Dtay = -DtaY
       mov     inY,-1  ; inY = -1
       jmp     li01
li05:
       neg     DtaX    ; DtaX = -DtaX
       mov     inX,-1  ; inX -1
       jmp     li02
li06:
       mov     inXr,0  ; inXr = 0
       mov     bx,inY
       mov     inYr,bx ; inYr = inY
       mov     bx,DtaY
       mov     DtaX,bx ; DTaX = DtaY
       mov     DtaY,ax ; DtaY = DtaX
       jmp     li03
li07:
       call    putPix
       mov     ax,x
       cmp     ax,x2   ; x = x2 ?
       jne     li08
       mov     ax,y
       cmp     ax,y2   ; y = y2 ?
       jne     li08
       ret
li08:
       cmp     dni,0   ; dni >= 0 ?
       jnge    li09
       mov     ax,inX
       add     x,ax
       mov     ax,inY  ; x = x + inX
       add     y,ax    ; y = y + inY
       mov     ax,dnT
       add     dni,ax  ; dn(i+1) = dni+dnT
       jmp     li07
li09:
       mov     ax,inXr
       add     x,ax    ; x = x + inXr
       mov     ax,inYr
       add     y,ax    ; y = y + inYr
       mov     ax,dnS	
       add     dni,ax  ; dn(i+1) = dni + dnS
       jmp     li07
liBres endp
;---------------------Pone un pixel------------------
;                     -------------
; Trasladamos el origen de las coordenadas
;
putPix proc
       mov     cx,x
       mov     dx,y
       add     cx,XMAX/2 ;    x = x + XMAX
       mov     ax,YMAX/2 ;-+
       sub     ax,dx     ; |> y = YMAX - y
       mov     dx,ax     ;-+
       mov     ah,0ch
       mov     al,color
       mov     bh,00
       int     10h
       ret
putPix endp
;------------------------------------------------------
codigo ends
       end     begin
