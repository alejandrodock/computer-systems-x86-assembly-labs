.386
.387
pila    segment stack
        dw 100 dup(0)
pila    ends
;-----------------------------------------------------
datos	segment para 'data'
;-----------------Variables Bresenham-----------------
x1      dw      0       ; P1(x1,y1)
y1      dw      0
x2      dw      0       ; P2(x2,y2)
y2      dw      0
x       dw      0       ; pixel a graficar
y       dw      0
inX     dw      0       ; Inclined
inY     dw      0       ; increments
inXr    dw      0       ; horizontal y vertical
inYr    dw      0       ; increments
DtaX    dw      0
DtaY    dw      0
dnS     dw      0
dnT     dw      0
dni     dw      0
;--------Variables para desplegar manecillas----------
theta   dw      0
sinx    dw      0       ; y = sin(theta)
cosx    dw      0       ; x = cos(theta)
tem     dw      0
radius  dw      0       ; Scaling
fitX    dq      0.85    ; ymax/xmax ajustar eje X
szCLK   equ     200
maSec   equ     szCLK-(szCLK*16)/100; size second hand
maMin   equ     szCLK-(szCLK*30)/100; size hour hand
maHr    equ     szCLK-(szCLK*50)/100; size hour hand
HOUR    equ     szCLK-(szCLK*10)/100; position numbers
;---------------Variables for the clock---------------
;               -----------------------
num     db      060h,090h,090h,090h,090h,090h,060h ; 0
        db      020h,060h,0A0h,020h,020h,020h,0F0h ; 1
        db      060h,090h,010h,060h,080h,080h,0F0h ; 2
        db      0E0h,010h,010h,0E0h,010h,010h,0E0h ; 3
        db      010h,090h,090h,0F0h,010h,010h,010h ; 4
        db      0F0h,080h,080h,0E0h,010h,010h,0E0h ; 5
        db      070h,080h,080h,0E0h,090h,090h,060h ; 6
        db      0F0h,010h,020h,040h,040h,040h,040h ; 7
        db      060h,090h,090h,060h,090h,090h,060h ; 8
        db      060h,090h,090h,070h,010h,010h,0E0h ; 9
        db      000h,060h,0F0h,0F0h,060h,000h,000h ; .
        db      000h,060h,0F0h,0F0h,0F0h,060h,000h ; . big
        db      000h,000h,0C0h,0C0h,000h,000h,000h ; . small
xpix    dw      0
ypix    dw      0
xNum    dw      15 dup(0)
yNum    dw      15 dup(0)
nuRos   db      1,2,3,4,5,6,7,8,9,1,1,1,0,1,2
;---------------Variables reloj digital---------------
valbin  db      4 dup(0)
valasc  db      00,00,58,00,00,58,00,00,24h
;       db      58,00,00,24h ; para centesimas
;------------------Variables adicionales--------------
moVi    db      0
color   db      0
Xmax    equ     640
Ymax    equ     480
RED     equ     0Ch
YELOW   equ     0Eh
GREEN   equ     0Ah
BLACK   equ     00h
WHITE   equ     0Fh
datos   ends
;-----------------------------------------------------
codigo  segment use16 para 'code'
program proc    far
        assume  ss:pila,ds:datos,cs:codigo
        push    ds
        sub     ax,ax
        push    ax
        mov     ax,datos
        mov     ds,ax
        mov     ah,0fh  ; Obtiene modo de video
        int     10h
        mov     moVi,al
        mov     ah,0h   ; Pone modo de video
        mov     al,12h  ; 340x480*16
        int     10h

        mov     radius,HOUR
        call    xyHrs
        mov     color,YELOW
        call    nuHrs
        mov     radius,szCLK
        call    drawPe
        mov     radius,szCLK
        call    mkSec
        mov     radius,szCLK
        call    mkHrs
otro:
        call    reloj
        call    hands
        mov     ah,0bh
        int     21h
        cmp     al,0ffh
        jne     otro
        mov     ah,0	; Pone video original
        mov     al,moVi	; y finaliza el programa
        int     10h
        ret
program endp
;------------Put the numbers of the hours-------------
;            ----------------------------
nuHrs   proc
        mov     si,0
        mov     di,0
        mov     cx,12
nu01:
        push    cx
        mov     ax,xNum[si]  ;-+
        mov     x,ax         ; |
        mov     ax,yNum[si]  ; |> Position
        add     ax,3         ; | 
        mov     y,ax         ;-+
        mov     al,nuRos[di] ; '1',...,'9','1','1','1'
        call    fonts
        inc     si
        inc     si
        inc     di
        pop     cx
        loop    nu01

        mov     si,24
        mov     di,12
        mov     cx,3
nu02:
        push    cx
        mov     ax,xNum[si]
        add     ax,6         ; Position '0' to '10'
        mov     x,ax         ;-+
        mov     ax,yNum[si]  ; |
        add     ax,3         ; |
        mov     y,ax         ;-+
        mov     al,nuRos[di] ; '0','1','2'
        call    fonts
        inc     si
        inc     si
        inc     di
        pop     cx
        loop    nu02
        ret
nuHrs	endp
;-----------------Position Hour numbers---------------
;                 ---------------------
xyHrs   proc
        mov     cx,12
        mov     si,0
        mov     theta,60       ; position '1'
xy01:
        call    sicoX
        mov     ax,sinx
        mov     xNum[si],ax
        mov     ax,cosx
        mov     ynum[si],ax
        inc     si
        inc     si
        sub     theta,30        ; position '2',...,'9'
        loop    xy01            ; and '1,'1','1'

        mov     cx,3
        mov     si,18           ; position '0' to '10'
xy02:
        mov     ax,xNum[si]
        mov     xNum[si+6],ax
        mov     ax,yNum[si]
        mov     yNum[si+6],ax
        inc     si
        inc     si
        loop    xy02
        ret
xyHrs   endp
;-----------------------Hour marks--------------------
;                       ----------
mkHrs   proc
        mov     theta,0
        mov     cx,12
        mov     color,RED
mkh01:
        push    cx
        call    sicoX
        mov     ax,sinx
        mov     x2,ax
        mov     ax,cosx
        mov     y2,ax
        sub     radius,15
        call    sicoX
        mov     ax,sinx
        mov     x1,ax
        mov     ax,cosx
        mov     y1,ax
        call    libres
        pop     cx
        add     theta,30
        add     radius,15
        loop    mkh01
        ret
mkHrs   endp
;---------------------Seconds Marks-------------------
;                     -------------
mkSec   proc
        mov     theta,0
        mov     cx,60
        mov     color,WHITE
mk01:
        push    cx
        call    sicoX
        mov     ax,sinx
        mov     x2,ax
        mov     ax,cosx
        mov     y2,ax
        sub     radius,10
        call    sicoX
        mov     ax,sinx
        mov     x1,ax
        mov     ax,cosx
        mov     y1,ax
        call    libres
        pop     cx
        add     theta,6
        add     radius,10
        loop    mk01
        ret
mkSec   endp
;------------------Draws the perimeter----------------
;                  -------------------
drawPe  proc
        mov     cx,2
        mov     theta,0
        mov     color,WHITE
pe01:
        push    cx
        call    drawCir
        dec     radius
        pop     cx
        loop    pe01
        ret
drawPe  endp
;---------------------Draws a circle------------------
;                     --------------
drawCir proc
        mov     theta,0
        mov     cx,36
        mov     color,WHITE
cir01:
        push    cx
        call    sicoX
        mov     ax,sinx
        mov     x1,ax
        mov     ax,cosx
        mov     y1,ax

        add     theta,10
        call    sicoX
        mov     ax,sinx
        mov     x2,ax
        mov     ax,cosx
        mov     y2,ax
        call    libres
        pop     cx
        loop    cir01
        ret
drawCir endp
;------------------clock hands control----------------
;                  -------------------
hands   proc
        mov     color,RED
        call    drawSe
        mov     color,YELOW
        call    drawMi
        mov     color,GREEN
        call    drawHr
        call    Delay
        mov     color,BLACK
        call    drawSe
        call    drawMi
        call    drawHr
        ret
hands   endp
;----------------Draws the second hand----------------
;                --------------------
drawSe  proc
        mov     al,valbin[2]    ; segundos
        call    ms2man          ; a manecillas
        mov     theta,ax
        mov     radius,maSec    ; Tamaño segundero
        call    linC2R
        ret
drawSe  endp
;----------------Draws the minute hand----------------
;                --------------------
drawMi  proc
        mov     al,valbin[1]    ; Minutos
        call    ms2man          ; a manecillas
        mov     theta,ax
        mov     radius,maMin    ; Tamaño minutero
        call    linC2R
        ret
drawMi  endp
;-----------------Draws the hour hand-----------------
;                 ------------------
drawHr  proc
        mov     al,valbin[0]    ; Horas
        call    hr2man          ; a manecillas
        mov     theta,ax
        mov     radius,maHr     ; Tamaño horero
        call    linC2R
        ret
drawHr  endp
;-----------Draws line from center to radius----------
;           --------------------------------
linC2R  proc
        mov     x1,0
        mov     y1,0
        call    sicoX
        mov     ax,sinx
        mov     x2,ax
        mov     ax,cosx
        mov     y2,ax
        call    liBres
        ret
linC2R  endp
;---------------------Displays time-------------------
;                     -------------
reloj   proc
        call    leTime
        lea     di,valbin[0]    ; Horas
        lea     si,valasc[0]
        mov     cx,3            ; 4 para centesimas
re1:
        mov     al,[di]	        ; Min, Seg, Cen
        call    binasc
        inc     di
        add     si,3
        loop    re1
        call    pocur
        lea     dx,valasc
        call    esCad
        ret
reloj   endp
;-------------------Reads system time-----------------
;                   -----------------
leTime  proc
        mov     ah,2ch
        int     21h
        mov     valbin[0],ch    ;Hora
        mov     valbin[1],cl    ;Minutos
        mov     valbin[2],dh    ;Segundos
        mov     valbin[3],dl    ;Centesimas
        ret
leTime	endp
;------------Converts from binario to ASCII-----------
;            ------------------------------
binasc  proc
        push    cx
        cbw                     ;Dividendo en AX
        mov     cl,10           ;factor de division
        div     cl              ;entre cl
        or      ax,3030h
        mov     [si+1],ah       ;guarda resto
        mov     [si],al	        ;guarda cociente
        pop     cx
        ret
binasc	endp
;-----------------------Draws fonts-------------------
;                       -----------
fonts   proc
        push    si
        mov     bl,7            ; AL number to draw
        mul     bl              ; BL character height
        mov     bx,ax
        lea     si,num
        mov     ypix,7
fo1:    mov     xpix,4
        push    x
        mov     al,[si+bx]
fo2:    shl     al,1
        jnc     fo3
        call    putPix
fo3:    inc     x
        dec     xpix
        cmp     xpix,0
        jne     fo2
        pop     x
        inc     si
        dec     y
        dec     ypix
        cmp     ypix,0
        jne     fo1
        pop     si
        ret
fonts   endp
;----------------------Puts a pixel-------------------
;                      ------------
; Trasladamos el origen de las coordenadas
;
putPix  proc
        push    ax
        mov     cx,x
        mov     dx,y
        add     cx,XMAX/2;    x = x + XMAX
        mov     ax,YMAX/2;-+
        sub     ax,dx	 ; |> y = YMAX - y
        mov     dx,ax	 ;-+
        mov     ah,0ch
        mov     al,color
        mov     bh,00
        int     10h
        pop     ax
        ret
putPix  endp
;--------------------Bresenham's line-----------------
;                    ----------------
liBres  proc
        mov     ax,x2
        sub     ax,x1
        mov     DtaX,ax ; DtaX = x2-x1
        mov     ax,y2
        sub     ax,y1
        mov     DtaY,ax ; DtaY = y2-y1
        cmp     DtaY,0  ; DtaY >= 0 ?
        jnge    libre4
        mov     inY,1
libre1: cmp     DtaX,0  ; DtaX >= 0 ?
        jnge    libre5
        mov     inX,1
libre2: mov     ax,DtaX
        cmp     ax,DtaY
        jnge    libre6  ; DtaX >= DtaY?
        mov     inYr,0  ; InYr = 0
        mov     bx,inX
        mov     inXr,bx ; inXr = inX
libre3: mov     ax,DtaY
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
        jmp     libre7
libre4: neg     DtaY    ; Dtay = -DtaY
        mov     inY,-1  ; inY = -1
        jmp     libre1
libre5: neg     DtaX    ; DtaX = -DtaX
        mov     inX,-1  ; inX -1
        jmp     libre2
libre6: mov     inXr,0  ; inXr = 0
        mov     bx,inY
        mov     inYr,bx ; inYr = inY
        mov     bx,DtaY
        mov     DtaX,bx ; DTaX = DtaY
        mov     DtaY,ax ; DtaY = DtaX
        jmp     libre3
libre7: call    putPix
        mov     ax,x
        cmp     ax,x2   ; x = x2 ?
        jne     libre8
        mov     ax,y
        cmp     ax,y2   ; y = y2 ?
        jne     libre8
        ret
libre8: cmp     dni,0   ; dni >= 0 ?
        jnge    libre9
        mov     ax,inX
        add     x,ax
        mov     ax,inY  ; x = x + inX
        add     y,ax    ; y = y + inY
        mov     ax,dnT
        add     dni,ax  ; dn(i+1) = dni+dnT
        jmp     libre7
libre9: mov     ax,inXr
        add     x,ax    ; x = x + inXr
        mov     ax,inYr
        add     y,ax    ; y = y + inYr
        mov     ax,dnS	
        add     dni,ax  ; dn(i+1) = dni + dnS
        jmp     libre7
liBres  endp
;--------------------Draws double line---------------
;                    ----------------
libres2 proc
        call    liBres
        dec     y1
        dec     y2
        call    liBres
        add     y1,2
        add     y2,2
        call    liBres
        dec     x1
        dec     x2
        call    liBres
        add     x1,2
        add     x2,2
        call    liBres
        ret
libres2 endp
;--------------Converts min/sec to hands--------------
;              -------------------------
; Convierte Min, y Seg a posiciones de manecillas
; Devuelve el angulo en AX
ms2man  proc
        mov     bl,-6   ;-+
        imul    bl      ; |> theta = -6seg+90
        add     ax,90   ;-+
        ret
ms2man  endp
;----------------Converts Hrs to hands----------------
;                ---------------------
; Convierte Hrs (en AL) a posiciones de manecillas
; Devuelve el angulo en AX
Hr2man  proc
        mov     bl,-30       ;-+
        imul    bl           ; |> theta = -30hr+90
        add     ax,90        ;-+
        mov     cl,valbin[1] ;-+ Ajusta la manecilla
        cmp     cl,12        ; | de la hora (con 6 
        jb      Hr01         ; | grados) cada 12
        sub     ax,6         ; | minutos
        cmp     cl,24        ; |
        jb      Hr01         ; |
        sub     ax,6         ; |
        cmp     cl,36        ; |
        jb      Hr01         ; |
        sub     ax,6         ; |
        cmp     cl,48        ; |
        jb      Hr01         ; |
        sub     ax,6         ;-+
Hr01:   ret
Hr2man  endp
;--------------Sine and cosine of an angle------------
;              ---------------------------
; en radius = escalamiento
sicoX   proc
        finit
        fild    theta
        fldpi		;-+ 
        fmulp   st(1),st; |
        mov     tem,180 ; |>theta a radianes
        fild    tem     ; |
        fdiv            ;-+
        fsincos         ; sin(theta) y cos(theta)

        fld     fitX
        fild    radius  ; szCLK
        fmulp   st(1),st
        fmulp   st(1),st
        frndint         ; y = r*sin(theta)
        fistp   sinx    ; guardamos y

        fild    radius  ; szCLK
        fmulp   st(1),st
        frndint         ; x = r*cos(theta)
        fistp   cosx    ; guardamos x
        ret
sicoX   endp
;------------------Creates a time delay---------------
;                  --------------------
Delay   proc
        mov     ah,2ch
        int     21h
        mov     al,dh
de1:
        mov     ah,2ch
        int     21h
        cmp     dh,al
        je      de1
        ret
Delay   endp
;-------------------Writes a string-------------------
;                   ---------------
esCad   proc
        mov     ah,09
        int     21h
        ret
esCad   endp
;--------------------Puts cursor----------------------
;                    -----------
poCur   proc
        mov     ah,02
        mov     dx,0045h
        int     10h
        ret
Pocur	endp
;-----------------------------------------------------
codigo  ends
        end     program
