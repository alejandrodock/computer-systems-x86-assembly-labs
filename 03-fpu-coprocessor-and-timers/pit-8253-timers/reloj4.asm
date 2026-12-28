pila   segment stack
       dw      100 dup(0)
pila   ends
;-----------------------------------------------------
datos  segment
valbin db      4 dup(0)
valasc db      00,00,10,00,00,10,00,00,10,00,00,24h
posDig dw      0100h,0107h,010Eh,0115h,011Ch,0123h ; HH:MM:
       dw      012Ah,0131h,0138h,013Fh,0146h       ; SS:CC
num    db      0ch,12h,12h,12h,12h,0ch,00h ; 0
       db      04h,0ch,14h,04h,04h,1eh,00h ; 1
       db      0ch,12h,02h,0ch,10h,1eh,00h ; 2
       db      1ch,02h,0ch,02h,12h,0ch,00h ; 3
       db      02h,12h,12h,1eh,02h,02h,00h ; 4
       db      1eh,10h,1ch,02h,02h,1ch,00h ; 5
       db      0eh,10h,1ch,12h,12h,0ch,00h ; 6
       db      1eh,02h,04h,08h,08h,08h,00h ; 7
       db      0ch,12h,0ch,12h,12h,0ch,00h ; 8
       db      0ch,11h,11h,0eh,01h,1ch,00h ; 9
       db      00h,04h,04h,00h,04h,04h,00h ; :
x      db      0 ; Control posiciones de bit
fil    db      0 ; Control posiciones de pantalla
col    db      0
flag   db      0
Ktic   dw      0 ; Tic del sistema
datos  ends
;-----------------------------------------------------
codigo segment para 'code'
progra proc    far
       assume  ss:pila,ds:datos,cs:codigo
       push    ds
       sub     ax,ax
       push    ax
       mov     ax,datos
       mov     ds,ax
       mov     ax,0b800h ; Parrafo del segmento*16
       mov     es,ax
       call    bopan
otro:
       call    reloj
       lea     dx,valasc
       mov     flag,1
       call    dplay
       call    delay
       mov     flag,0
       call    dplay
       mov     ah,0bh
       int     21h
       cmp     al,0ffh
       jne     otro
       ret
progra endp
;-------------------Despliega en pantalla-------------
;                   ---------------------
dplay  proc
       push    dx
       push    ax
       mov     di,0
       mov     bx,0
       mov     cx,8
dis1:
       mov     al,valasc[di] ; Hrs
       mov     dx,posDig[bx] ; fil,col
       call    font
       inc     di
       inc     bx
       inc     bx
       loop    dis1
       pop     ax
       pop     dx
       ret
dplay  endp
;--------------Dibuja un numero en pantalla-----------
;              ----------------------------
font   proc
       push    bx
       mov     fil,dh
       mov     col,dl
       mov     bl,7         ; -+
       mul     bl           ;  |> AX = ALxBL
       mov     bx,ax        ; -+
       mov     si,0
fo1:
       push    dx
       mov     x,8
       mov     col,dl
       mov     al,num[si+bx]
fo2:
       shl     al,1
       jnc     fo3
       call    punto
fo3:
       inc     col
       dec     x
       cmp     x,0
       jne     fo2
       pop     dx
       inc     fil
       inc     si
       cmp     si,7
       jne     fo1
       pop     bx
       ret
font   endp
;----------------------Punto y atributo---------------
;                      ----------------
punto  proc
       push    bx
       call    pomem
       cmp     flag,1
       jne     pu1
       mov     byte ptr es:[bx],254   ; Caracter
       mov     byte ptr es:[bx+1],1Eh ; Atributo
pu2:
       pop     bx
       ret
pu1:
       mov     byte ptr es:[bx],20h   ; borra caracter
       jmp     pu2
punto  endp
;---------------memoria = f(fila,columna)-------------
;               -------------------------
pomem  proc
       push    ax
       mov     al,fil ; fila*(ancho de fila)*2
       mov     bl,160
       mul     bl     ; AX = ALxBL
       mov     bx,ax
       mov     al,col ; columna*2
       shl     al,1
       cbw
       add     bx,ax
       pop     ax
       ret
pomem  endp
;-----------------------------------------------------
bopan  proc
       mov     ax,1E20h
       mov     cx,80*25
       mov     di,0
       rep     stosw
       ret
bopan  endp
;-------------------diplays de la hora----------------
;                   ------------------
reloj  proc
       call    leTime
       lea     di,valbin[0] ; Horas
       lea     si,valasc[0]
       mov     cx,4
re1:
       mov     al,[di]      ; Min, Seg, Cen
       call    binasc
       inc     di
       add     si,3
       loop    re1
       ret
reloj  endp
;----------------Lee la hora del sistema--------------
;                -----------------------
leTime proc
       mov     ah,2ch       ;hora del sistema
       int     21h
       mov     valbin[0],ch ;Hora
       mov     valbin[1],cl ;Minutos
       mov     valbin[2],dh ;Segundos
       mov     valbin[3],dl ;Centesimas
       ret
leTime endp
;-------------Convierte de binario a ASCII------------
;              ----------------------------
binasc proc
       push    cx
       cbw               ;Dividendo en AX
       mov     cl,10     ;factor de division
       div     cl        ;entre cl
       mov     [si+1],ah ;guarda resto
       mov     [si],al   ;guarda cociente
       pop     cx
       ret
binasc endp
;----------------Retardo en base al TIC---------------
;                ----------------------
delay	proc
        mov ah,0
        int 1ah
        add dx,1         ;Modifica el Tic
        mov Ktic,dx
de01:
        mov ah,0
        int 1ah
        cmp dx,Ktic
        jne de01
        ret
delay	endp
;-----------------------------------------------------
codigo  ends
        end  progra
