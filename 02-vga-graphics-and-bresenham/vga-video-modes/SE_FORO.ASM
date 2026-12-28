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
datoseg    segment
lineas     db     196,'$'
lineas1    db     179,'$'
es_sup_der db     218,'$'
es_sup_izq db     191,'$'
es_inf_der db     192,'$'
es_inf_izq db     217,'$'
contador   db     00
contador1  db     00
contador2  db     00
encender   db     15,'$'
apagar     db     20h,'$'
color      db     00
dir        db     00
rojo       dw     0613h
amarillo   dw     0613h+0400h ;posicion en pantalla
verde      dw     0613h+0800h
t_largo    dw     0ffffh
t_corto    dw     00ffh
tiempo     dw     00ffh
tubo       db     219,'$'
tubito     db     223,'$'
titulo     db     'PROGRAMA DE SIMULACION DE UN SEMAFORO','$'
texto1     db     'INF246 Programacion de sistemas I','$'
texto2     db     'Proyecto segundo parcial','$'
texto3     db     'Por F.Javier Sanabria Garcia','$'
texto4     db     'Digite cualquier tecla para terminar...','$'
datoseg    ends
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
;                 pone pa presentacion del programa
;
           mov     dx,0216H
           call    poner
           lea     dx,titulo
           call    raya
           mov     dx,dos
           call    poner
           lea     dx,texto1
           call    raya
           mov     dx,dos+0200h
           call    poner
           lea     dx,texto2
           call    raya
           mov     dx,dos+0400h
           call    poner
           lea     dx,texto3
           call    raya
           mov     dx,1801h
           call    poner
           lea     dx,texto4
           call    raya
;----------------------------------------------------------
;                   Dibuja los tubos del semaforo
;
           mov     contador1,03
           mov     dx,uno+00ffh
tubo2:
           call    poner
           push    dx
           lea     dx,tubito
           call    raya
           pop     dx
           add     dx,0400h
           dec     contador1
           jnz     tubo2

           mov     dx,uno+00fdh
           mov     contador,15
tubo1:
           call    poner
           push    dx
           lea     dx,tubo
           call    raya
           pop     dx
           add     dx,0100h
           dec     contador
           jnz     tubo1

           mov     contador,07
           sbb     dx,0003h
tubo3:
           call    poner
           push    dx
           lea     dx,tubito
           call    raya
           pop     dx
           add     dx,0001h
           dec     contador
           jnz     tubo3

;----------------------------------------------------------
;                       lineas horizontales
;
           mov     dx,uno
           mov     contador1,06
otro1:
           mov     contador,06
otro:
           call    poner
           push    dx
           lea     dx,lineas
           call    raya
           pop     dx
           inc     dx
           dec     contador
           cmp     contador,00
           jnz     otro
           add     dh,2
           mov     dl,10h
           dec     contador1
           cmp     contador1,00
           jnz     otro1
;----------------------------------------------------------
;                 esquinas superiores de los cuadros
;
           mov     dx,uno
           mov     contador2,3
mas1:
           call    poner
           push    dx
           lea     dx,es_sup_der
           call    raya
           pop     dx
           add     dl,06
           push    dx
           call    poner
           lea     dx,es_sup_izq
           call    raya
           pop     dx
           sbb     dl,06
           add     dh,4
           dec     contador2
           cmp     contador2,00
           jnz     mas1
;----------------------------------------------------------
;             esquinas inferiores de los cuadrados
;
           mov     dx,uno+0200h
           mov     contador2,3
mas2:
           call    poner
           push    dx
           lea     dx,es_inf_der
           call    raya
           pop     dx
           add     dl,06
           push    dx
           call    poner
           lea     dx,es_inf_izq
           call    raya
           pop     dx
           sbb     dl,06
           add     dh,4
           dec     contador2
           cmp     contador2,00
           jnz     mas2
;----------------------------------------------------------
;                      lineas verticales
;
           mov     dx,uno+0100h
           mov     contador2,3
mas:
           push    dx
           call    poner
           lea     dx,lineas1
           call    raya
           pop     dx
           add     dl,06
           call    poner
           push    dx
           lea     dx,lineas1
           call    raya
           pop     dx
           sbb     dl,06
           add     dh,4
           dec     contador2
           cmp     contador2,00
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
           call    poner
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

P_color    proc
           push    dx
           call    poner
           lea     dx,encender
           call    raya
           call    retardo
           pop     dx
           call    poner
           lea     dx,apagar
           call    raya
           ret
P_color    endp

poner      proc
           mov     bh,00
           mov     ah,02
           int     10h
           ret
poner      endp

raya       proc
           mov     ah,09
           int     21h
           ret
raya       endp

limpiar    proc
           ret
limpiar    endp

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

codiseg    ends
           end     inicio