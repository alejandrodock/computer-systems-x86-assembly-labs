           page 60,132
title      ARCHIVO Crea archivo en disco
;----------------------------------------------------------
;                     Observaciones
;                     -------------
;----------------------------------------------------------
pila    segment stack
        dw      80 dup(?)
pila    ends
;----------------------------------------------------------
datos   segment para 'data'
reclen  equ     32
namepar label   byte
maxnlen db      reclen
actnlen db      ?
DTA db      reclen dup(' '),'$

fcbrec  label   byte
fcbdriv db      00
fcbname db      'prueba  '
fcbext  db      'jas'
fcbblk  dw      0000	; Current block number
fcbrcsz dw      ?	; Logic record size
fcbflsz dd      ?	; File size
        dw      ?	; Creation date
        dt      ?	; Reserved DOS
fcbsqrc db      00	; Current record number
        dd      ?	; Relative number of record
opnmsg  db      'No hay espacio en disco','$'
prompt  db      'Registro: $'
wrtmsg  db      'No pude registrar en disco','$'
datos   ends
;----------------------------------------------------------
codigo  segment para 'code'
program proc    far
        assume  ss:pila,cs:codigo,ds:datos,es:datos
        push    ds
        sub     ax,ax
        push    ax
        mov     ax,datos
        mov     es,ax
        mov     ds,ax

        call    bopan
        call    creFile    ;Crea file en disco
        call    putDTA     ;Crea DTA
otro:
	call    oneReg     ;Escribe un Registro en FILE
	cmp     actnlen,00 ;Cuando ACTLEN=0
	jne     otro
	call    cieFile    ;cierra el archivo
	ret
program	endp
;-----------------------------------------------------
;Despliega un prompt, lee un registro de teclado
;escribe un registro en disco y borra el DTA
oneReg  proc
        mov     dx,0000	        ;Depliega
        call    pocur           ;mensaje
        mov     ah,09           ;en
        lea     dx,prompt       ;pos 0000
        int     21h

	mov     ah,0ah          ;Entrada de teclado
	lea     dx,namepar      ;mediante bufer
	int     21h
	cmp     actnlen,00      ;Si no se introduce
	jne     one01           ;cadena termina
	ret
one01:
	mov     bh,00           ;Si hay cadena
	mov     bl,actnlen      ;Escribe un registro
	mov     DTA[bx],20h ;
	call    eReg            ;del tamano ACTLEN

	cld
	lea     di,DTA          ;Borra
	mov     cx,reclen/2     ;el campo
	mov     ax,2020h        ;introducido
	rep stosw
	call    bopan           ;Borra PROMPT
	ret
oneReg	endp
;------------------Crea Archivo-----------------------
;                  ------------
creFile proc
        mov     ah,16h          ;Crea archivo
        lea     dx,fcbrec       ;especificado
        int     21h             ;en el FCB
        cmp     al,00h          ;si AL=00 hay espacio
        je      c01
        lea     dx,opnmsg       ;si AL=FFh no hay espacio
        call    Escribe         ;en disco
c01:
        ret
creFile endp
;-----------Area de transferencia de disco------------
;           ------------------------------
putDTA  proc
        mov     fcbrcsz,reclen  ;Tamano de registro
        lea     dx,DTA          ;Asignacion de
        mov     ah,1ah          ;DTA
        int     21h
        ret
putDTA endp
;-----------Escribe un registro en disco--------------
;           ----------------------------
eReg    proc
        mov     ah,15h
        lea     dx,fcbrec
        int     21h
        cmp     al,00
        jz      e01
        lea     dx,wrtmsg
        call    Escribe
        mov     actnlen,00
e01:
        ret
eReg    endp
;--------------Cierra archivo de disco----------------
;              -----------------------
cieFile proc
        mov     ah,10h
        lea     dx,fcbrec
        int     21h
        ret
cieFile endp
;--------------------Escribe texto--------------------
;                    -------------
Escribe proc
        mov     ah,09
        int     21h
        ret
Escribe endp
;--------------------Borra pantalla-------------------
;                    --------------
bopan   proc
        mov     cx,0000
        mov     dx,184fh
        mov     bh,07
        mov     ax,0600h
        int     10h
        ret
bopan   endp
;---------------------Pone el cursor------------------
;                     --------------
pocur   proc
        mov     bh,00
        mov     ah,02
        int     10h
        ret
pocur   endp
;-----------------------------------------------------
codigo  ends
        end     program