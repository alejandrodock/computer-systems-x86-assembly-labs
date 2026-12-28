;-------------------------------------
;--      Chat Serial con USART 8251   --
; NONBRE: IVAN ALEJANDRO MENDOZA MENDOZA
;-------------------------------------
            page 65,132
title       Chat serial entre dos computadoras

;----------------------------------------------------------
pila    segment para stack 'stack'
        dw      100 dup(?)
pila    ends
;----------------------------------------------------------
datos   segment para 'data'
tx_buffer   db  100 dup(0)          ; Buffer de transmisión
rx_buffer   db  100 dup(0)          ; Buffer de recepción
cursor      dw  0                   ; Posición actual del cursor
msg_prompt  db  '>', '$'            ; Prompt visual
msg_newline db  0Dh, 0Ah, '$'       ; Salto de línea
datos   ends
;------------------------------------------------------------------
codigo  segment para 'code'
program proc far
        assume  ss:pila, ds:datos, cs:codigo, es:datos

        push    ds
        sub     ax, ax
        push    ax
        mov     ax, datos
        mov     ds, ax
        mov     es, ax

        call    init_usart

chat_loop:
        call    check_keypress      ; Verificar si se escribió algo
        call    send_char           ; Enviar si hay dato listo
        call    receive_char        ; Recibir si hay dato disponible
        jmp     chat_loop

program endp
;------------------------------------------------------------------
; INICIALIZACIÓN DEL USART 8251
;------------------------------------------------------------------
init_usart proc
        push    ax
        push    dx

        ; Resetear USART
        mov     dx, 301h
        mov     al, 0
        out     dx, al
        out     dx, al
        out     dx, al
        mov     al, 40h
        out     dx, al

        ; Configurar modo: 7Eh → 8N1, 16x clock
        mov     al, 7Eh
        out     dx, al

        ; Comando: 15h → habilitar Tx/Rx
        mov     al, 15h
        out     dx, al

        pop     dx
        pop     ax
        ret
init_usart endp
;------------------------------------------------------------------
; VERIFICAR SI SE PRESIONÓ UNA TECLA
;------------------------------------------------------------------
check_keypress proc
        mov     ah, 01h
        int     16h
        jz      no_key

        mov     ah, 00h
        int     16h

        cmp     al, 1Bh         ; Tecla ESC para salir
        je      exit_program

        cmp     al, 0Dh         ; Enter → salto de línea
        je      newline

        ; Añadir caracter al buffer TX
        mov     bx, cursor
        mov     tx_buffer[bx], al
        inc     bx
        mov     cursor, bx

        jmp     show_char

newline:
        mov     al, 0Dh
        mov     tx_buffer[bx], al
        inc     bx
        mov     al, 0Ah
        mov     tx_buffer[bx], al
        inc     bx
        mov     cursor, bx

show_char:
        mov     ah, 0Eh
        int     10h

no_key:
        ret
check_keypress endp
;------------------------------------------------------------------
; ENVIAR CARACTER AL PUERTO SERIE
;------------------------------------------------------------------
send_char proc
        push    ax
        push    dx
        push    bx

        mov     dx, 301h        ; Registro de estado
        in      al, dx
        and     al, 1           ; Verificar TxRDY
        jz      done_send

        mov     bx, cursor
        cmp     bx, 0
        je      done_send

        mov     al, tx_buffer[bx-1]
        cmp     al, '$'
        je      done_send

        mov     dx, 300h        ; Puerto de datos
        mov     al, tx_buffer[bx-1]
        out     dx, al

done_send:
        pop     bx
        pop     dx
        pop     ax
        ret
send_char endp
;------------------------------------------------------------------
; RECIBIR CARACTER DEL PUERTO SERIE
;------------------------------------------------------------------
receive_char proc
        push    ax
        push    dx
        push    bx

        mov     dx, 301h
        in      al, dx
        and     al, 2           ; Verificar RxRDY
        jz      done_recv

        mov     dx, 300h        ; Puerto de datos
        in      al, dx

        mov     ah, 0Eh
        int     10h

done_recv:
        pop     bx
        pop     dx
        pop     ax
        ret
receive_char endp
;------------------------------------------------------------------
; SALIDA DEL PROGRAMA
;------------------------------------------------------------------
exit_program proc
        mov     ax, 4C00h
        int     21h
exit_program endp
;------------------------------------------------------------------
codigo  ends
        end program