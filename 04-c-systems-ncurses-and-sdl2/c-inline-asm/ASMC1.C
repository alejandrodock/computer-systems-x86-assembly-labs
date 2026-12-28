/*
Programa de ejemplo para la realizacion de interfaz del C
con el ensamblador

Por Ing. Javier Sanabria Garcia
Docente de redes y sistemas distribuidos    (c) 1995 U.A.T.F.
*/

#include <dos.h>
#include <stdlib.h>

char reg_ah,reg_al,letra;

void borrar(void);
void pocur(void);
void escribir(void);
char p_puerto(void);
char leer(void);
char tx(char t);

main()
{
 clrscr();
 p_puerto();	   /*prepara puerto con la ROM-BIOS*/
 while((letra=getche()) != 0xd);
 {
  tx(letra);
 }
}
/*
-----------------------------------------------------------
	       prepara puerto de comunicaciones
	       --------------------------------
velocidad ...... 2400 baudios
paridad   ...... sin
bits de parada . 2
dato ........... 8 bits
puerto ......... COM1
*/
char p_puerto(void)
{
	_AH = 0;
	_AL = 0xa7;
	_DX = 0;
	__int__(0x14);
	reg_ah = _AH;
	reg_al = _AL;
}
/*
-----------------------------------------------------------
		Transmite la letra "t" por COM1
		-------------------------------
*/
char tx(char t)
{
	_AH = 01;
	_AL = t;
	_DX = 0;
	__int__(0x14);
}
