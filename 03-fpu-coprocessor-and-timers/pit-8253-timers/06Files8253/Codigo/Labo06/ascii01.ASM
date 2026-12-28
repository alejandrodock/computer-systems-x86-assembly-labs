           page 60,132
title      Crea un archivo
;-----------------------------------------------------
;                     Observaciones
;                     -------------
;-----------------------------------------------------
pila    segment stack
        dw      80 dup(?)
pila    ends
;-----------------------------------------------------
datos   segment para 'data'
REG     equ     32   ;tamano de registro
ruta    db      'c:\proasm\prueba.txt',0
handle  dw      0
DTA     db      'La verdad os hara libres........'
datos   ends
;-----------------------------------------------------
codigo	segment para 'code'
progra	proc    far
	assume  ss:pila,cs:codigo,ds:datos,es:datos
	push    ds
	sub     ax,ax
	push    ax
	mov     ax,datos
	mov     es,ax
	mov     ds,ax
	call	crFile ; Crea archivo
	call	wrRec  ; Escribe registro
	call	clFile ; Cierra archivo
	ret
progra	endp
;--------------------Create file----------------------
;                    -----------
crFile	proc
	mov     ah,3ch
	mov     cx,0
	lea     dx,ruta
	int     21h
	mov     handle,ax
	ret
crFile	endp
;-------------------Write a record--------------------
;                   --------------
wrRec	proc
	mov     ah,40h
	mov     bx,handle
	mov     cx,REG
	lea     dx,DTA  ; Data Transfer Area
	int     21h
	ret
wrRec	endp
;---------------------Close file----------------------
;                     ----------
clFile	proc
	mov     ah,3eh
	mov     bx,handle
	int     21h
	ret
clFile	endp
;-----------------------------------------------------
codigo	ends
	end     progra
