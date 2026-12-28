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
lineas        db     196,'$'     ; Carácter 196 decimal (C4h) => '─' en la tabla extended
lineas1       db     179,'$'     ; 179 decimal (B3h) => '│'
esupder       db     218,'$'     ; Esquina sup izq (┌)...
esupizq       db     191,'$'     ; Esquina sup der (┐)
einfder       db     192,'$'     ; Esquina inf izq (└)
einfizq       db     217,'$'     ; Esquina inf der (┘)
cont		db     00          ;contadores para los bucles
cont1		db     00
cont2		db     00
encender      db     15,'$'      ; Carácter ASCII 15 (SI): usado para "encender" la luz
apagar        db     20h,'$'     ; 0x20 => un espacio "apaga" el carácter
color		db     00
dir		db     00
rojo          dw     0613h      ;  (fila=06, col=13)
amarillo      dw     0613h+0400h;  (fila=06+4=10, col=13) => 0A13h
verde         dw     0613h+0800h;  (fila=06+8=14, col=13) => 0E13h
t_largo       dw     0ffffh     ; Valor grande => retardo mayor
t_corto       dw     00ffh      ; Valor menor => retardo corto
tiempo		dw     00ffh
tubo          db     219,'$'     ; '█' (carácter 'block' para el tubo)
tubito        db     223,'$'     ; '▀' (carácter block superior)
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
           call    pocur           ;posiciona el cursor
           lea     dx,titulo       
           call    esCadena        ;escribe el titulo
           mov     dx,1801h
           call    pocur           
           lea     dx,texto4
           call    esCadena        ;posiciona y escribe el mensaje
;----------------------------------------------------------
;                   Dibuja los tubos del semaforo
;
           mov     cont1,03
           mov     dx,uno+00ffh
tubo2: ; dibuja las bases superiores de los cuadrados 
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
tubo1: ;dibuja el poste vertical del semaforo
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
tubo3:   ; dibuja la base inferior del poste
           call    pocur
           push    dx
           lea     dx,tubito
           call    esCadena
           pop     dx
           add     dx,0001h
           dec     cont
           jnz     tubo3

;----------------------------------------------------------
;dibuja lineas horizontales de los cuadrados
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
P_color    proc             ;simula el encendido y apagado de una luz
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

           