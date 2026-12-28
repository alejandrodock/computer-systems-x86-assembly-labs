;-----------------------------------------------------------------
; UNIVERSIDAD MAYOR DE SAN ANDRÉS
; FACULTAD DE INGENIERÍA
; INGENIERÍA ELECTRÓNICA
; SISTEMAS DE COMPUTACIÓN - ETN 903
; EXAMEN FINAL - Reconstrucción de Paquetes IP Fragmentados
; UNIV.: [Tu Nombre Completo Aquí]
;-----------------------------------------------------------------

.MODEL SMALL
.STACK 256

.386 ; Habilita instrucciones de 32 bits para un entorno más moderno, aunque las operaciones son principalmente de 16 bits.
;.387 ; No es estrictamente necesario para este problema, ya que no se utiliza el coprocesador matemático.

;            Segmento de pila
;-----------------------------------------------------------------
pila    segment para stack 'stack'
dw 256 dup(0)       ; Espacio para la pila (256 * 2 bytes = 512 bytes)
pila    ends

;            Segmento de datos
;-----------------------------------------------------------------
datos segment para 'data'
; Definición de la estructura de un fragmento simulado
Fragmento STRUC
    ID_Fragmento      dw ?    ; Offset 0: Identificación del paquete
    Offset_Fragmento  dw ?    ; Offset 2: Desplazamiento en unidades de 8 bytes
    MF_Bandera        db ?    ; Offset 4: Bandera MF (0=último, 1=continúa)
    Longitud_Datos    dw ?    ; Offset 6: Longitud de los datos (sin cabecera)
    Datos_Fragmento   db 64 dup(?) ; Offset 8: Datos del fragmento (máximo 64 bytes)
Fragmento ENDS

; Array de fragmentos simulados (4 elementos)
FragmentosSimulados Fragmento \
    <0001h, 0, 1, 32, "El Protocolo de Internet (IP) es", 0>, \
    <0001h, 4, 1, 32, " el pilar fundamental para la comu", 0>, \
    <0001h, 8, 0, 31, "nicacion en redes de computadoras.", 0>, \
    <0000h, 0, 0, 0, 0, 0> ; Marcador de fin

; Variables de control de reconstrucción
ID_PaqueteActual        dw 0 ; ID del paquete actual
Longitud_Total_Esperada dw 0 ; Longitud total esperada
Max_Offset_Bytes_Vistos dw 0 ; Mayor offset procesado
Paquete_Ya_Completo     db 0 ; Bandera de finalización

; Buffer para el paquete reconstruido (Max 576 bytes)
MAX_PAQUETE_BYTES       EQU 576
PaqueteReconstruido     db MAX_PAQUETE_BYTES dup(0)

; Mapa de bloques recibidos (cada byte representa 8 bytes)
NUM_BLOQUES             EQU (MAX_PAQUETE_BYTES / 8)
Bloques_Recibidos       db NUM_BLOQUES dup(0)

; Mensajes para la interfaz
msg_titulo              db '--- Reconstruccion de Paquetes IP Fragmentados ---',0Dh,0Ah,'$'
msg_procesando_frag     db 'Procesando fragmento...$'
msg_id                  db '  ID           : ', '$'
msg_offset              db '  Desplazamiento: ', '$'
msg_mf                  db '  MF           : ', '$'
msg_longitud            db '  Longitud Datos : ', '$'
msg_estado_reconstruccion db 'Estado de reconstruccion (X=recibido, .=vacio):$'
msg_progreso            db '  Bytes cubiertos: ', '$'
msg_paquete_completo    db 0Ah,0Dh,'!!! Paquete Reconstruido COMPLETAMENTE !!!',0Ah,0Dh,'$'
msg_paquete_datos       db 'Contenido del Paquete Reconstruido:',0Ah,0Dh,'$'
msg_finalizar           db 0Ah,0Dh,'Presione una tecla para salir.$'
msg_error_memoria       db 0Ah,0Dh,'Error: Fragmento excede el buffer de reconstruccion.',0Ah,0Dh,'$'

; Buffer auxiliar para conversión de números
BufferNumAscii          db 6 dup('$'), '$' ; Para conversiones numéricas

datos ends

;Segmento de código
;-----------------------------------------------------------------
codigo segment para 'code'
program proc far
    assume ss:pila,ds:datos,cs:codigo

    ; Configurar los registros de segmento
    mov ax, datos
    mov ds, ax
    mov es, ax ; ES también apunta a datos para MOVSB/STOSW

    call BorrarPantalla     ; Limpiar la pantalla al inicio
    lea dx, msg_titulo      ; Mostrar título
    call Escribe
    call NuevaLinea

    mov si, offset FragmentosSimulados ; SI apunta al primer fragmento simulado

BuclePrincipal:
    ; Mostrar mensaje de procesamiento
    lea dx, msg_procesando_frag
    call Escribe

    ; Cargar los datos del fragmento actual para verificar si es el marcador de fin
    mov ax, [si].ID_Fragmento
    cmp ax, 0000h               ; Verificar si es el marcador de fin
    je FinSimulacion            ; Si es 0000h, hemos procesado todos los fragmentos simulados

    call ProcesarFragmento      ; Procesar el fragmento actual (SI se pasa implícitamente)

    call MostrarEstadoReconstruccion ; Mostrar el estado actual de la reconstrucción
    call NuevaLinea
    call VerificarCompleto      ; Verificar si el paquete está completo

    cmp Paquete_Ya_Completo, 1
    je PaqueteCompletoProcesado

    ; Mover al siguiente fragmento simulado
    add si, SIZEOF Fragmento
    call EsperarTecla           ; Esperar una tecla para avanzar al siguiente fragmento
    call BorrarSeccionInferior  ; Limpiar la sección de estado para el siguiente fragmento
    jmp BuclePrincipal

PaqueteCompletoProcesado:
    lea dx, msg_paquete_completo ; Mensaje de paquete completo
    call Escribe
    lea dx, msg_paquete_datos    ; Mostrar contenido
    call Escribe
    
    ; Mostrar el contenido del paquete reconstruido como texto ASCII
    mov cx, Longitud_Total_Esperada ; Longitud a mostrar
    mov di, offset PaqueteReconstruido ; Inicio del paquete
    call EscribeBufferComoTexto ; Mostrar como texto ASCII (hasta que encuentre NUL o longitud CX)
    
    call NuevaLinea
    call NuevaLinea
    lea dx, msg_finalizar
    call Escribe
    call EsperarTecla           ; Esperar una última tecla antes de salir

FinSimulacion:
    mov ah, 4Ch                 ; Servicio DOS para terminar el programa
    int 21h

program endp

;-----------------------------------------------------------------
; Rutinas Auxiliares Generales
;-----------------------------------------------------------------
Escribe proc
    mov ah, 09h
    int 21h
    ret
Escribe endp

NuevaLinea proc
    push ax
    push dx
    mov dl, 0Dh
    mov ah, 02h
    int 21h
    mov dl, 0Ah
    int 21h
    pop dx
    pop ax
    ret
NuevaLinea endp

; Convierte un número en AX a una cadena ASCII en BufferNumAscii.
; Entrada: AX = número (hasta 5 dígitos)
; Salida: BufferNumAscii contiene la cadena ASCII terminada en '$'.
ConvertirNumeroAscii proc
    push cx
    push dx
    push bx
    push di
    
    lea di, BufferNumAscii + 5 ; Apunta a la posición antes del '$' final
    mov byte ptr [di], '$'     ; Asegura el terminador '$' al final del buffer total
    dec di                     ; Mueve DI para empezar a escribir dígitos desde la derecha
    
    mov cx, 10                 ; Divisor para la conversión a decimal
    xor bx, bx                 ; Contador de dígitos generados
    
    cmp ax, 0                  ; Maneja el caso especial de número 0
    je CnaCero
    
CnaLoop:
    xor dx, dx                 ; Pone DX a 0 para DIV (operación DX:AX / CX)
    div cx                     ; AX = cociente, DX = resto
    add dl, '0'                ; Convierte el resto (dígito) a su carácter ASCII
    mov [di], dl               ; Guarda el dígito en el buffer
    dec di                     ; Mueve el puntero a la izquierda para el siguiente dígito
    inc bx                     ; Incrementa el contador de dígitos
    cmp ax, 0                  ; Si el cociente es 0, hemos procesado todos los dígitos
    jne CnaLoop
    
    jmp CnaFin

CnaCero:
    mov byte ptr [di], '0'     ; Si el número es 0, guarda '0'
    dec di
    inc bx
    
CnaFin:
    ; Ahora, mueve la cadena de dígitos al inicio de BufferNumAscii y termina con '$'
    inc di ; DI ahora apunta al primer dígito real (más significativo)
    mov si, offset BufferNumAscii
    mov cx, bx ; CX = número de dígitos a mover
    
    .ShiftLoop:
        cmp cx, 0
        je .ShiftDone
        mov al, byte ptr [di]
        mov byte ptr [si], al
        inc si
        inc di
        dec cx
        jmp .ShiftLoop
    .ShiftDone:
    mov byte ptr [si], '$' ; Termina la cadena con '$' para la función Escribe
    
    pop di
    pop bx
    pop dx
    pop cx
    ret
ConvertirNumeroAscii endp

; Borra la pantalla usando int 10h servicio 06h (Scroll window up)
BorrarPantalla proc
    push ax
    push cx
    push dx
    mov ah, 06h ; Servicio 06h: Desplazar ventana hacia arriba
    mov al, 00h ; 00h líneas significa borrar toda la ventana
    mov bh, 07h ; Atributo para las líneas en blanco (blanco sobre negro)
    mov cx, 0000h ; Esquina superior izquierda (fila 0, col 0)
    mov dx, 184Fh ; Esquina inferior derecha (fila 24, col 79)
    int 10h
    pop dx
    pop cx
    pop ax
    ret
BorrarPantalla endp

; Borra una sección inferior de la pantalla para refrescar el estado de reconstrucción
BorrarSeccionInferior proc
    push ax
    push cx
    push dx
    mov ah, 06h ; Servicio 06h: Desplazar ventana hacia arriba
    mov al, 00h ; 00h líneas significa borrar toda la ventana en la región especificada
    mov bh, 07h ; Atributo para las líneas en blanco (blanco sobre negro)
    mov cx, 0700h ; Esquina superior izquierda (fila 7, col 0) - Ajustar según el diseño de interfaz
    mov dx, 184Fh ; Esquina inferior derecha (fila 24, col 79)
    int 10h
    pop dx
    pop cx
    pop ax
    ret
BorrarSeccionInferior endp

; Posiciona el cursor en la fila DH y columna DL (0-basado)
; Entrada: DH = fila, DL = columna
PonerCursor proc
    push bx
    mov bh, 00h ; Página de video 0
    mov ah, 02h ; Servicio 02h: Posicionar el cursor
    int 10h
    pop bx
    ret
PonerCursor endp

; Espera a que el usuario presione una tecla
EsperarTecla proc
    mov ah, 00h ; Servicio 00h de INT 16h para leer una tecla (espera hasta que se presione una)
    int 16h
    ret
EsperarTecla endp

; Escribe el contenido de un buffer en pantalla como texto ASCII.
; Se detiene al encontrar un byte nulo (0) o al alcanzar la longitud CX.
; Entrada: CX = longitud máxima a escribir, DI = offset del buffer.
EscribeBufferComoTexto proc
    push si
    push dx
    push ax

    mov si, di ; SI apunta al inicio del buffer de fuente (PaqueteReconstruido)

    .BucleMostrarTexto:
        cmp cx, 0
        je .FinMostrarTexto ; Si CX llega a 0, hemos escrito la longitud máxima
        
        mov al, [si] ; Cargar un byte
        cmp al, 0    ; Si es NUL (0), asumimos fin de texto (o caracter no imprimible)
        je .FinMostrarTexto
        
        mov dl, al ; Mostrar el caracter
        mov ah, 02h
        int 21h
        
        inc si
        dec cx
        jmp .BucleMostrarTexto
        
    .FinMostrarTexto:
    pop ax
    pop dx
    pop si
    ret
EscribeBufferComoTexto endp

;-----------------------------------------------------------------
; Rutinas Específicas del Problema de Reconstrucción
;-----------------------------------------------------------------

; Procesa un fragmento entrante y lo coloca en el buffer de reconstrucción
; Entrada: SI (al inicio de la rutina) = offset de la estructura Fragmento actual en FragmentosSimulados
ProcesarFragmento proc
    push ax
    push bx
    push cx
    push dx
    push di
    push si ; Guarda SI original que apunta al fragmento actual

    mov bx, si ; BX ahora contiene la dirección base del fragmento actual para acceso fácil.
    
    ; --- Mostrar detalles del fragmento actual ---
    mov dh, 2   ; Fila para mensajes de fragmento
    mov dl, 0
    call PonerCursor
    lea dx, msg_id ; Mostrar ID
    call Escribe
    mov ax, [bx].ID_Fragmento
    call PonerNumeroPantalla ; Muestra el ID numérico
    call NuevaLinea

    mov dh, 3   ; Fila para Offset
    mov dl, 0
    call PonerCursor
    lea dx, msg_offset ; Mostrar Offset
    call Escribe
    mov ax, [bx].Offset_Fragmento
    call PonerNumeroPantalla
    call NuevaLinea

    mov dh, 4   ; Fila para MF
    mov dl, 0
    call PonerCursor
    lea dx, msg_mf ; Mostrar MF
    call Escribe
    mov ah, 02h
    mov dl, [bx].MF_Bandera ; Carga el valor de MF (0 o 1)
    add dl, '0'             ; Convierte a carácter '0' o '1'
    int 21h
    call NuevaLinea

    mov dh, 5   ; Fila para Longitud
    mov dl, 0
    call PonerCursor
    lea dx, msg_longitud ; Mostrar Longitud
    call Escribe
    mov ax, [bx].Longitud_Datos
    mov cx, ax ; Guardar longitud en CX para la copia (MOVSB)
    call PonerNumeroPantalla
    call NuevaLinea
    
    ; --- Lógica de inicialización para un nuevo paquete ---
    cmp ID_PaqueteActual, 0
    je .InicializarNuevoPaquete ; Si ID_PaqueteActual es 0, es el primer paquete que procesamos
    mov ax, [bx].ID_Fragmento
    cmp ax, ID_PaqueteActual
    jne .InicializarNuevoPaquete ; Si el ID del fragmento es diferente, es un nuevo paquete
    jmp .ContinuarProcesamiento

.InicializarNuevoPaquete:
    mov ax, [bx].ID_Fragmento
    mov ID_PaqueteActual, ax    ; Establecer el ID del paquete que estamos reconstruyendo
    
    ; Limpiar el buffer de reconstrucción y los bloques recibidos
    mov di, offset PaqueteReconstruido
    mov cx, MAX_PAQUETE_BYTES / 2 ; Limpiar de a 2 bytes (words) para mayor eficiencia
    xor ax, ax
    rep stosw                   ; Rellenar PaqueteReconstruido con ceros
    
    mov di, offset Bloques_Recibidos
    mov cx, NUM_BLOQUES / 2     ; Limpiar de a 2 bytes (words) los marcadores de bloques
    xor ax, ax
    rep stosw                   ; Rellenar Bloques_Recibidos con ceros
    
    ; Reiniciar variables de estado
    xor ax, ax
    mov Longitud_Total_Esperada, ax
    mov Max_Offset_Bytes_Vistos, ax
    mov Paquete_Ya_Completo, 0

.ContinuarProcesamiento:
    ; Calcular la posición de destino real en el buffer (offset * 8 bytes)
    mov ax, [bx].Offset_Fragmento ; AX = Offset_Fragmento (unidades de 8 bytes)
    shl ax, 3                   ; AX = Offset_Fragmento * 8 (convierte a bytes)
    mov di, ax                  ; DI = desplazamiento de destino dentro de PaqueteReconstruido
    
    ; Verificar si el fragmento excede el tamaño máximo del buffer
    ; (inicio del fragmento + longitud de datos del fragmento)
    mov dx, di                  ; DX = inicio del fragmento en bytes
    add dx, cx                  ; DX = fin del fragmento en bytes (CX contiene Longitud_Datos)
    cmp dx, MAX_PAQUETE_BYTES   ; Comparar con el tamaño total del buffer
    jg .ErrorMemoria            ; Si excede, mostrar error y saltar la copia

    ; Copiar los datos del fragmento al buffer de reconstrucción
    ; DI ya tiene el offset de destino.
    ; SI debe apuntar a los Datos_Fragmento de la estructura actual (usando BX como base)
    mov si, bx ; SI = dirección base de la estructura Fragmento actual
    add si, (offset Fragmento.Datos_Fragmento - offset Fragmento.ID_Fragmento) ; SI apunta al campo Datos_Fragmento
    
    cld                         ; DF = 0, para que SI/DI se incrementen durante la copia (REP MOVSB)
    rep movsb                   ; Copiar CX bytes (Longitud_Datos) de DS:SI a ES:DI
    
    ; Actualizar la longitud máxima de bytes cubiertos en el buffer
    mov ax, [bx].Offset_Fragmento
    shl ax, 3                   ; AX = Offset_Fragmento en bytes
    add ax, [bx].Longitud_Datos ; AX = fin del fragmento en bytes (último byte + 1)
    cmp ax, Max_Offset_Bytes_Vistos
    jle .NoActualizarMaxOffset  ; Si el nuevo fin no es mayor, no actualizar
    mov Max_Offset_Bytes_Vistos, ax
.NoActualizarMaxOffset:

    ; Actualizar Longitud_Total_Esperada si este es el último fragmento (MF=0)
    mov al, [bx].MF_Bandera
    cmp al, 0
    jne .NoEsUltimoFragmento ; Si MF no es 0, no es el último
    
    ; Si es el último fragmento, su desplazamiento + longitud de datos define la longitud total
    mov ax, [bx].Offset_Fragmento
    shl ax, 3
    add ax, [bx].Longitud_Datos
    mov Longitud_Total_Esperada, ax ; La longitud total del paquete original
    ; Aquí no se marca Paquete_Ya_Completo, eso se hace en VerificarCompleto

.NoEsUltimoFragmento:
    ; Marcar los bloques de 8 bytes como recibidos en Bloques_Recibidos
    mov ax, [bx].Offset_Fragmento   ; AX = Offset_Fragmento (inicio del fragmento en unidades de 8 bytes)
    mov dx, [bx].Longitud_Datos     ; DX = Longitud de datos del fragmento
    
    ; Calcular cuántas unidades de 8 bytes cubre este fragmento
    mov cl, 3                       ; Para dividir por 8 (2^3)
    shr dx, cl                      ; DX = Longitud de datos en unidades de 8 bytes completas
    cmp [bx].Longitud_Datos, 0      ; Si la longitud de datos no es 0
    jz .NoHayDatosParaMarcar
    mov al, [bx].Longitud_Datos
    and al, 00000111b               ; Verificar si hay un bloque parcial (resto de la división por 8)
    cmp al, 0
    je .NoHayBloqueParcial
    inc dx                          ; Si hay un resto, significa que también cubre un bloque parcial
.NoHayBloqueParcial:

    add ax, dx                      ; AX = Índice del primer bloque *después* de los cubiertos
    mov bx, [bx].Offset_Fragmento   ; BX = Índice del primer bloque a marcar (Offset_Fragmento)
    
.MarcarBloquesLoop:
    cmp bx, ax
    jge .FinMarcarBloques           ; Si BX >= AX, ya se marcaron todos los bloques de este fragmento
    
    mov byte ptr Bloques_Recibidos[bx], 1 ; Marcar el bloque actual como recibido
    inc bx
    jmp .MarcarBloquesLoop
.FinMarcarBloques:
    jmp .FinProcesarFragmento ; Saltar el error si todo fue bien

.NoHayDatosParaMarcar:
    ; No hacer nada si el fragmento no tiene datos que marcar

.ErrorMemoria:
    lea dx, msg_error_memoria
    call Escribe
    ; En un sistema real, aquí se descartaría el paquete o se generaría una interrupción.
    ; Para la simulación, simplemente mostramos un mensaje y continuamos.

.FinProcesarFragmento:
    pop si ; Restaura el SI original
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ProcesarFragmento endp

; Muestra el estado actual de reconstrucción del paquete en la consola.
MostrarEstadoReconstruccion proc
    push ax
    push bx
    push cx
    push dx
    push di

    ; Posicionar cursor para el título de estado
    mov dh, 8 ; Fila 8 (ajustar según diseño de pantalla)
    mov dl, 0 ; Columna 0
    call PonerCursor
    
    lea dx, msg_estado_reconstruccion
    call Escribe
    call NuevaLinea
    
    ; Posicionar cursor para la barra de progreso visual
    mov dh, 9 ; Fila 9
    mov dl, 0 ; Columna 0
    call PonerCursor

    mov cx, NUM_BLOQUES ; Número total de bloques de 8 bytes
    mov di, offset Bloques_Recibidos ; Puntero a los marcadores de bloques
    
    .LoopMostrarBloques:
        cmp cx, 0
        je .FinMostrarBloques
        
        mov al, [di] ; Cargar el marcador del bloque (0 o 1)
        cmp al, 1
        je .BloqueRecibido
        
        mov dl, '.' ; Si el bloque no ha sido recibido
        jmp .ImprimirCaracterBloque
        
    .BloqueRecibido:
        mov dl, 'X' ; Si el bloque ha sido recibido
        
    .ImprimirCaracterBloque:
        mov ah, 02h ; Servicio para mostrar un caracter
        int 21h
        
        inc di      ; Siguiente marcador de bloque
        loop .LoopMostrarBloques ; Decrementa CX y salta si CX != 0
        
    .FinMostrarBloques:
    
    call NuevaLinea
    lea dx, msg_progreso
    call Escribe

    ; Mostrar bytes cubiertos / longitud total esperada
    mov ax, Max_Offset_Bytes_Vistos ; Muestra hasta dónde se ha escrito
    call PonerNumeroPantalla
    mov dl, '/'
    mov ah, 02h
    int 21h
    
    mov ax, Longitud_Total_Esperada
    call PonerNumeroPantalla
    call NuevaLinea

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
MostrarEstadoReconstruccion endp

; Verifica si el paquete está completo
; Actualiza la variable global Paquete_Ya_Completo (0 = no, 1 = sí)
VerificarCompleto proc
    push ax
    push bx
    push cx
    
    mov Paquete_Ya_Completo, 0 ; Asumir no completo al inicio de la verificación
    
    ; Primero, verificar si la longitud total esperada ya se conoce (es decir, el fragmento MF=0 llegó)
    cmp Longitud_Total_Esperada, 0
    je .FinVerificar ; Si es 0, no está completo aún
    
    ; Calcular el número de bloques de 8 bytes que se esperan para la longitud total
    mov ax, Longitud_Total_Esperada
    mov bx, 8
    div bl ; AX = bloques completos, AH = resto
    cmp ah, 0
    je .LongitudExactaBloques
    inc ax ; Si hay un resto, se necesita un bloque adicional (parcial)
.LongitudExactaBloques:
    mov cx, ax ; CX ahora contiene el número total de bloques esperados
    
    ; Recorrer Bloques_Recibidos para asegurarse de que todos los bloques esperados estén marcados
    mov bx, 0 ; BX = índice para Bloques_Recibidos (desde el inicio)
    
    .LoopVerificarBloques:
        cmp bx, cx
        jge .TodosLosBloquesCompletos ; Si BX es mayor o igual que CX, todos los bloques esperados se revisaron
        
        cmp byte ptr Bloques_Recibidos[bx], 0
        je .FinVerificar ; Si un bloque está en 0, significa que falta, por lo tanto, no completo
        
        inc bx
        jmp .LoopVerificarBloques
        
    .TodosLosBloquesCompletos:
        ; Si hemos llegado hasta aquí, todos los bloques hasta Longitud_Total_Esperada están marcados.
        ; Además, verificar que el Max_Offset_Bytes_Vistos sea al menos la Longitud_Total_Esperada
        ; Esto cubre casos donde todos los bloques están marcados pero la longitud del último fragmento
        ; con MF=0 indica que debería haber más datos que los bloques "completos" cubren.
        cmp Max_Offset_Bytes_Vistos, Longitud_Total_Esperada
        jne .FinVerificar ; Si no coincide, hay inconsistencia, no completo
        
        mov Paquete_Ya_Completo, 1 ; Si todas las verificaciones pasan, el paquete está completo

.FinVerificar:
    pop cx
    pop bx
    pop ax
    ret
VerificarCompleto endp

codigo ends
end program