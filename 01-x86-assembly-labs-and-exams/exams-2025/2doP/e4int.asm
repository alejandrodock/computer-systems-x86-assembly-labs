;-------------------------------------
;--      Sistema de Interrupciones PIC   --
; NONBRE: IVAN ALEJANDRO MENDOZA MENDOZA
;-------------------------------------
            page 65,132
title       Configuración y manejo de interrupciones con PIC 8259

;----------------------------------------------------------
pila    segment para stack 'stack'
        dw      100 dup(?)
pila    ends
;----------------------------------------------------------
datos   segment para 'data'
        ; No se requieren variables en el segmento de datos para este programa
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

        ; Inicialización del PIC-8259
        mov     dx, 20h          ; Dirección del PIC maestro (puerto ICW1)
        mov     al, 11h          ; ICW1: SNGL=1, LTIM=0, ADI=0, IC4=1
        out     dx, al

        mov     dx, 21h          ; Puerto para ICW2, ICW3, ICW4
        mov     al, 00h          ; ICW2: Vector base 0x00 (para IRQ0)
        out     dx, al

        mov     al, 04h          ; ICW3: Conexión en cascada (no aplicable aquí)
        out     dx, al

        mov     al, 01h          ; ICW4: SFNM=0, BUF=1, M/S=1, AEOI=1, μP=1
        out     dx, al

        ; Configurar los vectores de interrupción para IRQ0 e IRQ5
        cli                     ; Deshabilitar interrupciones
        mov     ax, 0
        mov     es, ax          ; Segmento 0 para la tabla de vectores de interrupción
        mov     bx, 00h         ; Vector para IRQ0 (0x00)
        mov     word ptr es:[bx], offset irq0_handler
        mov     word ptr es:[bx+2], seg irq0_handler
        mov     bx, 20h         ; Vector para IRQ5 (0x20, ya que base es 0x00 + 5*4)
        mov     word ptr es:[bx], offset irq5_handler
        mov     word ptr es:[bx+2], seg irq5_handler
        sti                     ; Habilitar interrupciones

        ; Programa principal: bucle infinito
bucle:
        jmp     bucle           ; Bucle infinito

program endp
;------------------------------------------------------------------
; ISR de IRQ0
;------------------------------------------------------------------
irq0_handler proc
        push    ax           ; Guardar registros
        mov     al, 20h      ; Enviar EOI al PIC
        out     20h, al

        ; Forzar atención a IRQ5
        mov     al, 20h      ; Máscara para deshabilitar todas las interrupciones excepto IRQ5
        out     21h, al      ; Escribir en el registro IMR del PIC

        pop     ax           ; Restaurar registros
        iret                 ; Retornar de la ISR
irq0_handler endp
;------------------------------------------------------------------
; ISR de IRQ5
;------------------------------------------------------------------
irq5_handler proc
        push    ax           ; Guardar registros
        ; Lógica para manejar IRQ5
        mov     ah, 0Eh      ; Función TTY BIOS
        mov     al, '5'      ; Imprimir carácter '5'
        int     10h
        pop     ax           ; Restaurar registros
        iret                 ; Retornar de la ISR
irq5_handler endp
;------------------------------------------------------------------
codigo  ends
        end program