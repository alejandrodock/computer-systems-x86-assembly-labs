;-------------------------------------
;--      Sistema de Interrupción Teclado   --
; NONBRE: IVAN ALEJANDRO MENDOZA MENDOZA
;-------------------------------------
            page 65,132
title       Interrupción personalizada para teclado

;----------------------------------------------------------
pila    segment para stack 'stack'
        dw      100 dup(?)
pila    ends
;----------------------------------------------------------
datos   segment para 'data'
msg     db      'quien se cansa?', 0dh, 0ah, '$' ; Cadena a mostrar
old_int9_offset dw ? ; Dirección offset original de INT 09h
old_int9_segment dw ? ; Segmento original de INT 09h
datos   ends
;------------------------------------------------------------------
codigo  segment para 'code'
program proc far
        assume  ss:pila, ds:datos, cs:codigo

        push    ds
        sub     ax, ax
        push    ax
        mov     ax, datos
        mov     ds, ax

        ; Guardar el vector original de INT 09h
        mov     ah, 35h          ; Servicio para obtener el vector de interrupciones
        mov     al, 09h          ; Vector de interrupciones 09h (teclado)
        int     21h              ; Llamar a DOS
        mov     old_int9_offset, bx
        mov     old_int9_segment, es

        ; Cambiar el vector de interrupciones a nuestra nueva rutina
        mov     ah, 25h          ; Servicio para cambiar el vector de interrupciones
        mov     al, 09h          ; Vector de interrupciones 09h (teclado)
        lea     dx, nueva_int9   ; Dirección de la nueva rutina de interrupción
        int     21h             ; Llamar a DOS

        ; Esperar hasta que se presione ESC
esperar:
        in      al, 60h          ; Leer código de escaneo del teclado
        cmp     al, 1           ; Verificar si se presionó ESC (código 1)
        je      restaurar_int9   ; Si es ESC, restaurar el vector original
        jmp     esperar         ; De lo contrario, seguir esperando

restaurar_int9:
        cli                     ; Deshabilitar interrupciones
        mov     ah, 25h         ; Servicio para cambiar el vector de interrupciones
        mov     al, 09h         ; Vector de interrupciones 09h (teclado)
        mov     dx, old_int9_offset ; Restaurar la dirección original
        mov     es, old_int9_segment
        int     21h             ; Llamar a DOS
        sti                     ; Habilitar interrupciones nuevamente

        ; Terminar el programa
        mov     ax, 4C00h       ; Código de salida 0
        int     21h             ; Llamar a DOS

program endp
;------------------------------------------------------------------
; Nueva rutina de interrupción INT 09h
;------------------------------------------------------------------
nueva_int9 proc
        push    ax
        push    dx
        in      al, 60h         ; Leer código de escaneo del teclado
        cmp     al, 1Fh         ; Verificar si es la tecla 'q' (código 1Fh)
        je      mostrar_cadena   ; Si es 'q', mostrar la cadena
        jmp     fin            ; De lo contrario, terminar la interrupción

mostrar_cadena:
        mov     dx, offset msg  ; Mostrar mensaje "quien se cansa?"
        mov     ah, 09h
        int     21h

fin:
        mov     al, 20h        ; Enviar EOI al PIC
        out     20h, al
        pop     dx
        pop     ax
        iret                   ; Retornar de la ISR

nueva_int9 endp
;------------------------------------------------------------------
codigo  ends
        end program