;------------------------------------------------------
;UNIV.: ACARAPI QUISPE RODRIGO RONALD
;		PREGUNTA N.- 3
;------------------------------------------------------
;				OBSERVACION
;				-----------
; El siguiente programa realiza el envio de mensajes a traves del
; PPI 8255, y tambien recibe mensajes, si la la cadena recibida es 
; igual a "chau" termina el programa. Maximo se pueden enviar 100
; caracteres.
;------------------------------------------------------
page	60,132
title	TERCERA PREGUNTA SEGUNDO PARCIAL ETN 903
;------------------------------------------------------
pila		segment	stack
			dw		50 dup(' ')
pila		ends
;------------------------------------------------------
datos		segment	para 'data'

mensaje		LABEL	BYTE
long_max	db		100					; Maximo puedes enviar 100 caracteres.
long_actual	db		?
sms_tx		db		100 dup(0)

sms_rx		db		100 dup(0)			; Espacio de memoria para recibir mensaje 

cont		db		0					; contador auxiliar
aux			db		0					; Variable de evaluacion del caracter chau

datos		ends
;-------------------------------------------------------
codigo		segment para 'code'
programa	proc	far
			assume	cs:codigo,ss:pila,ds:datos 
			
			push	ds
			sub		ax,ax
			push	ax
			mov		ax,datos
			mov		ds,ax
			
			mov		dx,0303h		; PA en modo 2
			mov		al,0C0h
			out		dx,al
otro:
			mov		dx,0302h		; Estado de PC
			in 		al,dx
			and		al,0A0h
			cmp		al,00h			
			jne		leer
			call	escribir_PA		; Escribimos mensaje para enviar por PPI 8255
leer:
			cmp		al,20h
			jne		otro
			call	leer_PA			; Leer mensaje recibido a traves del PPI 8255
			cmp		aux,1
			je		salir
			jmp		otro
salir:
			ret
programa	endp
;-------------------------------------------------------------
;			ESCRIBIR UN MENSAJE EN PANTALLA Y ENVIAR POR PPI
;-------------------------------------------------------------
escribir_PA	proc

			mov		ah,0Ah				; El mensaje escrito se lo enviara a traves del PPI
			lea		dx,mensaje			; para que la otra computadora reciba el sms.
			int		21h
			
			mov		al,long_actual		; Primero mandamos la longitud actual.
			mov		dx,0300h
			out		dx,al
			
			mov		cl,long_actual
			lea		si,sms_tx
otro1:
			mov		al,[si]				; Luego el mensaje que se quiere enviar.
			mov		dx,0300h
			out		dx,al
			inc		si
			loop	otro1
			
			ret
escribir_PA	endp
;-------------------------------------------------------------
;	LEER MENSAJE RECIBIDO A TRAVES DEL PPI Y MOSTRAR EN PANTALLA
;-------------------------------------------------------------
leer_PA		proc

			mov		dx,0300h			; Leer primer dato enviado
			in		al,dx
			mov		cont,al				; Guardarlo en un contador (variable)
			mov		cl,cont
			lea		si,sms_rx			; Inicializar puntero para guardar mensaje recibido
otro2:
			mov		dx,0300h			; Recibir mensaje
			in		al,dx
			mov		al,[si]
			inc		si
			loop	otro2
			mov		al,24h
			mov		[si],al
			
			mov		ah,09h				; Mostrar en pantalla
			lea		dx,sms_rx
			int		21h
			
			mov		al,cont				; Evaluar el mensaje recibido
			cmp		al,4
			jne		salir1
			lea		si,sms_rx			; ¿Es igual a la cadena chau?
			mov		al,[si]
			cmp		al,63h				; compara caracter "c"
			jne		salir1
			inc		si
			mov		al,[si]
			cmp		al,68h				; compara caracter "h"
			jne		salir1
			inc		si
			mov		al,[si]
			cmp		al,61h				; compara caracter "a"
			jne		salir1
			inc		si
			mov		al,[si]
			cmp		al,75h				; compara caracter "u"
			jne		salir1
			mov		al,1
			mov		aux,al				; si es igual entonces mandamos una variable auxiliar como bandera
salir1:
			ret
leer_PA		endp
;-------------------------------------------------------------
codigo		ends
			end		programa