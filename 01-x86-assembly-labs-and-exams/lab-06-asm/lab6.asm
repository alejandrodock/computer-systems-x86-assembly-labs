        page     60,132
;*********************************************************************************************
; 				    	SEGMENTO DE PILA 
;*********************************************************************************************
pila segment para stack 'stack'
        dw      32 dup(?)
pila ends
;*********************************************************************************************
; 				        SEGMENTO DE DATOS 
;*********************************************************************************************
datos  segment para 'data'
BLANCO     equ   15       ;constantes de colores
NEGRO      equ   0
LILA       equ   05
vian       dw    00        ;video antiguo
;--------------------------------------------------------------------------------------------
xcua       dw    0         ;coordenadas X y Y de la esquina                    
ycua       dw    0         ;superior izquierda
alto       dw    0         ;altura de los 'cuadrados' 
ancho      dw    0         ;ancho de los 'cuadrados'
anchoaux   dw    0         ;variables auxiliares para no alterar
altoaux    dw    0         ;ancho y alto durante el proceso
color      db    0         ;para el color de los cuadrados
color2     db    0         ;para el color de los margenes
;---------------------------------------------------------------------------------------------      
pohora     dw      ?         ;Posicion Hor. del raton
povera     dw      ?         ;Posicion Ver. del raton
esra       dw      ?         ;Estado del raton
;---------------------------------------------------------------------------------------------
initec     equ  25           ;posicion general del todo el dibujo del teclado
ytecl      equ  60           ;initec -> coordenada X, ytecl -> coordenada Y
initec2    equ  initec+11    ;para posicionar las teclas negras
;teclas negras 
postns     dw   initec2,initec2+19*1,initec2+19*3,initec2+19*4,initec2+19*5,initec2+19*7,initec2+19*8,initec2+19*10,initec2+19*11,initec2+19*12
;teclas blancas
postbl     dw   initec,initec+19*1,initec+19*2,initec+19*3,initec+19*4,initec+19*5,initec+19*6,initec+19*7
           dw   initec+19*8,initec+19*9,initec+19*10,initec+19*11,initec+19*12,initec+19*13,initec+19*14
;zona del raton
;               C# D#  F#  G#  A#  C#  D#  F#  G#  A#  C    D   E  F    G   A   B   C   D   E   F   G   A   B  MOUSE TEC SAL
botsup     dw    60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 13, 13, 0  ;limite superior
botinf     dw   120,120,120,120,120,120,120,120,120,120,160,160,160,160,160,160,160,160,160,160,160,160,160,160, 27, 27, 9  ;limite inferior
botizq     dw    72,110,186,224,262,338,376,452,490,528, 50, 86,124,162,200,238,276,314,352,390,428,466,504,542, 20,240, 619 ;limite izquierdo
botder     dw    98,136,212,250,288,366,404,480,518,556, 84,122,160,198,236,274,312,350,388,426,464,502,540,578, 220,440,638 ;limite derecho
;teclado
;               C# D#  F#  G#  A#  C#  D#  F#  G#  A#  C    D   E  F    G   A   B   C   D   E   F   G   A   B
notas      dw   139,156,185,208,233,277,311,370,415,466,131,147,165,175,196,220,247,262,294,330,349,392,440,494 
;teclado
           dw   0
postbl2    dw   initec       ,initec2      ,initec+19*1  ,initec2+19*1 ,initec+19*2  ,initec+19*3 ,initec2+19*3,initec+19*4,initec2+19*4 
           dw   initec+19*5  ,initec2+19*5 ,initec+19*6  ,initec+19*7  ,initec2+19*7 ,initec+19*8 ,initec2+19*8,initec+19*9,initec+19*10 
           dw   initec2+19*10,initec+19*11 ,initec2+19*11,initec+19*12 ,initec2+19*12,initec+19*13
           dw   1
; dimencion teclas 
anchostec  dw   18, 14, 18, 14, 18, 18, 14, 18, 14, 18, 14, 18, 18, 14, 18, 14, 18, 18, 14, 18, 14, 18, 14, 18 ;orden de anchos de teclas para modo teclado
           dw   1
altostec   dw  100, 60,100, 60,100,100, 60,100, 60,100, 60,100,100, 60,100, 60,100,100, 60,100, 60,100, 60,100 ;orden de altos de teclas para modo teclado
           dw  1
colorstec  dw  15 ,  0, 15,  0, 15, 15,  0, 15,  0, 15,  0, 15, 15,  0, 15,  0, 15, 15,  0, 15,  0, 15,  0, 15 ;orden de colores de teclas para modo teclado
           dw  1
;--------------------------------------------------------------------------------------------------------------------------------------
ban        db   0
numbot     equ  27                  ;numero total de botones
ntec       dw   0,'$'               ;numero de la tecla o boton presionada
numtec     dw   0,'$'               ;numero de la tecla o boton presionada (tacla*2 (para punteros es decir offsets))
texmodo1   db   'MOUSE  $' 			;escoger el modo mouse
texmodo2   db   'TECLADO$'          ;escoger el modo teclado
;parlante-----------------------------------------
SpkOld     db   0     ; Estado del parlante
KTick      dw   0
K          dw   0     ;Constante para menejar el retardo
espacio    equ  1
sinesp     db   0
;-------------------------------------------------------------------------------------------------------------
;para el teclado
contcad    db   0     ;contador para ver si se analizo toda la cadena
banleerror db   0     ;bandera de error
banfinlee  db   0     ;bandera de fin de lectura de cadena
contnots   dw   0     ;contador de cuantas notas se encontro en la cadena
errdat     db   'Error de sintaxis$' ;mensaje de error de sintastis
auxsi      dw   0     ;variable auxiliar para guardar valores de SI
auxnota    dw   0     ;variable donde se guardara temporalmente la frecuencia 
auxtim     dw   0     ;variable donde se guardara temporalmente el tiempo para cada nota
sectec     dw 10 dup(0) ;direcciones de memoria equivalente a las teclas para imprimir teclas individuales
secuen     dw 20 dup(0) ;secuencia alternada de nota y tiempo para reproducir, despues de ser analizada;la cadena
;simbolos de sostenida y bemol para la lectura por teclado----------------
notascii   db 'C','D','E','F','G','A','B'   ;secuencia de caracteres para comparar con la cadena, con su
notmem     dw  0 , 4 , 8 , 10, 14, 18, 22   ;su equivalente en offset para direccionar notaord
octascii   db '3','4'          ;secuencia de caracteres para comparar con la cadena, con su
actmem     dw  0 , 24          ;su equivalente en offset para direccionar notaord
timasc     db 'C','N','B','R'  ;'N' tecla negra, 'B' blanca
timmem     dw  7 , 14, 28, 56  ;equivalente en tiempo para controlar el retardo
acciasc    db '#','b'          ;# sostenido y b es bemol
accimem    dw  2,-2            ;
           dw 124
;              C3 C3#  D3 D3#  E3  F3 F3#  G3 G3#  A3 A3#  B3  C4 C4#  D4 D4#  E4  F4 F4#  G4 G4#  A4 A4#  B4   
notaord    dw 131,139,147,156,165,175,185,196,208,220,233,247,262,277,294,311,330,349,370,392,415,440,466,494
;             0  2   4   6   8   10  12  14  16  18  20  22  24  26  28  30  32  34  36  38  40  42  44  46  (offset)
           dw 523
cant       equ  39 
namepar    label byte     ;espacio para ingresar la cadena de caracteres  
maxnlen    db   cant
actnlen    db   ?
cadena     db   cant dup(' '),' ','$'
prompt1    db   ' C D E  F G  A B  C D E  F G A B$'   ;promts
prompt2    db   'MOUSE  $'
prompt3    db   'TECLADO$'
prompt4    db   '"ENTER" para reproducir$'
prompt5    db   'X$'
prompt6    db   'SINTAXSIS: C4Bb o C4N#$';ejemplo para que el usuario sepa como reproducir las notas por teclado
datos      ends
;*********************************************************************************************
; 				       SEGMENTO DE CODIGO 
;*********************************************************************************************
codigo  segment para 'code'
begin   proc    far
        assume  ss:pila,ds:datos,cs:codigo
        push  ds
        sub   ax,ax
        push  ax
        mov   ax,datos
        mov   ds,ax
        mov   es,ax
        cld
        call  omovi       ;Obtiene modo de video
        mov   al,13h      ;Modo 13h 320x200x256
		call  pmovi       ;Poner modo video
        call  dibtec      ;dibujar teclado
        call  IniRaton    ;iniciar raton
        call  ZoDeRaton   ;zona de raton
        call  DeCuRaton   ;desplegar cursor
        call  proceso     ;proceso
        call  OcCuRaton   ;ocultar raton
        mov   al,07       ;Modo texto 80x25    
        call  pmovi       ;restaurar modo texto
        ret
begin   endp
;*********************************************************************************************
; 	          ESCOGER UN MODO DE FUNCIONAMIENTO
;*********************************************************************************************
proceso proc
MOD1:
        call  pyERaton    ;posicion y estado del raton
        call  mouse       ;ver si se presiono en la zona de algun boton
        cmp   ntec,24     ;se presiono 'MOUSE'
        jne   MOD2    	  ;saltar a la siguiente etiqueta 
        call  momou       ;si realizar proceso con el mouse
MOD2:
        cmp   ntec,25     ;se presiono 'TECLADO'?
        jne   MOD3        ;saltar a la siguiente etiqueta
        call  tec         ;si realizar proceso de teclado teclado
MOD3:                   
        cmp   ntec,26     ;se presiono 'x' para salir?
        je    salir       ;salar a la sig etiqueta  
        jmp   MOD1        ;no, volver a repetir proceso
salir:   
        ret
proceso endp
;***********************************************************************
;                      MODO TECLADO
;***********************************************************************
tec   proc
        call  bopan         ;borrar pantalla
        call  dibtec        ;dibujar teclado
        call  dibautom      ;iniciar variables y establecer prompts
        mov   dx,0500h      ;de modo teclado
        call  PoCur         ;llamar a la subrutina poner cursor 
        call  inttec        ;ingresar cadena para el proceso
        cmp   cadena[0],0dh ;si solo se presionó enter salir
        je    norepr        ;brincar a la etiqueta norepr
	    CALL  LIMP			;llamar subrutina LIMP
        call  cancion       ;procesar cadena y reproducir notas
norepr:    
        call  bopan2        ;borrar parte inferior de la pantalla
        call  dibtec        ;dibujar teclado
        ret
tec   endp
;***********************************************************************
;      ANALIZAR CADENA PARA LUEGO REPRODUCIR CANCION
;***********************************************************************
cancion proc
        mov   auxnota,0    ;auxiliar para la nota
        mov   auxtim,0	   ;auxiliar para el tiempo
        mov   sinesp,0	   ;para los espacios
        mov   contcad,39   ;para los caracteres
        mov   banleerror,0 ;banderas
        mov   banfinlee,0
        mov   contnots,0   ;contador de notas
        mov   auxsi,0	   ;registro auxiliar
        mov   si,0         ;iniciar punteros
        mov   bx,0
otracad:  
        call  veresp        ;ver si en la cadena hay un espacio(20h)
        cmp   banfinlee,1   ;se llego al final de la cadena?
        je    finleer       ;entonces saltar para reproducir sonidos
        call  vernot        ;ver que nota esta en la cadena y apuntar siguiente caracter
        cmp   banfinlee,1   ;se llego al final de la cadena?
        je    finleer       ;entonces saltar para reproducir sonidos
        call  octava        ;ver en que octava esta la nota detectada antes
        cmp   banfinlee,1   ;se llego al final de la cadena?
        je    finleer       ;entonces saltar para reproducir sonidos
        call  timenot       ;ver el tiempo de la nota
        cmp   banfinlee,1   ;se llego al final de la cadena?
        je    finleer       ;entonces saltar para reproducir sonidos
        call  acciden       ;ver si es sostenida o bemol
        cmp   banfinlee,1   ;se llego al final de la cadena?
        je    finleer       ;entonces saltar para reproducir sonidos
        cmp   banleerror,1  ;hubo algun error de sintaxis
        je    finvernot1    ;si es el caso saltar y no reproducir sonidos
        call  guarcanc      ;guardar valores de la nota y el tiempo
        jmp   otracad       ;analizar siguiente parte de la cadena
finleer:
        cmp   banleerror,1  ;hubo algun error en la sintaxis?
        je    finvernot1    ;si es el caso saltar y no reproducir sonidos
        call  tocarsec      ;tocar la secuencia almacenada en 'secuen'                           
        jmp   finvernot2    ;finalizar modo teclado
finvernot1:
        mov   dx,0410h      ;si hubo un error mostrar mensaje
        call  PoCur         ;de error de sintaxis
        lea   dx,errdat
        call  Mensaje
finvernot2:
        ret
cancion endp
;*********************************************************************
;      TOCAR SONIDO ALMACENADO
;*********************************************************************
tocarsec proc
        push  si
        push  di
        mov   si,0           ;iniciar punteros y variables
        mov   cx,contnots    ;cantidad de notas detectadas en el analisis de la cadena
        mov   di,0			 ;pone el registro di en 0
tocar:
        call  pinttec         ;pintar tecla de la nota que sonará      
        mov   ax,secuen[di]   ;preparar frecuencia
        mov   bx,secuen[di+2] ;preparar retardo, para el tiempo de nota
        mov   K,bx
        call  tono            ;reproducir nota
        call  despintec       ;limpiar el color de la tecla 
        add   di,4            ;apuntar siguiente conjunto de nota y tiempo 
        add   si,2   		  ;apuntar si siguientes coordenadas de siguiente tecla para pintar
        loop  tocar           ;repetir hasta reproducir todas las notas
tocar2:
        pop   di
        pop   si 
        ret
tocarsec endp
;********************************************************************************
;     SECUENCIA DE NOTA Y TIEMPO PARA LAS NOTAS
;********************************************************************************
guarcanc proc
        push  si
        push  di
        mov   di,auxnota      ;auxnota: offset que se obtiene del analisis de la cadena
        mov   ax,notaord[di]  ;guardar en AX la frecuencia de la nota 
        mov   si,auxsi        ;mover en si la variable auxiliar
        mov   sectec[si],di   ;secuencia de offsets para pintar teclas
        mov   secuen[bx+0],ax ;guardar frecuencia
        mov   ax,auxtim       ;mover en si la variable auxiliar   
        mov   secuen[bx+2],ax ;y guardar tiempo de nota (como par frecuencia-tiempo)
        add   bx,4            ;apuntar siguiente espacio
        inc   contnots        ;incrementar contador de notas
        add   auxsi,2         ;apuntar siguiente espacio de secuencia de offsets
        pop   di
        pop   si
        ret
guarcanc endp
;********************************************************************************
;      VER LA NOTA PARA DESIGNARLE UNA VARIABLE
;********************************************************************************
vernot  proc
        push  di
        push  cx
        mov   di,0
        mov   cx,7
vernot1:
        mov   al,cadena[si]     ;guardar el caracter apuntado por SI en AL
        cmp   al,notascii[di]   ;comparar con cadena de caracteres predeterminados de
        je    vernot2           ;C,D,E,F,G,A,B que determinan la nota que se reproducira
        inc   di                ;si no es igual apuntar al siguiente caracter de la 
        loop  vernot1           ;cadena predeterminada y volver a comparar
        mov   banleerror,1      ;si no es igual a ningun caracter de la cadena predeterminada
        jmp   vernot4           ;poner la banera de error en 1
vernot2:
        shl   di,1             ;si encuentra una igualdad usar su offset y multiplicarlo por 2
        mov   ax,notmem[di]    ;para usarlo para almacenarlo en auxnota y usarlo luego para 
        mov   auxnota,ax       ;direccionar la frecuencia que se usara para armar la secuencia
vernot4:
        dec   contcad          ;contabilizar cadena
        cmp   contcad,0        ;se llego al final de la cadena?
        jne   vernot5          ;si se llego al final de la caden poner
        mov   banfinlee,1      ;la bandera de fin de lectura en 1
vernot5:
        inc   si               ;apuntar siguiente caracter de la cadena
        pop   cx
        pop   di
        ret
vernot  endp
;********************************************************************************
;       VER EN QUE OCTAVA SE ENCUENTRA LA NOTA
;********************************************************************************
octava  proc
        push  di
        push  cx
        mov   di,0
        mov   cx,2
octa1:
        mov   al,cadena[si]    ;guardar el caracter apuntado por SI en AL
        cmp   al,octascii[di]  ;comparar con cadena de caracteres predeterminados de 
        je    octa2            ;'3' O '4' que determinan la octava de la nota
        inc   di               ;si no es igual apuntar al siguiente caracter de la 
        loop  octa1            ;cadena predeterminada y volver a comparar
        mov   banleerror,1     ;si no es igual a ningun caracter de la cadena predeterminada
        jmp   octa3            ;poner la banera de error en 1
octa2:
        shl   di,1             ;si encuentra una igualdad usar su offset y multiplicarlo por 2
        mov   ax,actmem[di]    ;para usarlo para sumar con 0 o con 24 para permanecer o cambiar
        add   auxnota,ax       ;de octava al sumarlo al offset guardado en auxnota
octa3:
        dec   contcad          ;contabilizar cadena
        cmp   contcad,0        ;se llego al final de la cadena?
        jne   octa4            ;si se llego al final de la caden poner
        mov   banfinlee,1      ;la bandera de fin de lectura en 1
octa4:
        inc   si               ;apuntar siguiente caracter de la cadena
        pop   cx
        pop   di
        ret
octava  endp
;************************************************************************
;                       TIEMPO DE LA NOTA
;************************************************************************
timenot proc
        push  di
        push  cx
        mov   di,0
        mov   cx,4
tnot1:
        mov   al,cadena[si]   ;guardar el caracter apuntado por SI en AL
        cmp   al,timasc[di]   ;comparar con cadena de caracteres predeterminados de 
        je    tnot2           ;C,N,B,R que determinan el tiempo
        inc   di              ;si no es igual apuntar al siguiente caracter de la 
        loop  tnot1           ;cadena predeterminada y volver a comparar
        mov   banleerror,1    ;si no es igual a ningun caracter de la cadena predeterminada
        jmp   tnot3           ;poner la banera de error en 1
tnot2:
        shl   di,1            ;si encuentra una igualdad usar su offset y multiplicarlo por 2
        mov   ax,timmem[di]   ;para usarlo para establecer el tiempo y almacenarlo en la variable
        mov   auxtim,ax       ;temporal que lo guardara hasta armar la secuencia de la cancion
tnot3:
        dec   contcad         ;contabilizar cadena
        cmp   contcad,0       ;se llego al final de la cadena?
        jne   tnot4           ;si se llego al final de la caden poner
        mov   banfinlee,1     ;la bandera de fin de lectura en 1
tnot4:
        inc   si              ;apuntar siguiente caracter de la cadena
        pop   cx
        pop   di
        ret
timenot endp
;************************************************************************
;       ANALIZAR ES SOSTENIDA O BEMOL
;************************************************************************
acciden proc
        push  di
        push  cx
        mov   al,cadena[si]  ;analizar caracter apuntado por SI
        cmp   al,20h         ;si es espacio significa que no es sostenida ni bemol
        je    noacci         ;entonces saltar proceso
        mov   di,0
        mov   cx,2
vacci1:
        mov   al,cadena[si]  ;mover a AL el caracter que se analizara
        cmp   al,acciasc[di] ;comparar con cadena de caracteres predeterminados de 
        je    vacci2         ;'#' o 'b',si detecta el simbolo entonces saltar  
        inc   di             ;si detecta el primer simbolo comparar con el siguiente
        loop  vacci1         ;y repetir
        mov   banleerror,1   ;si no detecto ninguno de los 2 simbolos entonces poner la 
        jmp   vacci3         ;bandera de error en 1
vacci2:
        shl   di,1           ;si detecto el simbolo entonces multiplicar por 2 su offset
        mov   ax,accimem[di] ;y usar dicho offset para sumar o restar dependiendo si es un
        add   auxnota,ax     ;sostenido o un bemol (+2,-2 respectivamente) modifica el offset 
vacci3:                      ;almacenado en auxnota
        dec   contcad          ;contabilizar tamaño de cadena
        cmp   contcad,0        ;si se llego al final de la cadena poner en 1 la bandera
        jne   vacci4           ;de fin de lectura
        mov   banfinlee,1
vacci4:
        inc   si             ;apuntar a siguiente caracter
noacci:
        pop   cx
        pop   di
        ret
acciden endp
;*********************************************************************************
;      PROCESO PARA NO ANALIZAR ESPACIOS INGRESADOR POR EL USUARIO
;**********************************************************************************
veresp  proc
leeresp:
        cmp   cadena[si],' '  ;Comparar si el carácter actual es un espacio
        jne   leer1			  ;Si lo es, saltar a la etiqueta leer1
        inc   si			  ;si si, incrementar el puntero al sig caracter
        dec   contcad		  ;decrementar el contador 
        cmp   contcad,0		  ;compara si el contador es igual a cero
        jne   leeresp		  ;si no repite proceso
        mov   banfinlee,1	  ;si si activa la bandera
leer1:
        ret
veresp  endp
;*********************************************************************************
;                    ENTRADA DEL TECLADO
;********************************************************************************8
inttec  proc
        push  dx
        mov   ah,0ah        ;Entrada de teclado mediante bufer
        lea   dx,namepar    ;carga la dir del buffer a dx
        int   21h			;interrupcion para el teclado
        pop   dx			;restaura el dx
        ret
inttec  endp
;*********************************************************************************
;      DESPINTAR TECLAS 
;********************************************************************************8
despintec proc
        push  di
        push  si
        push  cx
        mov   di,sectec[si]   ;guardar en di de memoria de las coordenadas de las teclas
        mov   ax,postbl2[di]  ;posicion de la tecla
        mov   xcua,ax         ;establecer coordenada en X   
        mov   ycua,ytecl      ;coordenada en Y es fija
        mov   ax,altostec[di] ;altura de la tecla
        mov   alto,ax          ;establecer el alto
        mov   ax,anchostec[di] ;ancho de la tecla
        mov   ancho,ax         ;establecer el ancho
        mov   ax,colorstec[di] ;establecer el color
        mov   color,al			;color de la tecla
        call  cuadro           ;llamar a la subrutina 
        mov   cx,10            ;secuencia para redibujar 
        mov   si,0             ;todas las teclas negras
desp1:   
        mov   ax,postns[si]    ;posiciones de postns
        mov   xcua,ax		   ;
        mov   ycua,ytecl
        mov   alto,60
        mov   ancho,14
        mov   color,NEGRO
        call  cuadro
        add   si,2
        loop  desp1
        pop   cx
        pop   si
        pop   di
        ret
despintec endp
;************************************************************************
;       PINTAR TECLAS 
;************************************************************************
pinttec proc
        push  di
        push  si
        push  cx
        mov   di,sectec[si]    ;guardar en DI el offset para los demas parametros
        mov   ax,postbl2[di]
        mov   xcua,ax          ;establecer coordenada en X de tecla que se pintara
        mov   ycua,ytecl       ; coordenada en Y es fija
        mov   ax,altostec[di]  ;
        mov   alto,ax          ;establecer el alto
        mov   ax,anchostec[di]
        mov   ancho,ax         ;establecer el ancho
        mov   color,LILA       ;pintarlas de color LILA
        call  cuadro           ;dibujar tecla roja
        pop   cx
        pop   si
        pop   di
        ret
pinttec endp
;************************************************************************
;       MODO MOUSE
;************************************************************************
momou  proc
        push  dx      
        push  si
        push  bx
        call  bopan          ;borrar pantalla
        call  dibtec         ;dibujar teclado
        mov   sinesp,1       ;no espacios entre sonidos
        mov   ban,0          ;iniciar demas variables
        mov   ntec,0         
        mov   numtec,0
        mov   dx,1800h
        call  PoCur
        lea   dx,texmodo1    ;imprimir el modo
        call  Mensaje
manu1:
        call  pyERaton       ;posicion y estado del raton
        call  mouse          ;ver si se hizo click en alguna zona de boton
        cmp   ban,1          ;se hizo click en alguin boton?
        jne   manu1          ;si no se clickeo un boton saltar 
        cmp   ntec,25        ;se presinó modo teclado
        jne   manu2          
        jmp   finman         ;si se presiono entonces salir de modo NORMAL
manu2:                   
        cmp   ntec,26        ;ver si se presiono salir
        je    finman         ;si se presiono entonces salir
        cmp   ntec,23        ;se presiono alguna boton del teclado?
        ja    manu1          
        mov   si,numtec      ;guardar en SI el offset obtenido del proceso MOUSE
        mov   ax,notas[si]   ;establecer la frecuencia que sonará
        mov   bx,timmem[0]   ;el tiempo es fijo en todo caso
        mov   K,bx        
        call  tono           ;reproducir sonidos
        jmp   manu1          ;continuar evaluando si se presiono una nota
finman:
        mov   sinesp,0       ;restablecer los espacios entre sonidos
        pop   bx
        pop   si
        pop   dx
        ret
momou  endp
;************************************************************************
;     ZONA DEL BOTON
;************************************************************************
mouse   proc
        push  si
        push  cx
        mov   ban,0         ;incializar variables
        mov   ntec,0
        mov   numtec,0
        cmp   esra,1        ;se presiono el boton izquierdo del raton?
        jne   nada          ;si no se hizo, entonces salir
        mov   cx,numbot     ;establecer la cantidad de botones que hay
        mov   si,0          ;iniciar SI
moutec:                     ;SI a medida que incrementar apuntar a los 
                            ;diferentes parametros de cada boton
        mov   ax,pohora      
        cmp   ax,botder[si] ;ver si esta dentro de la zona del boton
        ja    notec         ;cuyos limites estan apuntados
        mov   ax,pohora     ;por el puntero SI
        cmp   ax,botizq[si]    ;limite izquierdo
        jb    notec
        mov   ax,povera     
        cmp   ax,botsup[si]    ;limite superior   
        jb    notec
        mov   ax,povera
        cmp   ax,botinf[si]    ;limite inferior
        ja    notec
        mov   numtec,si     ;si esta dentro de la zona guardar el offset
        mov   ban,1         ;del boton en numtec y poner la bandera en 1
        jmp   nada
notec:
        inc   ntec          ;si no se detecto dentro de la zona entonces
        add   si,2          ;apuntar a nueva zona 
        loop  moutec        ;y repetir proceso
nada:
        pop   cx
        pop   si
        ret
mouse   endp
;************************************************************************
;               DIBUJO DEL PIANO
;************************************************************************
dibtec  proc
        push  cx
        push  si
        push  dx
        call  impprompt      ;imprimir prompts
        mov   cx,14          ;secuencia para imprimir teclas blancas
        mov   si,0
teclasb:
        mov   ax,postbl[si]  ;mover a AX la coordenada en X de la tecla
        mov   xcua,ax        ;que se dibujara
        mov   ycua,ytecl       ;la coordenada en y es constante
        mov   alto,100         ;alto de las teclas blancas
        mov   ancho,18         ;ancho de las teclas blancas
        mov   color,BLANCO     ;establecer color
        call  cuadro           ;dibujar tecla
        add   si,2           ;apuntar a siguiente tecla en memoria
        loop  teclasb        ;repetir hasta dibujar todas las teclas

        mov   cx,10          ;secuencia para imprimir teclas negras
        mov   si,0           ;iniciar puntero SI
teclasn:    
        mov   ax,postns[si]  ;mover a AX la coordenada en X de la tecla
        mov   xcua,ax;36     ;y realizar el mismo proceso que con las 
        mov   ycua,ytecl     ;teclas negras
        mov   alto,60
        mov   ancho,14
        mov   color,NEGRO
        call  cuadro
        add   si,2
        loop  teclasn
        call  impIndi
        pop   dx
        pop   si
        pop   cx
        ret
dibtec  endp
;*************************************************************************
;          GRAFICA RECUADROS DE COLORES
;*************************************************************************
cuadro  proc
        push  cx
        push  dx
        mov   ax,alto         ;mover a AX el alto de la tecla
        add   ax,ycua         ;sumar con su coordenada en Y
        mov   altoaux,ax      ;para tener un limite de dibujo
        mov   dx,ycua         ;mover a DX la coordenada en Y
linhorz:
        mov   ax,ancho        ;realizar lo mismo para el ancho
        add   ax,xcua
        mov   anchoaux,ax
        mov   cx,xcua         ;y mover a CX la coordenada en X
linvert:
        mov   al,color        ;poner color
        call  punto           ;imprimir pixel
        inc   cx              ;incrementar columna (coordenada X)
        cmp   cx,anchoaux     ;se llego al limite?
        jne   linvert         ;no, repetir hasta alcanzar el limite
        inc   dx              ;incrementar fila (coordenada Y)
        cmp   dx,altoaux      ;se llego al limite?
        jne   linhorz         ;no, saltar para dibujar siguiente fila
        mov   color2,LILA     ;pintar margen
        call  margen          ;color LILA
        pop   dx
        pop   cx
        ret
cuadro  endp
;************************************************************************
;          GRAFICA MARGEN DE COLORES
;************************************************************************
margen  proc
        mov   ax,alto        ;mover a AX el alto de la tecla
        add   ax,ycua        ;sumar con su coordenada en Y
        mov   altoaux,ax     ;para tener un limite de dibujo
        mov   dx,ycua        ;mover a DX la coordenada en Y
        mov   ax,ancho       ;realizar lo mismo para el ancho
        add   ax,xcua
        mov   anchoaux,ax
        mov   cx,xcua
superior:
        mov   al,color2      ;imprimir pixel
        call  punto          ;de color LILA
        inc   cx             ;avanzar en eje X
        cmp   cx,anchoaux    ;hasta llegar al tope
        jne   superior       ;repetir si no se llego al tope
lateral:
        mov   al,color2      ;imprimir pixel 
        call  punto          ;color LILA
        inc   dx             ;avanzar en Y
        cmp   dx,altoaux     ;hasta llegar el tope
        jne   lateral        ;repetir si no se llego al tope
inferior:
        mov   al,color2      ;imprimir pixel
        call  punto          ;color LILA
        dec   cx             ;retoceder en X 
        cmp   cx,xcua        ;hasta llegar al 'comienzo'
        jne   inferior       ;repetir si no se llego 
latder:
        mov   al,color2      ;imprimir pixel
        call  punto          ;color LILA
        dec   dx             ;retroceder en Y
        cmp   dx,ycua        ;hasta llegar al 'comienzo'
        jne   latder         ;repetir si no se llego
        ret
margen  endp
;************************************************************************
;       PARLANTE
;************************************************************************
Tono    proc
        push  dx
        push  cx
        mov   cx,ax
        mov   dx,12h          ; Convertir periodoen CX esta el periodo
        div   cx              ; 
        mov   dx,ax
        mov   al,0B6h         ; Configurar el 8254
        out   43h,al          
        mov   al,dl           ; Pasamos el byte bajo del contador
        out   42h,al
        mov   al,dh           ; byte mas alto
        out   42h,al
        mov   al,SpkOld       ; Encender el parlante
        or    al,3
        out   61h,al
        call  retardo
        mov   al,SpkOld       ; Apagamos el parlante
        and   al,11111100b
        out   61h,al
        cmp   sinesp,1
        je    noesp
        mov   K,espacio
        call  retardo
noesp:
        pop   cx
        pop   dx
        ret
Tono    endp
;************************************************************************
;                         Leer TIC del sistema
;************************************************************************
tic     proc
        mov   ah,0
        int   01ah
        ret
tic     endp
;************************************************************************
;                        Retardo en base al TIC
;************************************************************************
retardo proc
        push  cx
        push  dx
        call  tic
        add   dx,K            ;Modificar el Tick
        mov   KTick,dx
r10:
        call  tic
        cmp   dx,KTick
        jne   r10
        pop   dx
        pop   cx
        ret
retardo endp
;-------------------------------------------------------------------------
dibautom proc
        mov   xcua,0
        mov   ycua,36
        mov   alto,15
        mov   ancho,303
        mov   color2,LILA
        call  margen
        mov   dx,1810h
        call  PoCur
        lea   dx,prompt4
        call  Mensaje     
        mov   dx,1800h
        call  PoCur
        lea   dx,texmodo2
        call  Mensaje
        mov   dx,1601h
        call  PoCur
        lea   dx,prompt6
        call  Mensaje 
        lea   di,sectec
        mov   ax,0
        mov   cx,10
        rep   stosw
        lea   di,secuen
        mov   ax,0
        mov   cx,20
        rep   stosw
        lea   di,cadena
        mov   al,20h
        mov   cx,41
        rep   stosb
        ret
dibautom endp
;************************************************************************
;                    LIMPIAR CADENA
;************************************************************************-
limp    proc
        push  cx
        mov   ah,0
        mov   al,actnlen
        mov   si,ax
		mov   ch,0
		mov   cl,maxnlen
		sub   cx,ax
limp1:
        mov   cadena[si],20h;eliminar ultimo ENTER de la cadena
        inc   si
		loop  limp1
        pop   cx
        ret
limp    endp
;-------------------------------------------------------------------------
impIndi proc
        mov   xcua,10
        mov   ycua,13
        mov   alto,14
        mov   ancho,100
        mov   color2,BLANCO
        call  margen           
        mov   xcua,120
        mov   ycua,13
        mov   alto,14
        mov   ancho,100
        mov   color2,BLANCO
        call  margen           
        mov   xcua,311
        mov   ycua,0
        mov   alto,8
        mov   ancho,8
        mov   color2,LILA
        call  margen        
        ret
impIndi endp
;--------------------------------------------------------------------------
impprompt proc
        mov   dx,0027h
        call  PoCur
        lea   dx,prompt5
        call  Mensaje
        mov   dx,0202h
        call  PoCur
        lea   dx,prompt2
        call  Mensaje
        mov   dx,0210h
        call  PoCur
        lea   dx,prompt3
        call  Mensaje
        mov   dx,1403h
        call  PoCur
        lea   dx,prompt1
        call  Mensaje
        ret
impprompt endp
;************************************************************************
;                   OBTENER MODO VIDEO
;************************************************************************
omovi   proc
        mov   ah,0fh
        int   10h
        mov   vian,ax
        ret
omovi   endp
;************************************************************************
;                    PONER MODO VIDEO
;************************************************************************
pmovi   proc
        mov   ah,00
        int   10h
pmovi   endp
;************************************************************************
;                    PONE UN PUNTO
;************************************************************************
pixel   proc
        mov   ah,0ch
        mov   al,color
        mov   bh,00          ;pagina
        int   10h
        ret
pixel   endp
;************************************************************************
;                           RECUPERA VIDEO ANTIGUO
;************************************************************************
recuvi  proc
        mov   ax,vian        ; retorna a video antiguo
        mov   ah,00
        int   10h
        ret
recuvi  endp
;************************************************************************
;                        PONE UN PUNTO
;************************************************************************
punto   proc
        mov   ah,0ch
        mov   bh,00        ;pagina 0
        int   10h
        ret
punto   endp
;************************************************************************
;                   DRIVE RATON
;************************************************************************
IniRaton proc
        mov   ax,0
        int   33h
        ret
IniRaton endp
;************************************************************************
;                   CURSOR SOBRE EL RATON
;************************************************************************
DeCuRaton proc
        mov   ax,1
        int   33h
        ret
DeCuRaton endp
;************************************************************************
;                   OCULTA CURSOR 
;************************************************************************
OcCuRaton proc
        mov   ax,2
        int   33h
        ret
OcCuRaton endp
;************************************************************************
;                   POSICION DEL RATON
;************************************************************************
PyERaton proc
        push  bx
        push  cx
        push  dx
        mov   esra,0       ;se guardan
        mov   pohora,0
        mov   povera,0
        mov   ax,3
        int   33h
        mov   esra,bx        ;se guardan
        mov   pohora,cx
        mov   povera,dx
        pop   dx
        pop   cx
        pop   bx
        ret
pyERaton endp
;------------------------------------------------------------------
;            Define la Zona de desplazamiento del raton
;            ------------------------------------------
ZoDeRaton proc
        mov   ax,7      ;horizontal
        mov   cx,0
        mov   dx,640
        int   33h
        mov   ax,8      ;vertical
        mov   cx,0
        mov   dx,199
        int   33h
        ret
ZoDeRaton endp
;*********************************************************************************************
; 					PONER CURSOR 
;*********************************************************************************************
PoCur   proc
        push    bx	    ; Guarda el valor del registro bX en la pila.
        mov     ah, 02  ; Carga el valor 02h en el registro AH.
        mov     bh, 0	; Establece el valor de BH en 0.
        int     10h	    ; Llama a la interrupción 10h (función de BIOS).
        pop     bx	    ; Restaura el valor original del registro bX desde la pila.
        ret
PoCur   endp
;*********************************************************************************************
; 				ESCRIBIR CARACTER EN PANTALLA 
;*********************************************************************************************
Mensaje proc
        mov   ah,9
        int   21h
        ret
Mensaje endp
;*********************************************************************************************
; 					BORRAR PANTALLA 
;***************************************************************************
bopan   proc
        mov   ah,06                   ; o mov ah,07
        mov   al,0                    ; Si AL=0 se borra la pantalla
        mov   bh,0
        mov   cx,0000                 ; ESI
        mov   dx,1827h                ; EID
        int   10h
        ret
bopan   endp
;*********************************************************************************************
; 					BORRAR PANTALLA 
;***************************************************************************
bopan2  proc
        mov   ah,06                   ; o mov ah,07
        mov   al,0                    ; Si AL=0 se borra la pantalla
        mov   bh,0
        mov   cx,1200h                 ; ESI
        mov   dx,1827h                ; EID
        int   10h
        ret
bopan2  endp
;--------------------------------------------------------------------------
codigo  ends
        end   begin