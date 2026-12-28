.MODEL SMALL        ; Modelo de memoria SMALL
.STACK 100h         ; Pila de 256 bytes

.386                ; Habilita instrucciones 80386 (use16)
;.387                ; (Opcional para coprocesador)
.CODE               ; Segmento de código

pila segment stack
    dw 100 dup(0)
pila ends

datos segment
    init_tick dw ?          ; Tick inicial para retardo
    target_tick dw ?        ; Tick objetivo
    delay_ticks equ 18      ; 18 ticks ≈ 1 segundo

    pa_port equ 0300h       ; Dirección puerto PA del PPI
    ppi_control_port equ 0303h ; Registro de control del PPI
    ppi_control_word equ 80h ; Configura PA como salida (Modo 0)

    exit_message db 'Presione tecla para salir...$'
datos ends

;----------------------------------------------------------
codigo segment use16

program proc far
    assume ss:pila, ds:datos, cs:codigo, es:datos ; Segmentos del programa

    push ds                 ; Guardar DS
    xor ax, ax              ; Limpiar AX
    push ax                 ; RETF al finalizar
    mov ax, datos           ; Cargar segmento de datos
    mov ds, ax              ; Configurar DS

    mov dx, ppi_control_port ; Configurar PPI: PA como salida
    mov al, ppi_control_word
    out dx, al

    mov ah, 09h             ; Mostrar mensaje de salida
    lea dx, exit_message
    int 21h

main_loop:
    mov dx, pa_port         ; Encender LED (PA0)
    mov al, 01h
    out dx, al
    call delay_1_second

    mov dx, pa_port         ; Apagar LED
    mov al, 00h
    out dx, al
    call delay_1_second

    mov ah, 0Bh             ; Verificar tecla presionada
    int 21h
    cmp al, 0FFh            ; FFh = tecla disponible
    jne main_loop           ; Repetir si no se presiona

    ret                     ; Retorno al DOS
program endp

;----------------------------------------------------------
; Retardo de 1 segundo usando INT 1Ah (BIOS)
delay_1_second proc
    push ax
    push dx

    mov ah, 00h             ; Leer tick actual (DX:CX)
    int 1Ah
    mov init_tick, dx       ; Guardar parte baja del tick

    mov ax, init_tick       ; Calcular tick objetivo
    add ax, delay_ticks
    mov target_tick, ax

delay_loop:
    mov ah, 00h             ; Leer tick actual
    int 1ah
    cmp dx, target_tick     ; Comparar con objetivo
    jb delay_loop           ; Repetir si no alcanzado

    pop dx
    pop ax
    ret
delay_1_second endp

codigo ends
end program