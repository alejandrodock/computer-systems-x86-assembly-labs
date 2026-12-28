           page 60,132
title      2do. PARCIAL Simulacion de un semaforo
;----------------------------------------------------------
uno        equ     051Ah
dos        equ     092Ah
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
cont		  db     00          ;contadores para los bucles
cont1	      db     00
cont2		  db     00
encender      db     15,'$'      ; Carácter ASCII 15 (SI): usado para "encender" la luz
apagar        db     20h,'$'     ; 0x20 => un espacio "apaga" el carácter
color		  db     00
dir		      db     00
rojo          dw     061Dh      ;  (fila=06, col=13)
amarillo      dw     061Dh+0400h;  (fila=06+4=10, col=13) => 0A13h
verde         dw     061Dh+0800h;  (fila=06+8=14, col=13) => 0E13h
rojo_on       db    0Ch    ; Rojo brillante (foreground rojo, fondo negro)
amarillo_on   db    0Eh    ; Amarillo brillante (foreground amarillo, fondo negro)
verde_on      db    0Ah    ; Verde brillante (foreground verde, fondo negro)

rojo_off    db    04h    ; Rojo opaco
amarillo_off db   06h    ; Amarillo opaco (marrón en algunos sistemas)
verde_off   db    02h    ; Verde opaco

luz         db     219,'$'     ; Carácter ASCII 15 (☼), pero podría ser 254 (■) también

t_largo    dw    9FFFh    ; 32,768 iteraciones externas (base para rojo/verde)
t_corto    dw    3000h    ; 8,192 iteraciones externas (base para amarillo)
tiempo     dw    0FFFh    ; 1,023 iteraciones internas (aumentado para más duración)
t_repite   dw    000Ah    ; 10 repeticiones externas (factor de amplificación)
tubo          db     219,'$'     ; '█' (carácter 'block' para el tubo)
tubito        db     223,'$'     ; '▀' (carácter block superior)
titulo		  db     'PROGRAMA DE SIMULACION DE UN SEMAFORO','$'
texto4		  db     'Digite cualquier tecla para terminar...','$'
datoseg		  ends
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

           mov     dx, uno+00FDh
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
           mov     dl,1Ah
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
           mov     ah, 0bh
           int     21h
           cmp     al, 0ffh
           je      fin
           mov     dx, rojo
           mov     ax, t_largo
           call    P_color       ; Rojo
           mov     dx, amarillo
           mov     ax, t_corto
           call    P_color       ; Amarillo
           mov     dx, verde
           mov     ax, t_largo
           call    P_color       ; Verde
           mov     dx, amarillo
           mov     ax, t_corto
           call    P_color       ; Amarillo
           jmp     semaforo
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
           push    dx         ; Guarda la posición
           call    pocur      ; Posiciona el cursor

           ; Encender la luz con color brillante
           mov     ah, 09h    ; Función 09h: escribir carácter y atributo
           mov     al, luz    ; Carácter a mostrar (☼ o ■)
           mov     bh, 00     ; Página de video 0
           cmp     dx, rojo   ; ¿Es la luz roja?
           je      set_rojo_on
           cmp     dx, amarillo ; ¿Es la luz amarilla?
           je      set_amarillo_on
           mov     bl, verde_on ; Si no, es verde
           jmp     escribir_on
set_rojo_on:
           mov     bl, rojo_on
           jmp     escribir_on
set_amarillo_on:
           mov     bl, amarillo_on
escribir_on:
           mov     cx, 1      ; Escribir 1 carácter
           int     10h        ; Llamada a la BIOS
           call    retardo    ; Espera

           ; Apagar la luz con color opaco
           call    pocur      ; Reposiciona el cursor
           mov     ah, 09h
           mov     al, luz
           mov     bh, 00
           cmp     dx, rojo
           je      set_rojo_off
           cmp     dx, amarillo
           je      set_amarillo_off
           mov     bl, verde_off
           jmp     escribir_off
set_rojo_off:
           mov     bl, rojo_off
           jmp     escribir_off
set_amarillo_off:
           mov     bl, amarillo_off
escribir_off:
           mov     cx, 1
           int     10h
           pop     dx         ; Restaura la posición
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
           push    cx         ; Guarda cx
           mov     cx, t_repite ; cx = 10 (000Ah)
repite:
           push    ax         ; Guarda ax original
tiempo1:
           mov     bx, tiempo ; bx = 03FFh (1,023)
tiempo2:
           dec     bx         ; Decrementa bx
           cmp     bx, 0000   ; ¿bx = 0?
           jnz     tiempo2    ; Si no, repite
           dec     ax         ; Decrementa ax
           cmp     ax, 00     ; ¿ax = 0?
           jnz     tiempo1    ; Si no, repite
           pop     ax         ; Restaura ax
           loop    repite     ; Decrementa cx y repite si cx != 0
           pop     cx         ; Restaura cx
           ret
retardo    endp
;----------------------------------------------------------
codiseg    ends
           end     inicio