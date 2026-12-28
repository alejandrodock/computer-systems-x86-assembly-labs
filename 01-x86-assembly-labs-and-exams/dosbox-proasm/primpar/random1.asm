page 60,132
title Generador de Numeros Aleatorios
;----------------------------------------------------------
pilaseg    segment stack
           dw      32 dup('la')  ; Segmento de pila
pilaseg    ends
;----------------------------------------------------------
datoseg    segment
titulo     db     'GENERADOR DE NUMEROS ALEATORIOS','$'
mensaje    db     'Presione cualquier tecla para detener y mostrar el numero final...','$'
msg_num    db     'Numero aleatorio: ','$'
numero     db     '  ','$'     ; Espacio para mostrar el número (0-10)
contador   dw     0            ; Contador para generar el número aleatorio
datoseg    ends
;----------------------------------------------------------
codiseg    segment
inicio     proc    far
           assume  cs:codiseg,ss:pilaseg,ds:datoseg
           push    ds
           xor     ax,ax
           push    ax
           mov     ax,datoseg
           mov     ds,ax

           ; Limpiar la pantalla
           mov     ax,0600h
           mov     cx,0000
           mov     dx,184fh
           mov     bh,07h      ; Atributo blanco sobre negro
           int     10h

           ; Mostrar título
           mov     dx,0216h    ; Fila 2, columna 22 (centrado)
           call    pocur
           lea     dx,titulo
           call    esCadena

           ; Mostrar mensaje
           mov     dx,0408h    ; Fila 4, columna 8
           call    pocur
           lea     dx,mensaje
           call    esCadena

generar:
           ; Generar número aleatorio (0-10)
           inc     contador    ; Incrementar contador
           mov     ax,contador
           mov     bx,11       ; Dividir entre 11 para rango 0-10
           xor     dx,dx       ; Limpiar dx para la división
           div     bx          ; AX / 11, resto en DX (0-10)
           mov     ax,dx       ; Mover el resto a AX (número aleatorio)

           ; Convertir el número a carácter ASCII
           cmp     ax,10       ; Si es 10, ajustar manualmente
           jne     no_es_10
           mov     word ptr [numero],'01' ; Mostrar "10"
           jmp     mostrar

no_es_10:
           add     al,'0'      ; Convertir a ASCII (0-9)
           mov     [numero],al ; Guardar el dígito
           mov     [numero+1],' ' ; Limpiar el segundo carácter

mostrar:
           ; Mostrar "Numero aleatorio: " y el número en posición fija
           mov     dx,0618h    ; Fila 6, columna 24
           call    pocur
           lea     dx,msg_num
           call    esCadena
           lea     dx,numero
           call    esCadena

           ; Retardo para que el cambio sea visible
           mov     cx,0ffffh   ; Ajustar este valor para controlar la velocidad
retardo:
           loop    retardo

           ; Verificar si se presionó una tecla (lógica de SEFORO.ASM)
           mov     ah,0bh      ; Servicio para verificar tecla en el búfer
           int     21h
           cmp     al,0ffh     ; Si hay tecla, AL = 0FFh
           je      mostrar_final ; Salir del bucle y mostrar el número final
           jmp     generar     ; Si no hay tecla, seguir generando

mostrar_final:
           ; Limpiar la pantalla
           mov     ax,0600h
           mov     cx,0000
           mov     dx,184fh
           mov     bh,07h
           int     10h

           ; Mostrar "Numero aleatorio: " en el centro
           mov     dx,0C26h    ; Fila 12, columna 38 (centrado en 80x25)
           call    pocur
           lea     dx,msg_num
           call    esCadena

           ; Mostrar el número
           lea     dx,numero
           call    esCadena

           ; Esperar tecla para salir
           mov     ah,07h      ; Leer tecla sin eco
           int     21h

           ; Limpiar pantalla y salir
           mov     ax,0600h
           mov     cx,0000
           mov     dx,184fh
           mov     bh,07h
           int     10h
           mov     ax,4C00h    ; Terminar programa
           int     21h

inicio     endp
;----------------------------------------------------------
pocur      proc
           mov     ah,02h
           mov     bh,00h
           int     10h         ; Mover cursor a la posición en DX
           ret
pocur      endp
;----------------------------------------------------------
esCadena   proc
           mov     ah,09h
           int     21h         ; Mostrar cadena en pantalla
           ret
esCadena   endp
;----------------------------------------------------------
codiseg    ends
           end     inicio