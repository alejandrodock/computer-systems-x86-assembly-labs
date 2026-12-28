        page     60,132
title   GRAPH    Modos graficos
;-----------------------------------------------------
pila    segment para stack 'stack'
        dw      32 dup(?)
pila    ends
;-----------------------------------------------------
datos   segment para 'data'
XMAX    equ     640
YMAX    equ     480
x1      dw      0
y1      dw      0
x2      dw      200
y2      dw      30
x       dw      0
y       dw      0
DeltaX  dw      0
DeltaY  dw      0
dnT     dw      0
dnS     dw      0
dni     dw      0

vian    dw      00 ;video antiguo
color   db      10
datos   ends
;-----------------------------------------------------
codigo  segment para 'code'
begin   proc    far
        assume  ss:pila,ds:datos,cs:codigo
        push    ds
        sub     ax,ax
        push    ax
        mov     ax,datos
        mov     ds,ax

        mov     ah,0fh	; Obtiene modo de video
        int     10h
        mov     vian,ax	; y guarda en VIAN
        mov     al,12h	; Modo 12h 640x480x16
        mov     ah,00
        int     10h
        call    liBres
        mov     ah,7
        int     21h
        mov     ax,vian	; Modo texto 80x25	
        mov     ah,00
        int     10h
        ret
begin   endp
;---------------------Linea Bresenham-----------------
;                     ---------------
liBres  proc
        mov     ax,x1    ; x = x1
        mov     x,ax
        mov     ax,y1    ; y = y1
        mov     y,ax
        mov     ax,x2    ; -+
        sub     ax,x1	 ;  |> DeltaX = x2 - x1
        mov     DeltaX,ax; -+
        mov     ax,y2    ; -+
        sub     ax,y1	 ;  |> DeltaY = y2 - y1
        mov     DeltaY,ax; -+
        shl     ax,1	 ; 2DeltaY
        mov     dnS,ax	 ; dnS = 2DeltaY
        sub     ax,DeltaX; 2DeltaY - DeltaX
        mov     dni,ax	 ; dni = 2DeltaY - DeltaX
        mov     ax,DeltaY; -+
        sub     ax,DeltaX;  |> 2(DeltaY - DeltaX)
        shl     ax,1	 ; -+
        mov     dnT,ax 	 ; dnT
libre2: call    putPix
        inc     x        ; x = x +1
        mov     ax,x
        cmp     ax,x2    ; x < x2
        jnb     libre0
        cmp     dni,0    ; dni >= 0
        jnge    libre1
        inc     y        ; y = y + 1
        mov     ax,dnT   ;
        add     dni,ax   ; dn(i+1) = dni + dnT
        jmp     libre2
libre1: mov     ax,dnS   ; 
        add     dni,ax   ; dn(i+1) = dni + dnS
        jmp     libre2
libre0: ret
liBres  endp
;-------------------pone un pixel---------------------
;                   -------------
putPix  proc
        mov     cx,x
        mov     dx,y
        add     cx,XMAX/2; xt = x + XMAX (trasladado)
        mov     ax,YMAX/2; -+
        sub     ax,dx	 ;  |> yt = YMAX - y (trasladado)
        mov     dx,ax	 ; -+
        mov     ah,0ch
        mov     al,color
        mov     bh,00
        int     10h
        ret
putPix  endp
;-----------------------------------------------------
codigo  ends
        end     begin