              page 60,132
title         CUADRO Dibuja un cuadro en posicion ESA
;----------------------------------------------------------
;                      Observaciones
;                      -------------
;Se lee la POSISION (fila,columna) y el TAMANO (ancho, alto)
;luego se dibuja un cuadro de tamano... en la posicion...
;todos los datos de entrada deben ser de de dos digitos
;----------------------------------------------------------
codigo        segment
              org     100h
              assume  cs:codigo,ds:codigo,ss:codigo
inicio:
              jmp     programa
;----------------------------------------------------------
;                            Datos
;                            -----
entrada       label   byte
max           db      3
act           db      ?
campo         db      3 dup(?)

esa           dw      00         ;Esquina Sup. de Arriba
fila          db      0
columna       db      0

text0         db      'POSICION',24h
text1         db      'fila = ',24h
text2         db      'columna = ',24h
text3         db      'TAMANO',24h
text4         db      'ancho = ',24h     ;en columnas
text5         db      'alto = ',24h      ;en filas
;----------------------------------------------------------
;                    Programa principal
;                    ------------------
programa:

              call    presente
              mov     cx,00          ;contador
              mov     dx,esa         ;posicion inicial
              call    cuadro         ;dibuja cuadro
              call    esquinas       ;y sus esquinas

              mov     dx,0000
              call    poner
              int     20h
;-----------------------------------------------------------
;              Obtiene datos e inicializa variables
;              ------------------------------------
presente      proc
              call    borrar
              mov     dx,0000
              call    poner
              lea     dx,text0
              call    texto              ;posicion

              mov     dx,0108h
              call    poner
              lea     dx,text1           ;fila
              call    texto
              call    leer
              call    convierte
              mov     byte ptr esa+1,al

              mov     dx,0208h
              call    poner
              lea     dx,text2           ;columna
              call    texto
              call    leer
              call    convierte
              mov     byte ptr esa,al

              mov     dx,0400h
              call    poner
              lea     dx,text3           ;tamano
              call    texto

              mov     dx,0506h
              call    poner
              lea     dx,text4           ;ancho
              call    texto
              call    leer
              call    convierte
              mov     columna,al

              mov     dx,0606h
              call    poner
              lea     dx,text5           ;alto
              call    texto
              call    leer
              call    convierte
              mov     fila,al
              call    borrar
presente      endp
;----------------------------------------------------------
;              Convierte de ASCII a hexadecimal
;              --------------------------------
convierte     proc
              mov     ax,word ptr campo
              xchg    ah,al
              and     ax,0f0fh          ;el resultado se
              aad                       ;devuelve en AL
              ret
convierte     endp
;----------------------------------------------------------
;                       Lee de teclado
;                       --------------
leer          proc
              mov     ah,0ah
              lea     dx,entrada
              int     21h
              ret
leer          endp
;----------------------------------------------------------
;                Dibuja los lados de un cuadro
;                -----------------------------
cuadro        proc
              call    poner         ;de arriba
              mov     al,196
              mov     cl,columna
              call    escribe

              call    vertical

              mov     al,196
              mov     cl,columna
              call    escribe

              mov     dx,esa
              add     dl,columna
              call    poner
              call    vertical
              ret
cuadro        endp
;----------------------------------------------------------
;                Pone las esquinas del cuadro
;                ----------------------------
esquinas      proc
              mov      cx,1
              mov      dx,esa
              call     poner
              mov      al,218
              call     escribe

              add      dh,fila
              call     poner
              mov      al,192
              call     escribe

              add      dl,columna
              call     poner
              mov      al,217
              call     escribe

              sub      dh,fila
              call     poner
              mov      al,191
              call     escribe
              ret
esquinas      endp
;----------------------------------------------------------
;                        Pone el cursor
;                        --------------
poner         proc
              push    ax
              mov     bh,0
              mov     ah,02
              int     10h
              pop     ax
              ret
poner         endp
;----------------------------------------------------------
;           Escribe el caracter de AL, CX veces
;           -----------------------------------
escribe       proc
              mov     ah,0ah
              mov     bl,0
              int     10h
              ret
escribe       endp
;----------------------------------------------------------
;                Dibuja las lineas verticales
;                ----------------------------
vertical      proc
              mov     al,fila
              push    ax

              add     fila,dh
              mov     al,179
              mov     cx,01
siga:
              call    escribe
              inc     dh
              call    poner
              cmp     fila,dh
              jne     siga

              pop     ax
              mov     fila,al
              ret
vertical      endp
;----------------------------------------------------------
;                      Borra la pantalla
;                      -----------------
borrar        proc
              mov     ah,06
              mov     al,00
              mov     cx,0000
              mov     dx,184fh
              mov     bh,07
              int     10h
              ret
borrar        endp
;----------------------------------------------------------
texto         proc
              mov     ah,09
              int     21h
              ret
texto         endp
;----------------------------------------------------------
codigo        ends
              end     inicio