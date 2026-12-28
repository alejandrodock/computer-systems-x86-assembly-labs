;-----------------------------------------------------------------
; Segmento de pila
;-----------------------------------------------------------------
pila    segment stack
        dw 100 dup(0)
pila    ends

;-----------------------------------------------------------------
; Segmento de datos
;-----------------------------------------------------------------
datos   segment
    carA    db 38h,38h,28h,6ch,6ch,6ch,44h,44h,0FEh,0FEh,0C6h,0C6h  ; Patrón de 12x8 bits
    fil     dw 10                      ; Fila inicial centrada (10 de 24)
    col     dw 36                      ; Columna inicial centrada: (80-8)/2 = 36
    atrib   db 9Fh                     ; Atributo: Parpadeo + fondo azul + texto blanco brillante (10011111b)
datos   ends

;-----------------------------------------------------------------
; Segmento de código
;-----------------------------------------------------------------
codigo  segment
    assume cs:codigo, ds:datos, ss:pila

;-----------------------------------------------------------------
; Programa principal
;-----------------------------------------------------------------
program proc far
    ; Configurar segmentos
    push ds
    xor ax, ax
    push ax
    mov ax, datos
    mov ds, ax

    ; Inicializar memoria de video
    mov ax, 0B800h       ; Corrección A2052: Usar registro intermedio
    mov es, ax

    ; Limpiar pantalla con fondo azul parpadeante
    mov cx, 2000         ; 80x25 caracteres
    xor di, di
    mov ax, 9F20h        ; Espacio (20h) + atributo 9Fh
    rep stosw

    ; Configurar registros para bucles
    lea si, carA         ; SI = dirección de carA
    mov cx, 12           ; 12 filas en carA

bucle_filas:
    mov dx, [si]         ; DX = byte actual de carA (8 bits)
    mov bx, 8            ; BX = contador de bits por fila

    ; Calcular dirección de memoria
    mov ax, 160
    mul fil              ; AX = fila * 160
    mov di, col          ; Cargar columna en DI
    shl di, 1            ; DI = columna * 2
    add di, ax           ; DI = posición final

bucle_bits:
    shl dx, 1            ; Desplazar bit al carry
    jnc siguiente_bit    ; Saltar si el bit es 0

    ; Escribir carácter y atributo (Corrección A2052)
    mov byte ptr es:[di], 'o'      ; Carácter 'o'
    mov al, atrib                  ; Cargar atributo en AL
    mov byte ptr es:[di+1], al     ; Atributo 9Fh

siguiente_bit:           ; Corrección A2006: Etiqueta definida correctamente
    add di, 2            ; Avanzar a la siguiente columna
    dec bx
    jnz bucle_bits       ; Repetir para 8 bits

    ; Siguiente fila
    inc fil              ; Incrementar fila
    inc si               ; Siguiente byte en carA
    loop bucle_filas     ; Repetir para 12 filas

    ; Salir a DOS
    mov ah, 4Ch
    int 21h
program endp

codigo  ends
    end program