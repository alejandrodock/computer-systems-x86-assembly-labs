           page 60,132
title      2do. PARCIAL Simulacion de un semaforo
;----------------------------------------------------------
uno        equ     0510h
dos        equ     0920h
;----------------------------------------------------------
pilaseg    segment stack
           dw      32 dup('la')
pilaseg    ends
;----------------------------------------------------------
datoseg		segment
lineas		db     196,'$'
lineas1		db     179,'$'
esupder 	db     218,'$'
esupizq 	db     191,'$'
einfder 	db     192,'$'
einfizq 	db     217,'$'
cont		db     00
cont1		db     00
cont2		db     00
encender	db     15,'$'
apagar		db     20h,'$'
color		db     00
dir			db     00
rojo		dw     0613h
amarillo	dw     0613h+0400h ;posicion en pantalla
verde		dw     0613h+0800h
t_largo		dw     0ffffh
t_corto		dw     00ffh
tiempo		dw     00ffh
tubo		db     219,'$'
tubito		db     223,'$'
titulo		db     'PROGRAMA DE SIMULACION DE UN SEMAFORO','$'
texto4		db     'Digite cualquier tecla para terminar...','$'
datoseg		ends
;----------------------------------------------------------
codiseg    segment
inicio     proc    far
           assume  cs:codiseg,ss:pilaseg
           push    ds
           sub     ax,ax
           push    ax
           mov     ax,datoseg
           mov     ds,ax

           call    borrar
;----------------------------------------------------------
;                 presentacion del programa
;
           mov     dx,0216H
           call    pocur
           lea     dx,titulo
           call    esCadena
           mov     dx,1801h
           call    pocur
           lea     dx,texto4
           call    esCadena
;----------------------------------------------------------
;                   Dibuja los tubos del semaforo
;
           mov     cont1,03
           mov     dx,uno+00ffh
tubo2:
           call    pocur
           push    dx
           lea     dx,tubito
           call    esCadena
           pop     dx
           add     dx,0400h
           dec     cont1
           jnz     tubo2

           mov     dx,uno+00fdh
           mov     cont,15
tubo1:
           call    pocur
           push    dx
           lea     dx,tubo
           call    esCadena
           pop     dx
           add     dx,0100h
           dec     cont
           jnz     tubo1

           mov     cont,07
           sbb     dx,0003h
tubo3:
           call    pocur
           push    dx
           lea     dx,tubito
           call    esCadena
           pop     dx
           add     dx,0001h
           dec     cont
           jnz     tubo3

;----------------------------------------------------------
;                       lineas horizontales
;
           mov     dx,uno
           mov     cont1,06
otro1:
           mov     cont,06
otro:
           call    pocur
           push    dx
           lea     dx,lineas
           call    esCadena
           pop     dx
           inc     dx
           dec     cont
           cmp     cont,00
           jnz     otro
           add     dh,2
           mov     dl,10h
           dec     cont1
           cmp     cont1,00
           jnz     otro1
;----------------------------------------------------------
;                 esquinas superiores de los cuadros
;
           mov     dx,uno
           mov     cont2,3
mas1:
           call    pocur
           push    dx
           lea     dx,esupder
           call    esCadena
           pop     dx
           add     dl,06
           push    dx
           call    pocur
           lea     dx,esupizq
           call    esCadena
           pop     dx
           sbb     dl,06
           add     dh,4
           dec     cont2
           cmp     cont2,00
           jnz     mas1
;----------------------------------------------------------
;             esquinas inferiores de los cuadrados
;
           mov     dx,uno+0200h
           mov     cont2,3
mas2:
           call    pocur
           push    dx
           lea     dx,einfder
           call    esCadena
           pop     dx
           add     dl,06
           push    dx
           call    pocur
           lea     dx,einfizq
           call    esCadena
           pop     dx
           sbb     dl,06
           add     dh,4
           dec     cont2
           cmp     cont2,00
           jnz     mas2
;----------------------------------------------------------
;                      lineas verticales
;
           mov     dx,uno+0100h
           mov     cont2,3
mas:
           push    dx
           call    pocur
           lea     dx,lineas1
           call    esCadena
           pop     dx
           add     dl,06
           call    pocur
           push    dx
           lea     dx,lineas1
           call    esCadena
           pop     dx
           sbb     dl,06
           add     dh,4
           dec     cont2
           cmp     cont2,00
           jnz     mas
;----------------------------------------------------------
;                    controla el semaforo
;
semaforo:
           mov     color,04
           mov     ah,0bh
           int     21h
           cmp     al,0ffh
           je      fin
           mov     dx,rojo
           mov     ax,t_largo
           call    P_color       ;rojo
           ror     color,1
           mov     dir,00
direccion:
           cmp     dir,00
           jnz     izquierda
           mov     dx,amarillo
           mov     ax,t_corto
           call    P_color       ;amarillo
           ror     color,1
           mov     dx,verde
           mov     ax,t_largo
           call    P_color       ;verde
           rol     color,1
           mov     dir,01
           jmp     direccion
izquierda:
           mov     dx,amarillo   ;amarillo
           mov     ax,t_corto
           call    P_color
           jmp     semaforo
fin:
           call    borrar
           mov     dx,0000
           call    pocur
           ret
inicio     endp
;----------------------------------------------------------
borrar     proc
           mov     ax,0600h
           mov     cx,0000
           mov     dx,184fh
           mov     bh,07
           int     10h
           ret
borrar     endp
;----------------------------------------------------------
P_color    proc
           push    dx
           call    pocur
           lea     dx,encender
           call    esCadena
           call    retardo
           pop     dx
           call    pocur
           lea     dx,apagar
           call    esCadena
           ret
P_color    endp
;----------------------------------------------------------
pocur  proc
       mov     bh,00
       mov     ah,02
       int     10h
       ret
pocur  endp
;----------------------------------------------------------
esCadena proc
         mov     ah,09
         int     21h
         ret
esCadena endp
;----------------------------------------------------------
retardo    proc
tiempo1:
           mov     bx,tiempo
tiempo2:
           dec     bx
           cmp     bx,0000
           jnz     tiempo2
           dec     ax
           cmp     ax,00
           jnz     tiempo1
           ret
retardo    endp
;----------------------------------------------------------
codiseg    ends
           end     inicio