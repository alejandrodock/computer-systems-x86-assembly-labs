;------------------------------------------------------------
; Subnet Tool v2.0  –  ETN-903  –  RFC 950 y RFC 3021
; Probado: MASM 5.00  (masm one;  link one;  one)
;------------------------------------------------------------

.MODEL  SMALL
.STACK  256

;--------------------  SEGMENTO DE DATOS  --------------------
datos  SEGMENT
msgIP      db 'Ingrese la direccion IP (4 octetos).',13,10,'$'
msgOctet   db 'Octeto ',0,': ',0
msgMask    db 'Longitud de mascara (/0-32):',13,10,'$'
msgRFC31   db 13,10,'Prefijo /31: enlace punto-a-punto (RFC 3021)',13,10,'$'
msgHdr     db 13,10,'---  RESULTADOS ---',13,10,'$'
msgNet     db 'Red        : ',0
msgBrd     db 'Broadcast  : ',0
msgHosts   db 'Hosts util : ',0
msgErr     db 13,10,'Entrada invalida.',13,10,'$'

Octets     db 4 dup (?)
MaskLen    db ?
dwNET      dw 0,0
dwBRD      dw 0,0
buf        db 4,0,4 dup (0)
datos  ENDS

;--------------------  PILA  --------------------
pila SEGMENT STACK
dw 256 dup (?)
TopSP LABEL WORD
pila ENDS

;--------------------  CÓDIGO  -------------------
codigo SEGMENT
ASSUME CS:codigo,DS:datos,SS:pila

;----------------  HANDLERS CERCA DEL INICIO ----------------
ErrorFar PROC NEAR
        lea  dx,msgErr
        call Escribe
        jmp  FinProg
ErrorFar ENDP

RFC31Far PROC NEAR
        lea  dx,msgRFC31
        call Escribe
        jmp  FinProg
RFC31Far ENDP

;============================================================
start PROC FAR
        ; ------ inicializar segmentos y SP ------
        mov  ax, datos
        mov  ds, ax
        mov  ax, pila
        mov  ss, ax
        mov  sp, TopSP

;================ 1) LEER LOS 4 OCTETOS =====================
        lea  dx,msgIP
        call Escribe

        mov  si,OFFSET Octets
        mov  cx,4
ReadOctetLoop:
        push cx

        ;  mensaje “Octeto n: ”
        mov  dl,'1'
        mov  al,cl
        neg  al
        add  dl,al
        lea  dx,msgOctet
        call Escribe

        ;  leer y convertir
        lea  dx,buf
        call LeeCadena
        lea  dx,buf
        call Dec2Byte
        jc   OctetBadSHORT      ; si CF=1 → error
OctetOk:
        mov  [si],al
        inc  si
        pop  cx
        loop ReadOctetLoop
        jmp  ReadMask           ; proseguir

OctetBadSHORT:
        pop  cx
        jmp  ErrorFar           ; puente NEAR

;================ 2) LEER /MÁSCARA ==========================
ReadMask:
        lea  dx,msgMask
        call Escribe
        lea  dx,buf
        call LeeCadena
        lea  dx,buf
        call Dec2Byte
        jc   MaskBadSHORT
        cmp  al,32
        ja   MaskBadSHORT
        mov  MaskLen,al
        jmp  BuildIP

MaskBadSHORT:
        jmp  ErrorFar

;================ 3) IP -> DX:AX  ===========================
BuildIP:
        xor ax,ax
        xor dx,dx
        mov si,OFFSET Octets
        mov al,[si]     ; oct4
        mov ah,[si+1]   ; oct3
        mov dl,[si+2]   ; oct2
        mov dh,[si+3]   ; oct1

;================ 4) CONSTRUIR MÁSCARA BX:CX = /n ===========
        mov  cl,MaskLen
        xor  bx,bx
        xor  cx,cx
        cmp  cl,0
        je   MaskReady
        mov  bx,0FFFFh
        mov  cx,0FFFFh
BuildMaskLoop:
        shr  bx,1
        rcr  cx,1
        dec  cl
        jne  BuildMaskLoop
MaskReady:

;================ 5) RED (dwNET) ============================
        push ax
        push dx
        and  ax,cx
        and  dx,bx
        mov  dwNET,ax
        mov  dwNET+2,dx
        pop  dx
        pop  ax

;================ 6) IMPRIMIR RESULTADOS ====================
        lea  dx,msgHdr
        call Escribe
        lea  dx,msgNet
        call Escribe
        mov  dx,dwNET+2
        mov  ax,dwNET
        call PrintIP

;------------  /31  ?  -----------------
        cmp  MaskLen,31
        jne  Not31SHORT
        jmp  RFC31Far
Not31SHORT:

;================ 7) BROADCAST ==============================
        not  cx
        not  bx
        or   ax,cx
        or   dx,bx
        mov  dwBRD,ax
        mov  dwBRD+2,dx
        lea  dx,msgBrd
        call Escribe
        mov  dx,dwBRD+2
        mov  ax,dwBRD
        call PrintIP

;================ 8) HOSTS ÚTILES ===========================
        lea  dx,msgHosts
        call Escribe
        mov  cl,32
        sub  cl,MaskLen
        jz   HostsZero
        mov  ax,1
ShiftLoop:
        shl  ax,1
        dec  cl
        jne  ShiftLoop
        sub  ax,2
        jmp  ShowHosts
HostsZero:
        xor  ax,ax
ShowHosts:
        call PrintWord

;================ 9) SALIDA ================================
FinProg:
        mov  ah,4Ch
        int  21h
start ENDP

;============================================================
;            SUBRUTINAS AUXILIARES
;============================================================

;---- Escribe DX ($-terminated) ------------------------------
Escribe PROC
        push ax
        mov  ah,09h
        int  21h
        pop  ax
        ret
Escribe ENDP

;---- LeeCadena DOS AH=0Ah (DX=buffer) -----------------------
LeeCadena PROC
        push ax
        mov  ah,0Ah
        int  21h
        pop  ax
        ret
LeeCadena ENDP

;---- Dec2Byte: buffer DOS -> AL , CF=1 si error -------------
Dec2Byte PROC
        push bx
        push cx
        push si
        xor  cx,cx
        mov  si,dx
        add  si,2            ; salta longitud y contador
ConvLoop:
        lodsb
        cmp  al,0Dh
        je   ConvDone
        cmp  al,'0'
        jb   ConvBad
        cmp  al,'9'
        ja   ConvBad
        sub  al,'0'
        mov  bl,10
        mul  cl              ; AX = CL*10
        mov  cl,al           ; AL = bajo resultado
        add  cl,ah           ; suma acarreo
        jc   ConvBad
        add  cl,al
        jmp  ConvLoop
ConvDone:
        mov  al,cl
        clc
        jmp  ConvExit
ConvBad:
        stc
ConvExit:
        pop  si
        pop  cx
        pop  bx
        ret
Dec2Byte ENDP

;---- PrintIP   DX:AX -> a.b.c.d -----------------------------
PrintIP PROC
        push ax
        push bx
        push cx
        push dx
        mov  bl,dh
        call PrintByte
        mov  dl,'.'
        call PutChar
        mov  bl,dl
        call PrintByte
        mov  dl,'.'
        call PutChar
        mov  bl,ah
        call PrintByte
        mov  dl,'.'
        call PutChar
        mov  bl,al
        call PrintByte
        call NewLine
        pop  dx cx bx ax
        ret
PrintIP ENDP

;---- PrintByte  BL -> decimal -------------------------------
PrintByte PROC
        push ax
        push cx
        push dx
        xor  cx,cx
        mov  ax,bx
        mov  dl,10
DivLoopB:
        xor  dx,dx
        div  dl
        push dx
        inc  cx
        cmp  ax,0
        jne  DivLoopB
OutLoopB:
        pop  dx
        add  dl,'0'
        call PutChar
        loop OutLoopB
        pop  dx cx ax
        ret
PrintByte ENDP

;---- PrintWord  AX -> decimal -------------------------------
PrintWord PROC
        push bx
        push cx
        push dx
        xor  cx,cx
        mov  bx,10
DivLoopW:
        xor  dx,dx
        div  bx
        push dx
        inc  cx
        cmp  ax,0
        jne  DivLoopW
OutLoopW:
        pop  dx
        add  dl,'0'
        mov  ah,02h
        int  21h
        loop OutLoopW
        call NewLine
        pop  dx cx bx
        ret
PrintWord ENDP

;---- PutChar  DL -> pantalla (AH=02h) -----------------------
PutChar PROC
        push ax
        mov  ah,02h
        int  21h
        pop  ax
        ret
PutChar ENDP

NewLine PROC
        mov  dl,0Dh
        call PutChar
        mov  dl,0Ah
        call PutChar
        ret
NewLine ENDP

codigo ENDS
END start
