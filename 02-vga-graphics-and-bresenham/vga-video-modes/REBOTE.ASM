              page    65,132
title         ochra   Display all ASCII characters 00-ff
;---------------------------------------------------------------
stacksg       segment para stack 'stack'
              dw      32   dup(?)
stacksg       ends
;---------------------------------------------------------------
datasg        segment para 'data'

fila          db      05
columna       db      20
tamano        db      05
largo         db      40
reloj         dw      3333h
datasg        ends
;---------------------------------------------------------------
codesg        segment para 'code'
begin         proc    far
              assume ss:stacksg,ds:datasg,cs:codesg,es:nothing
              push    ds
              sub     ax,ax
              push    ax
              mov     ax,datasg
              mov     ds,ax

              call    b10clr
              add     tamano,10
              mov     dh,fila
              mov     dl,columna
              call    otra
              mov     dh,fila
              mov     dl,columna
              add     dl,largo
              call    otra

              mov     dh,fila
              mov     dl,columna
              add     largo,dl
              sub     largo,1
              add     dl,1
otro:
              mov     al,'o'
              call    barra
              call    tiempo
              mov     al,' '
              call    barra
              inc     dl
              cmp     dl,largo
              jnz     otro
otro1:
              mov     al,'o'
              call    barra
              call    tiempo
              mov     al,' '
              call    barra
              dec     dl
              cmp     dl,columna
              jnz     otro1
              ret
begin         endp
;----------------------------------------------------------
otra          proc
mas:
              mov     al,179
              call    barra
              inc     dh
              cmp     dh,tamano
              jnz     mas
              ret
otra          endp
;----------------------------------------------------------
barra         proc
              call    c10set
              call    una_li
              ret
barra         endp
;----------------------------------------------------------
;             clear screen
;             ------------
b10clr        proc    near
              mov     cx,0000
              mov     dx,184fh
              mov     bh,07
              mov     ax,0600h
              int     10h
              ret
b10clr        endp
;----------------------------------------------------------
;             set cursor
;             ----------
c10set        proc    near
              mov     bh,0
              mov     ah,02
              int     10h
              ret
c10set        endp
;----------------------------------------------------------
una_li        proc
              mov     ah,0ah
              mov     bh,00
              mov     cx,1
              int     10h
              ret
una_li        endp
;----------------------------------------------------------
tiempo        proc
t1:
              dec     reloj
              cmp     reloj,00
              jnz     t1
              ret
tiempo        endp
;----------------------------------------------------------
codesg        ends
              end     begin
