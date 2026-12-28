pila segment stack
    dw 100 dup(0)
pila ends

datos segment
    cadena db 'Ivan Mendoza'
    largo  dw 12
    fil    dw 12
    col    dw 34
    atrib  db 0Fh  ; Carácter blanco intenso, fondo negro, sin parpadeo
    sub_atrib db 81h ; Subrayado azul con parpadeo
    sub_char db 5Fh  ; Carácter '_' para el subrayado
datos ends

codigo segment
program proc far
    assume ss:pila, ds:datos, cs:codigo
    push ds
    xor ax, ax
    push ax
    mov ax, datos
    mov ds, ax

    mov ax, 0B800h
    mov es, ax

    ; Limpiar la pantalla (80x25)
    mov cx, 2000        ; 80x25 = 2000 posiciones
    mov di, 0
    mov ax, 0720h       ; Espacio (0x20) con atributo 0x07
    rep stosw

    ; Escribir "Ivan Mendoza" en la fila 12
    mov bx, fil         ; Fila 12
    mov ax, 160         ; 80 * 2 bytes por fila
    mul bx              ; AX = fila * 160
    mov di, ax          ; DI = desplazamiento para la fila
    mov bx, col         ; Columna inicial (34)
    mov cx, largo       ; Longitud de la cadena (12)
    lea si, cadena

escribir_cadena:
    mov al, [si]        ; Carga el carácter
    mov es:[di+bx], al  ; Escribe el carácter
    mov al, atrib       ; Carga el atributo (0x0F)
    mov es:[di+bx+1], al ; Escribe el atributo
    add bx, 2           ; Avanza a la siguiente posición
    inc si              ; Avanza al siguiente carácter
    loop escribir_cadena

    ; Bucle para el parpadeo del subrayado
parpadeo:
    ; Mostrar el subrayado en la fila 13
    mov bx, 13          ; Fila 13
    mov ax, 160
    mul bx              ; AX = fila * 160
    mov di, ax          ; DI = desplazamiento para la fila 13
    mov bx, col         ; Columna inicial (34)
    mov cx, largo       ; Longitud de la cadena (12)

mostrar_subrayado:
    mov al, sub_char    ; Carácter '_' (0x5F)
    mov es:[di+bx], al  ; Escribe el subrayado
    mov al, sub_atrib   ; Atributo (0x81, azul con parpadeo)
    mov es:[di+bx+1], al ; Escribe el atributo
    add bx, 2           ; Avanza a la siguiente posición
    loop mostrar_subrayado

    ; Retardo de 1 segundo
    call retardo

    ; Ocultar el subrayado
    mov bx, 13
    mov ax, 160
    mul bx
    mov di, ax
    mov bx, col
    mov cx, largo

ocultar_subrayado:
    mov al, 20h         ; Espacio (0x20)
    mov es:[di+bx], al  ; Escribe un espacio
    mov al, 00h         ; Atributo (invisible)
    mov es:[di+bx+1], al
    add bx, 2
    loop ocultar_subrayado

    ; Retardo de 1 segundo
    call retardo

    jmp parpadeo        ; Repetir el parpadeo

program endp

; Subrutina de retardo (~1 segundo)
retardo proc
    push cx
    push dx
    mov cx, 0Fh         ; Ajustar estos valores según el sistema
    mov dx, 4240h       ; Aproximadamente 1 segundo en un 8086 a 4.77 MHz
retardo_loop:
    nop
    loop retardo_loop
    pop dx
    pop cx
    ret
retardo endp

codigo ends
end program