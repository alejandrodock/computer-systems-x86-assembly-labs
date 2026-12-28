;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; EXAMEN FINAL - EJERCICIO 2
; UNIV.: IVAN ALEJANDRO MENDOZA MENDOZA
;-----------------------------------------------------------------

.MODEL SMALL
.STACK 256

;---------------------- SEGMENTOS -------------------------------
pila    segment para stack 'stack'
        dw 256 dup(0)
pila    ends

datos   segment para 'data'
;--- Mensajes e interfaz ---
    mensaje_inicio       db 'SIMULADOR DE PROTOCOLOS IPv4',0Dh,0Ah,0Dh,0Ah,'$'
    msg_total_paquetes   db 'Total paquetes: $'
    msg_protocolo_tcp4   db 'TCP-4 (6): $'
    msg_protocolo_ucl    db 'UCL (7): $'
    msg_protocolo_dsp    db 'DSP (8): $'
    msg_protocolo_telenet db 'Telenet (14): $'
    msg_protocolo_xnet   db 'XNET (15): $'
    msg_protocolo_chaos  db 'Chaos (16): $'
    msg_protocolo_udp    db 'UDP (17): $'
    msg_protocolo_otros  db 'Otros: $'
    msg_fin              db 0Dh,0Ah,'Presione cualquier tecla para salir...$'
    salto_linea          db 0Dh,0Ah,'$'

;--- Contadores ---
    contador_tcp4        dw 0
    contador_ucl         dw 0
    contador_dsp         dw 0
    contador_telenet     dw 0
    contador_xnet        dw 0
    contador_chaos       dw 0
    contador_udp         dw 0
    contador_otros       dw 0
    total_paquetes       dw 100      ; Se simularán 100 paquetes

;--- RNG (LCG) ---
    semilla_rand         dw 0
    const_multiplicador  db 75
    const_incremento     db 74       ; parámetros originales

;--- Buffers varios ---
    cabecera_ipv4        db 20 dup(0)
    buffer_ascii         db '     ','$'
datos   ends

;---------------------- CÓDIGO ----------------------------------
codigo  segment para 'code'
    program proc far
            assume ss:pila,ds:datos,cs:codigo

    ;--- Inicialización de segmentos y pila ---
            mov ax,pila
            mov ss,ax
            mov sp,256*2
            mov ax,datos
            mov ds,ax

    ;--- Presentación ---
            call borrar_pantalla
            lea dx,mensaje_inicio
            call escribir_cadena

    ;--- Iniciar semilla RNG ---
            call inicializar_semilla

    ;--- Bucle principal de simulación ---
            mov cx,total_paquetes     ; CX = nº de iteraciones

    bucle_simulacion:
            push cx
            call generar_numero_aleatorio   ; AL = 0–20
            mov cabecera_ipv4[9],al
            call analizar_paquete
            pop cx
    loop bucle_simulacion

    ;--- Mostrar resultados ---
            call mostrar_resultados

    ;--- Esperar tecla y salir ---
            lea dx,msg_fin
            call escribir_cadena
            mov ah,00h
            int 16h
            mov ah,4Ch
            int 21h
    program endp

    ;================== RUTINAS DE SERVICIO =========================
    borrar_pantalla proc
            mov ah,06h
            mov al,00h
            mov bh,07h
            mov cx,0000h
            mov dx,184Fh
            int 10h
            mov ah,02h
            mov bh,00h
            mov dx,0000h
            int 10h
            ret
    borrar_pantalla endp

    escribir_cadena proc
            mov ah,09h
            int 21h
            ret
    escribir_cadena endp

    inicializar_semilla proc
            mov ah,00h
            int 1Ah           ; DX = ticks => semilla
            mov semilla_rand,dx
            ret
    inicializar_semilla endp

    ;----------------------------------------------------------------
    ;  >>> MODIFICADO <<<
    ;  Genera un número aleatorio de 0 a 20 (decimal)
    ;----------------------------------------------------------------
    generar_numero_aleatorio proc
            ; ------ LCG original (8-bit) ------
            mov ax,semilla_rand
            mov bl,const_multiplicador
            mul bl                  ; AX = AX * 75
            add al,const_incremento ; AL = AL + 74
            mov semilla_rand,ax     ; actualizar semilla

            ; ------ Limitamos el valor a 0..20 ------
            xor ah,ah               ; AX = 00xx  (8-bit valor en AL)
            mov bl,21               ; divisor = 21 (0–20)
            div bl                  ; AL = AX/21,  AH = resto (0–20)
            mov al,ah               ; AL = resto  (nuestro RNG final)

            ret
    generar_numero_aleatorio endp
    ;----------------------------------------------------------------

    ;----------- Análisis, conversión y visualización ---------------
    ; (todo lo demás permanece SIN CAMBIOS)
    ; ...

    analizar_paquete proc
            mov al,cabecera_ipv4[9]
            cmp al,6
            je es_tcp4
            cmp al,7
            je es_ucl
            cmp al,8
            je es_dsp
            cmp al,14
            je es_telenet
            cmp al,15
            je es_xnet
            cmp al,16
            je es_chaos
            cmp al,17
            je es_udp
            inc contador_otros
            jmp analizar_fin

    es_tcp4:     inc contador_tcp4   ; etc.
                jmp analizar_fin
    es_ucl:      inc contador_ucl
                jmp analizar_fin
    es_dsp:      inc contador_dsp
                jmp analizar_fin
    es_telenet:  inc contador_telenet
                jmp analizar_fin
    es_xnet:     inc contador_xnet
                jmp analizar_fin
    es_chaos:    inc contador_chaos
                jmp analizar_fin
    es_udp:      inc contador_udp

    analizar_fin:
            ret
    analizar_paquete endp

        ; Convertir número binario a ASCII (simplificado)
        bin_a_ascii proc
            push bx
            push cx
            push dx
            
            mov bx, offset buffer_ascii + 4  ; Apuntar al final del buffer
            mov byte ptr [bx+1], '$'         ; Terminador
            mov cx, 0                        ; Contador de dígitos
            
            ; Caso especial para 0
            cmp ax, 0
            jne conversion_loop
            mov byte ptr [bx], '0'
            mov byte ptr [bx-1], ' '
            mov byte ptr [bx-2], ' '
            mov byte ptr [bx-3], ' '
            mov byte ptr [bx-4], ' '
            jmp fin_conversion
            
            conversion_loop:
                xor dx, dx
                mov bp, 10
                div bp                       ; AX / 10, resto en DX
                add dl, '0'                  ; Convertir a ASCII
                mov [bx], dl                 ; Guardar dígito
                dec bx                       ; Mover posición
                inc cx                       ; Contar dígito
                cmp ax, 0
                jne conversion_loop
            
            ; Rellenar con espacios
            rellenar_espacios:
                cmp cx, 5
                jae fin_conversion
                mov byte ptr [bx], ' '
                dec bx
                inc cx
                jmp rellenar_espacios
            
            fin_conversion:
            pop dx
            pop cx
            pop bx
            ret
        bin_a_ascii endp

        ; Mostrar resultados con todos los protocolos
        mostrar_resultados proc
            ; Total de paquetes
            lea dx, msg_total_paquetes
            call escribir_cadena
            mov ax, total_paquetes
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; TCP-4 (6)
            lea dx, msg_protocolo_tcp4
            call escribir_cadena
            mov ax, contador_tcp4
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; UCL (7)
            lea dx, msg_protocolo_ucl
            call escribir_cadena
            mov ax, contador_ucl
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; DSP (8)
            lea dx, msg_protocolo_dsp
            call escribir_cadena
            mov ax, contador_dsp
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; Telenet (14)
            lea dx, msg_protocolo_telenet
            call escribir_cadena
            mov ax, contador_telenet
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; XNET (15)
            lea dx, msg_protocolo_xnet
            call escribir_cadena
            mov ax, contador_xnet
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; Chaos (16)
            lea dx, msg_protocolo_chaos
            call escribir_cadena
            mov ax, contador_chaos
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; UDP (17)
            lea dx, msg_protocolo_udp
            call escribir_cadena
            mov ax, contador_udp
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; Otros protocolos
            lea dx, msg_protocolo_otros
            call escribir_cadena
            mov ax, contador_otros
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ret
        mostrar_resultados endp

codigo  ends
        end program