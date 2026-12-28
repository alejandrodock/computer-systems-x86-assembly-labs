.386
.387
; Ejemplo de suma con el coprocesador matematico
;-------------------------------------------------------------------------
pila	segment para stack 'stack'
	dw	30 dup(0)
pila	ends
;-------------------------------------------------------------------------
datos	segment para 'data'

dato1	dd	-3.1415	;precision sencilla
dato2	dd	3.0
suma	dd	0.0
dato3	dd	15	;numeros enteros
dato4	dd	30
suma1	dd	00
datos	ends
;-------------------------------------------------------------------------
codigo	segment para 'code'
program	proc    far
	assume  ss:pila,ds:datos,cs:codigo,es:datos
	push    ds
	sub     ax,ax
	push    ax
	mov     ax,datos
	mov     ds,ax
;                     Operaciones con numeros reales
;                     ------------------------------
	fld     dato1	;carga dato1 en ST
	fld     dato2	;carga dato2 en ST(1)
	fadd            ;suma ST=ST+ST(1)
	fstp    suma	;remueve ST a suma
;                    Operaciones con numeros enteros
;                    -------------------------------
	fild    dato3
	fiadd   dato4
	fst     suma1
	ret
program	endp
;-------------------------------------------------------------------------
codigo	ends
	end		program

