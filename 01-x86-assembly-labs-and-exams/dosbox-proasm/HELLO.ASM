;=============================================
; HELLO.ASM
; Ejemplo en ensamblador para DOS:
; Muestra un mensaje y luego termina.
;=============================================

.MODEL SMALL
.STACK 100h

.DATA
    msg db "Hola desde MASM y Turbo Debugger!", 0Dh, 0Ah, '$'

.CODE

START:
    ; Inicializar segmento de datos
    mov ax, @DATA
    mov ds, ax

    ; Mostrar el mensaje en pantalla (INT 21h, Función 9)
    mov ah, 9
    mov dx, OFFSET msg
    int 21h

    ; Regresar a DOS (INT 21h, Función 4Ch)
    mov ah, 4Ch
    int 21h

END START
