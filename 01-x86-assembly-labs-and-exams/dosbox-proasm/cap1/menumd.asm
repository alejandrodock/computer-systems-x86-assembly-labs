page    65,132
title   TITULO DEL inicio
;---------------------------Segmento de pila-----------------------
pila    segment para stack 'stack'
    dw      32 dup(?)
pila    ends

;---------------------------Segmento de datos----------------------
datos   segment para 'data'
menu    db  "Archivo        $Editar         $Ver            $"
    db  "Correr         $Punto de parada$"
poMen   db  0,8,15,19,26
datos   ends

;---------------------------Segmento de código---------------------
codigo  segment para 'code'
inicio  proc    far
    assume  ss:pila, ds:datos, cs:codigo, es:datos
    push    ds
    xor     ax, ax
    push    ax
    mov     ax, datos
    mov     ds, ax
    mov     es, ax       ; Configurar ES para potencial uso futuro

    ; Borrar pantalla
    mov     ax, 0600h    ; AH=06 (scroll), AL=0 (pantalla completa)
    mov     bh, 07h      ; Atributo (fondo negro, texto blanco)
    xor     cx, cx       ; CH=0, CL=0 (esquina superior izquierda)
    mov     dx, 184Fh    ; DH=24, DL=79 (esquina inferior derecha)
    int     10h

    ; Configurar bucle para mostrar el menú
    mov     cx, 5
    lea     si, menu
    lea     bx, poMen
    mov     dh, 0        ; Fila inicial (0)

bucle_menu:
    mov     dl, [bx]     ; Columna desde poMen
    ; Posicionar cursor (función 02h de INT 10h)
    mov     ah, 02h
    xor     bh, bh       ; Página 0
    int     10h

    ; Escribir cadena (función 09h de INT 21h)
    mov     dx, si
    mov     ah, 09h
    int     21h

    ; Avanzar SI a la siguiente cadena (16 bytes)
    add     si, 16
    inc     bx           ; Siguiente posición en poMen
    loop    bucle_menu

    ret
inicio  endp

codigo  ends
    end     inicio