;-------------------------------------
;--      Sistema de Suma y Display   --
; NONBRE: IVAN ALEJANDRO MENDOZA MENDOZA
;-------------------------------------
            page 65,132
title       Suma de números y display en 7 segmentos

;----------------------------------------------------------
pila    segment para stack 'stack'
        dw      100 dup(?)
pila    ends
;----------------------------------------------------------
datos   segment para 'data'
suma    dw      0                       ; Suma acumulada
numero  dw      0                       ; Número leído
tabla_seg db 3Fh, 06h, 5Bh, 4Fh, 66h, 6Dh, 7Dh, 07h, 7Fh, 6Fh  ; Tabla 0-9 (7 segmentos, ánodo común)
datos   ends
;------------------------------------------------------------------
codigo  segment para 'code'
program proc far
        assume  ss:pila, ds:datos, cs:codigo, es:datos
        push    ds
        sub     ax, ax
        push    ax
        mov     ax, datos
        mov     es, ax
        mov     ds, ax

        ; Configurar PPI 8255: PA salida, PB entrada, PC salida (Modo 0)
        mov     dx, 303h
        mov     al, 82h                 ; 10000010b
        out     dx, al

        mov     suma, 0                 ; Inicializar suma

ciclo:
        call    leer_numero
        cmp     numero, -1
        je      fin
        mov     ax, numero
        add     suma, ax                ; Sumar número a suma
        call    mostrar_resultado
        jmp     ciclo

fin:
        retf                            ; Fin de programa
program endp
;------------------------------------------------------------------
; Leer número de 2 dígitos desde PB
;------------------------------------------------------------------
leer_numero proc
        mov     numero, 0
        ; Leer primer dígito
        mov     dx, 301h                ; Puerto PB
        in      al, dx
        cmp     al, 1Bh                 ; ESC para salir
        je      salir_leer
        cmp     al, 30h
        jb      fin_leer
        cmp     al, 39h
        ja      fin_leer
        sub     al, 30h                 ; Convertir a decimal
        mov     bl, 10
        mul     bl                      ; Multiplicar por 10
        mov     numero, ax
        ; Leer segundo dígito
        in      al, dx
        cmp     al, 30h
        jb      fin_leer
        cmp     al, 39h
        ja      fin_leer
        sub     al, 30h
        mov     ah, 0
        add     numero, ax
        jmp     fin_leer
salir_leer:
        mov     numero, -1
fin_leer:
        ret
leer_numero endp
;------------------------------------------------------------------
; Mostrar resultado en 4 displays
;------------------------------------------------------------------
mostrar_resultado proc
        ; Extraer dígitos de suma
        mov     ax, suma
        mov     dx, 0
        mov     bx, 1000
        div     bx                      ; d1 = suma / 1000 (millares)
        mov     bx, dx
        mov     dl, al                  ; Guardar d1
        mov     ax, bx
        mov     dx, 0
        mov     bx, 100
        div     bx                      ; d2 = resto / 100 (centenas)
        mov     bx, dx
        mov     dh, al                  ; Guardar d2
        mov     ax, bx
        mov     dx, 0
        mov     bx, 10
        div     bx                      ; d3 = resto / 10 (decenas), d4 = resto % 10 (unidades)
        mov     cl, al                  ; d3
        mov     ch, dl                  ; d4

mostrar_ciclo:
        ; Display 1 (millares)
        mov     dx, 302h
        mov     al, 00000001b
        out     dx, al
        mov     al, dl                  ; d1
        call    mostrar_digito
        ; Display 2 (centenas)
        mov     dx, 302h
        mov     al, 00000010b
        out     dx, al
        mov     al, dh                  ; d2
        call    mostrar_digito
        ; Display 3 (decenas)
        mov     dx, 302h
        mov     al, 00000100b
        out     dx, al
        mov     al, cl                  ; d3
        call    mostrar_digito
        ; Display 4 (unidades)
        mov     dx, 302h
        mov     al, 00001000b
        out     dx, al
        mov     al, ch                  ; d4
        call    mostrar_digito
        jmp     mostrar_ciclo
mostrar_resultado endp
;------------------------------------------------------------------
; Mostrar un dígito en el display
;------------------------------------------------------------------
mostrar_digito proc
        mov     bx, offset tabla_seg
        mov     ah, 0
        add     bx, ax
        mov     al, [bx]                ; Obtener patrón de 7 segmentos
        mov     dx, 300h                ; Puerto PA
        out     dx, al
        call    retardo
        ret
mostrar_digito endp
;------------------------------------------------------------------
; Retardo para multiplexado
;------------------------------------------------------------------
retardo proc
        push    cx
        mov     cx, 1000h
retardo_loop:
        loop    retardo_loop
        pop     cx
        ret
retardo endp
;------------------------------------------------------------------
codigo  ends
        end program