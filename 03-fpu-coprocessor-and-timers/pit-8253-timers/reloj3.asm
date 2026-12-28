pila    segment stack
        dw 100 dup(0)
pila    ends
;-----------------------------------------------------
datos  segment
valbin db      4 dup(0)
valasc db      00,00,58,00,00,58,00,00,58,00,00,24h
posDig dw      4602h,3F02h,3802h,3102h     ; Hrs, Mim
       dw      2A02h,2302h,1C02h,1502h     ; Seg, Cen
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
fil    db      0
col    db      0
x      db      0
y      db      0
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
       mov     dx,0045h
       call    pocur
       lea     dx,valasc
       call    esCad
       call    delay
       mov     ah,0bh
       int     21h
       cmp     al,0ffh
       jne     otro
       ret
progra endp
;--------------------Displays de la hora--------------
;                    -------------------
reloj  proc
       call    leTime
       lea     di,valbin[0] ; Horas
       lea     si,valasc[0]
       mov     cx,4
re1:
       mov     al,[di]      ; Minutos, segundos, centesimas
       call    binasc
       inc     di
       add     si,3
       loop    re1
       ret
reloj  endp
;---------------Lee la hora del sistema---------------
;               -----------------------
leTime proc
       mov     ah,2ch ;Obtener la hora del sistema
       int     21h
       mov     valbin[0],ch	;Hora
       mov     valbin[1],cl	;Minutos
       mov     valbin[2],dh	;Segundos
       mov     valbin[3],dl	;Centesimas
       ret
leTime endp
;------------Convierte de binario a ASCII-------------
;            ----------------------------
binasc proc
       push    cx
       cbw               ;Dividendo en AX
       mov     cl,10     ;factor de division
       div     cl        ;entre cl
       or      ax,3030h
       mov     [si+1],ah ;guarda resto
       mov     [si],al   ;guarda cociente
       pop     cx
       ret
binasc endp
;--------------------Borra la pantalla----------------
;                    -----------------
bopan   proc
        mov    ax,1320h
        mov    cx,80*25
        mov    di,0
        rep    stosw
        ret
bopan   endp
;---------------------Genera un retardo---------------
;                     -----------------
delay   proc
        mov    ah,2ch ; DL=centesimas
        int    21h
        mov    al,dl
        add    al,10
de01:
        mov    ah,2ch ; DL=centesimas
        int    21h
        cmp    al,dl
        jbe    de01
        ret
delay   endp
;--------------------Escribe cadena-------------------
;                    --------------
esCad   proc
        mov    ah,09
        int    21h
        ret
esCad   endp
;---------------------Poner cursor -------------------
;                     ------------
poCur   proc
        mov    ah,02
        int    10h
        ret
Pocur   endp
;-----------------------------------------------------
codigo  ends
        end  progra
