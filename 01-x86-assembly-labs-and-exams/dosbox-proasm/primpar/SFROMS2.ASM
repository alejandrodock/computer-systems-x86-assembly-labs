page 60,132
title      2do. PARCIAL Simulacion de un semaforo
;----------------------------------------------------------
uno        equ     051Ah
;----------------------------------------------------------
; Macros optimizadas
pocur      macro   pos
           mov     ah, 02
           mov     dx, pos
           int     10h
           endm

esCadena   macro   cadena
           mov     ah, 09
           lea     dx, cadena
           int     21h
           endm

esChar     macro   char, attr
           mov     ah, 09h
           mov     al, char
           mov     bl, attr
           int     10h
           endm
;----------------------------------------------------------
pilaseg    segment stack
           dw      32 dup('la')
pilaseg    ends
;----------------------------------------------------------
datoseg    segment
lineas        db     196,'$'     ; Carácter 196 decimal (C4h) => '─'
lineas1       db     179,'$'     ; 179 decimal (B3h) => '│'
esupder       db     218,'$'     ; Esquina sup izq (┌)
esupizq       db     191,'$'     ; Esquina sup der (┐)
einfder       db     192,'$'     ; Esquina inf izq (└)
einfizq       db     217,'$'     ; Esquina inf der (┘)
rojo          dw     061Dh
amarillo      dw     061Dh+0400h
verde         dw     061Dh+0800h
colores       db    0Ch, 04h       ; Rojo (on, off)
              db    0Eh, 06h       ; Amarillo (on, off)
              db    0Ah, 02h       ; Verde (on, off)
luz           db    219
t_largo       dw    9FFFh
t_corto       dw    3000h
t_delay       dw    0A000h          ; Retardo base
tubo          db     219,'$'
tubito        db     223,'$'
titulo        db     'PROGRAMA DE SIMULACION DE UN SEMAFORO','$'
instrucciones db     'Presione Enter para avanzar, P para pausar, R para reanudar, q para salir...','$'
pausado       db     0              ; Bandera para pausar (0 = no pausado, 1 = pausado)
secuencia     dw     rojo, t_largo, 0    ; Rojo (índice 0)
              dw     amarillo, t_corto, 1 ; Amarillo (índice 1)
              dw     verde, t_largo, 2    ; Verde (índice 2)
              dw     amarillo, t_corto, 1 ; Amarillo (índice 1)
secuencia_fin label word
datoseg       ends
;----------------------------------------------------------
codiseg    segment
inicio     proc    far
           assume  cs:codiseg,ss:pilaseg,ds:datoseg
           push    ds
           xor     ax, ax
           push    ax
           mov     ax, datoseg
           mov     ds, ax
           mov     bh, 00

           call    borrar
;----------------------------------------------------------
           pocur   0216h
           esCadena titulo
           pocur   1801h
           esCadena instrucciones
;----------------------------------------------------------
           mov     dx, uno+0002h
           mov     ch, 15
           pocur   dx
           mov     ah, 09h
           mov     al, 219
           mov     bl, 07h
           mov     cx, 15
           int     10h

           mov     ch, 07
           sbb     dx, 0001h
           pocur   dx
           mov     al, 223
           mov     cx, 07
           int     10h

           mov     ch, 3
           mov     dx, uno
dibujar_cuadros:
           call    dibujar_cuadro
           add     dh, 4
           dec     ch
           jnz     dibujar_cuadros
;----------------------------------------------------------
semaforo:
           lea     si, secuencia
           mov     ch, 4
ciclo_luces:
           mov     ah, 0bh
           int     21h
           cmp     al, 0ffh
           je      fin

           lodsw
           mov     dx, ax
           lodsw
           mov     di, ax
           lodsb
           mov     bl, al
           mov     ax, di
           call    P_color

           dec     ch
           jnz     ciclo_luces
           jmp     semaforo
fin:
           call    borrar
           pocur   0000h
           ret
inicio     endp
;----------------------------------------------------------
dibujar_cuadro proc
           pocur   dx
           esCadena esupder

           inc     dl
           pocur   dx
           mov     ah, 09h
           mov     al, 196
           mov     bl, 07h
           mov     cx, 5
           int     10h

           inc     dl
           pocur   dx
           esCadena esupizq

           mov     cl, 3
           inc     dh
           sub     dl, 6
dibujar_lineas_v:
           pocur   dx
           mov     ah, 09h
           mov     al, 179
           mov     bl, 07h
           mov     cx, 1
           int     10h
           add     dl, 6
           pocur   dx
           int     10h
           sub     dl, 6
           inc     dh
           dec     cl
           jnz     dibujar_lineas_v

           pocur   dx
           esCadena einfder

           inc     dl
           pocur   dx
           mov     ah, 09h
           mov     al, 196
           mov     bl, 07h
           mov     cx, 5
           int     10h

           inc     dl
           pocur   dx
           esCadena einfizq

           ret
dibujar_cuadro endp
;----------------------------------------------------------
borrar     proc
           mov     ax, 0600h
           xor     cx, cx
           mov     dx, 184fh
           mov     bh, 07
           int     10h
           ret
borrar     endp
;----------------------------------------------------------
P_color    proc
           push    dx
           mov     cx, 1
           add     bl, bl
           mov     di, bx
           xor     bh, bh

           pocur   dx
           mov     bl, colores[di]
           esChar  luz, bl

           mov     di, ax
           mov     cx, t_delay
           xor     si, si          ; Contador para controlar la frecuencia de verificación
retardo_loop:
           dec     cx
           jz      check_key       ; Si cx llega a 0, verificar tecla
           jmp     retardo_loop
check_key:
           inc     si
           cmp     si, 100         ; Verificar cada 100 iteraciones
           jne     continue_retardo
           mov     ah, 0bh
           int     21h
           cmp     al, 0ffh
           jne     continue_retardo
           mov     ah, 07h         ; Leer tecla sin eco
           int     21h
           cmp     al, 0Dh         ; ¿Es Enter?
           je      apagar_luz      ; Avanzar al siguiente estado
           cmp     al, 'q'         ; ¿Es 'q'?
           je      key_pressed     ; Salir del programa
           cmp     al, 'p'         ; ¿Es 'P'?
           je      pausar          ; Pausar la animación
           cmp     al, 'r'         ; ¿Es 'R'?
           je      reanudar        ; Reanudar la animación
           xor     si, si          ; Reiniciar contador si no hay tecla
continue_retardo:
           mov     cx, t_delay     ; Restaurar cx para el próximo segmento del retardo
           dec     di
           jnz     retardo_loop

apagar_luz:
           pocur   dx
           mov     bl, colores[di+1]
           esChar  luz, bl

           pop     dx
           ret
pausar:
           mov     al, 1
           mov     ds:pausado, al  ; Establecer bandera de pausa
pause_loop:
           mov     ah, 0bh
           int     21h
           cmp     al, 0ffh
           jne     pause_loop
           mov     ah, 07h
           int     21h
           cmp     al, 'r'         ; Esperar 'R' para reanudar
           jne     pause_loop
           ; Caer a reanudar
reanudar:
           mov     al, 0
           mov     ds:pausado, al  ; Reiniciar bandera de pausa
           xor     si, si          ; Reiniciar contador
           mov     cx, t_delay
           jmp     retardo_loop
key_pressed:
           pop     dx
           jmp     fin
P_color    endp
;----------------------------------------------------------
codiseg    ends
           end     inicio