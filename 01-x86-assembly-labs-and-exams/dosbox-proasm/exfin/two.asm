;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; EXAMEN FINAL - Determinación de Protocolo IPv4 y Estadísticas
; UNIV.: [Tu Nombre Completo]
;-----------------------------------------------------------------

.MODEL SMALL
.STACK 256

pila    segment para stack 'stack'
        dw 256 dup(0)
pila    ends

datos   segment para 'data'
    ; Mensajes para la interfaz de usuario
    mensaje_inicio       db 'SIMULADOR DE PROTOCOLOS IPv4',0Dh,0Ah,0Dh,0Ah,'$'
    msg_total_paquetes   db 'Total paquetes: $'
    msg_protocolo_icmp   db 'ICMP (1): $'
    msg_protocolo_tcp    db 'TCP (6): $'
    msg_protocolo_udp    db 'UDP (17): $'
    msg_protocolo_otros  db 'Otros: $'
    msg_fin              db 0Dh,0Ah,'Presione cualquier tecla para salir...$'
    salto_linea          db 0Dh,0Ah,'$'
    
    ; Contadores para los protocolos
    contador_icmp        dw 0
    contador_tcp         dw 0
    contador_udp         dw 0
    contador_otros       dw 0
    total_paquetes       dw 1000  ; Simular 1000 paquetes
    
    ; Variables para el generador de números aleatorios
    semilla_rand         dw 0
    const_multiplicador  db 75
    const_incremento     db 74
    
    ; Buffer para simular la cabecera IPv4 (20 bytes mínimo)
    cabecera_ipv4        db 20 dup(0)
    
    ; Buffer para conversión de números
    buffer_ascii         db '     ','$'
datos   ends

codigo  segment para 'code'
        program proc far
            assume ss:pila,ds:datos,cs:codigo
            
            ; Configuración inicial
            mov ax, pila
            mov ss, ax
            mov sp, 256 * 2
            mov ax, datos
            mov ds, ax
            
            ; Borrar pantalla y mostrar título
            call borrar_pantalla
            lea dx, mensaje_inicio
            call escribir_cadena
            
            ; Inicializar semilla aleatoria
            call inicializar_semilla
            
            ; Bucle principal de simulación
            mov cx, total_paquetes
            
            bucle_simulacion:
                push cx                         ; Guardar contador
                call generar_numero_aleatorio   ; Generar número aleatorio en AL
                mov cabecera_ipv4[9], al       ; Colocar en offset correcto (byte 9)
                call analizar_paquete          ; Analizar y contar protocolo
                pop cx                         ; Restaurar contador
            loop bucle_simulacion
            
            ; Mostrar resultados
            call mostrar_resultados
            
            ; Esperar tecla y terminar
            lea dx, msg_fin
            call escribir_cadena
            mov ah, 00h        ; Función para leer tecla con eco
            int 16h            ; Interrupción de teclado BIOS
            
            mov ah, 4Ch
            int 21h
        program endp

        ; Borrar pantalla
        borrar_pantalla proc
            mov ah, 06h
            mov al, 00h
            mov bh, 07h
            mov cx, 0000h
            mov dx, 184Fh
            int 10h
            
            ; Posicionar cursor en esquina superior izquierda
            mov ah, 02h
            mov bh, 00h
            mov dx, 0000h
            int 10h
            ret
        borrar_pantalla endp

        ; Escribir cadena
        escribir_cadena proc
            mov ah, 09h
            int 21h
            ret
        escribir_cadena endp

        ; Inicializar semilla
        inicializar_semilla proc
            mov ah, 00h
            int 1ah
            mov semilla_rand, dx
            ret
        inicializar_semilla endp

        ; Generar número aleatorio mejorado
        generar_numero_aleatorio proc
            mov ax, semilla_rand
            mov bl, const_multiplicador
            mul bl                     ; AX = AX * BL
            add al, const_incremento   ; AL = AL + incremento
            mov semilla_rand, ax       ; Actualizar semilla
            ; AL ahora contiene el número aleatorio de 8 bits
            ret
        generar_numero_aleatorio endp

        ; Analizar paquete
        analizar_paquete proc
            mov al, cabecera_ipv4[9]   ; Leer protocolo del offset correcto
            
            cmp al, 1
            je es_icmp
            
            cmp al, 6
            je es_tcp
            
            cmp al, 17
            je es_udp
            
            ; Protocolo desconocido
            inc contador_otros
            jmp analizar_fin
            
            es_icmp:
                inc contador_icmp
                jmp analizar_fin
            
            es_tcp:
                inc contador_tcp
                jmp analizar_fin
            
            es_udp:
                inc contador_udp
            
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

        ; Mostrar resultados con formato mejorado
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
            
            ; ICMP
            lea dx, msg_protocolo_icmp
            call escribir_cadena
            mov ax, contador_icmp
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; TCP
            lea dx, msg_protocolo_tcp
            call escribir_cadena
            mov ax, contador_tcp
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; UDP
            lea dx, msg_protocolo_udp
            call escribir_cadena
            mov ax, contador_udp
            call bin_a_ascii
            lea dx, buffer_ascii
            call escribir_cadena
            lea dx, salto_linea
            call escribir_cadena
            
            ; Otros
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