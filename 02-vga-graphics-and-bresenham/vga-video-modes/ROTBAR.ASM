pilaseg     segment stack
            db      32 dup('yo')
pilaseg     ends

datoseg     segment
nombre      db     '|','$'
nombre1     db     '/','$'
nombre2     db     '-','$'
nombre3     db     '\','$'
datoseg     ends

codiseg     segment
inicio      proc       far
            assume     cs:codiseg,ss:pilaseg,ds:datoseg
            push       ds
            sub        ax,ax
            push       ax
            mov        ax,datoseg
            mov        ds,ax

            push       ax
            call       borrar
            mov        cx,20             ;contador
otro:
            call       poner             ;pone el
            lea        dx,nombre         ;caracter leido
            call       rotar             ;y lo rota
            call       poner             ;vuelve a poner
            call       retardo           ;y mantiene el caracter

            lea        dx,nombre1
            call       rotar
            call       poner
            call       retardo

            lea        dx,nombre2
            call       rotar
            call       poner
            call       retardo

            lea        dx,nombre3
            call       rotar
            call       poner
            call       retardo

            loop       otro              ;otra rotacion
            pop        ax
            ret

poner       proc                         ;pone el cursor
            mov        dh,0ch            ;el la columna dh
            mov        dl,28h            ;y fila dl
            mov        bh,0              ;en la Pag. cero
            mov        ah,02             ;usando el servicio 02
            int        10h               ;de la int 10h del BIOS
            ret
poner       endp

rotar       proc                         ;desplega un caracter
            mov        ah,09             ;usando el servicio 09
            int        21h               ;de la int 21h del DOS
            ret
rotar       endp

borrar      proc
            mov        ax,0600h
            mov        bh,07
            mov        cx,0000
            mov        dx,184fh
            int        10h
            ret
borrar      endp

retardo     proc                         ;permanece el caracter
            mov        ax,0babah         ;desplegado por el
mas3:
            dec        ax
            cmp        ax,0000
            jnz        mas3
            ret
retardo     endp

inicio      endp
codiseg     ends
            end        inicio