;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; NOMBRE: IVAN ALEJANDRO MENDOZA MENDOZA
; EXAMEN FINAL, PROGRAMA DE LA PREGUNTA 4
;-----------------------------------------------------------------
.MODEL SMALL
.STACK 100h

.386
.CODE

pila segment stack
    dw 100 dup(?)
pila ends

datos segment
    current_row db 0        ; Fila actual del cursor
    init_tick dw ?          ; Tick inicial para retardo
    target_tick dw ?        ; Tick objetivo
    delay_ticks equ 18      ; 18 ticks ≈ 1 segundo

    pa_port equ 0300h       ; Dirección puerto PA del PPI
    ppi_control_port equ 0303h ; Registro de control del PPI
    ppi_control_word equ 80h ; Configura PA como salida

    ; Mensajes con atributos de color (terminados en 0)
    led_on_msg db 'LED ENCENDIDO', 0  ; Mensaje verde
    led_off_msg db 'LED APAGADO', 0   ; Mensaje rojo
datos ends

;----------------------------------------------------------
codigo segment use16

program proc far
    assume ss:pila, ds:datos, cs:codigo, es:datos

    push ds
    xor ax, ax
    push ax
    mov ax, datos
    mov ds, ax
    mov es, ax              ; ES apunta al segmento de datos

main_loop:
    ; Encender LED (PA0)
    mov dx, pa_port
    mov al, 01h
    out dx, al
    call delay_1_second
    mov al, 1               ; Parámetro: 1 = LED encendido
    call show_message

    ; Apagar LED
    mov dx, pa_port
    mov al, 00h
    out dx, al
    call delay_1_second
    mov al, 0               ; Parámetro: 0 = LED apagado
    call show_message

    ; Verificar tecla presionada
    mov ah, 0Bh
    int 21h
    cmp al, 0FFh
    jne main_loop

    ret
program endp

;----------------------------------------------------------
; Rutina: show_message
; Propósito: Muestra mensaje en verde (LED ON) o rojo (LED OFF)
; Parámetro: AL = 1 (verde), AL = 0 (rojo)
show_message proc
    push ax
    push bx
    push cx
    push dx
    push si

    ; Configurar posición del cursor
    mov ah, 02h
    xor bh, bh
    mov bl, [current_row]
    mov dh, bl
    xor dl, dl
    int 10h

    ; Seleccionar mensaje y color
    cmp al, 1
    je show_green
    ; Mensaje rojo
    mov si, offset led_off_msg
    mov bl, 0Ch             ; Color rojo
    jmp display_message
show_green:
    mov si, offset led_on_msg
    mov bl, 0Ah             ; Color verde

display_message:
    ; Mostrar mensaje carácter por carácter con color
    mov ah, 09h             ; Función 09h: Escribir carácter con atributo
    mov bh, 0               ; Página 0
    mov cx, 1               ; Número de veces a imprimir el carácter

display_char:
    lodsb                   ; Cargar byte de la cadena en AL
    or al, al               ; ¿Fin de cadena?
    jz done                 ; Sí, terminar
    int 10h                 ; Mostrar carácter con atributo
    inc dl                  ; Mover cursor a la derecha automáticamente
    jmp display_char

done:
    ; Incrementar fila
    inc byte ptr [current_row]

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
show_message endp

;----------------------------------------------------------
; Retardo de 1 segundo usando INT 1Ah (BIOS)
delay_1_second proc
    push ax
    push dx

    mov ah, 00h
    int 1Ah
    mov init_tick, dx

    mov ax, init_tick
    add ax, delay_ticks
    mov target_tick, ax

delay_loop:
    mov ah, 00h
    int 1Ah
    cmp dx, target_tick
    jb delay_loop

    pop dx
    pop ax
    ret
delay_1_second endp

codigo ends
end program