.MODEL SMALL        ; Modelo de memoria SMALL
.STACK 100h         ; Pila de 256 bytes

.386                ; Habilita instrucciones 80386 (use16)
.CODE               ; Segmento de código

pila segment stack
    dw 100 dup(0)
pila ends

datos segment
    current_row db 0        ; Fila actual del cursor (para nueva línea)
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

    ; Inicializar fila actual
    mov byte ptr [current_row], 0

main_loop:
    ; Encender LED (PA0)
    mov dx, pa_port
    mov al, 01h
    out dx, al
    call delay_1_second
    call show_message       ; Mostrar mensaje en nueva línea

    ; Apagar LED
    mov dx, pa_port
    mov al, 00h
    out dx, al
    call delay_1_second
    call show_message       ; Mostrar mensaje en nueva línea

    ; Verificar tecla presionada
    mov ah, 0Bh
    int 21h
    cmp al, 0FFh            ; FFh = tecla disponible
    jne main_loop           ; Repetir si no se presiona

    ret                     ; Retorno al DOS
program endp

;----------------------------------------------------------
; Rutina: show_message
; Propósito: Muestra el mensaje en una nueva línea
show_message proc
    push ax
    push bx
    push dx

    ; Configurar posición del cursor
    mov ah, 02h             ; Función 02h: Posicionar cursor
    xor bh, bh              ; Página 0
    mov bl, [current_row]   ; Fila actual
    mov dh, bl              ; DH = fila
    xor dl, dl              ; DL = columna 0
    int 10h                 ; Llamar BIOS

    ; Mostrar mensaje
    mov ah, 09h             ; Función 09h: Imprimir cadena
    lea dx, exit_message
    int 21h

    ; Incrementar fila
    inc byte ptr [current_row]

    pop dx
    pop bx
    pop ax
    ret
show_message endp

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