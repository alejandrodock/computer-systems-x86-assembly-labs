/*
Programa de ejemplo para la realizacion de interfaz del C
con el ensamblador

Por Ing. Javier Sanabria Garcia
Docente de redes y sistemas distribuidos    (c) 1995 U.A.T.F.
*/

#include <dos.h>
#include <stdlib.h>

char letra;
void borrar(void);
void pocur(void);
void escribir(void);
char leer(void);

void main()
{
 borrar();         /*borra la pantalla con la ROM-BIOS*/
 leer();	       /*lee con el DOS*/
 pocur();          /*pone el cursor con la ROM-BIOS*/
 escribir();       /*escribe en pantalla con el DOS*/
}
/*
-----------------------------------------------------------
		      Lee de teclado
		      --------------
si el caracter leido es ESC termina de leer
*/
char leer(void)
{
 _AH = 07;
 __int__(0x21);
 letra = _AL;
 if(letra != 27)
  leer();
 return(letra);
}
/*
-----------------------------------------------------------
			Borra la pantalla
			-----------------
*/
void borrar(void)
{
	_AX = 0x0600;
	_BH = 07;
	_CX = 0000;
	_DX = 0x184f;
	__int__(0x10);
}
/*
-----------------------------------------------------------
			  Pone el cursor
			  --------------
*/
void pocur(void)
{
	_AH = 02;
	_BH = 00;
	_DX = 0x0c0f;
	__int__(0x10);
}
/*
-----------------------------------------------------------
		    Escribe en pantalla
		    -------------------
*/
void escribir(void)
{
	_DX = (unsigned) "Encomienda a Dios tus afanes que el\
 te sustentara.\r\n$";
	_AX = 0x900;
	__int__(0x21);
}
