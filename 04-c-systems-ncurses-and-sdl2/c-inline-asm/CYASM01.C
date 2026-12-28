#include <stdio.h>
#include <dos.h>

char texto[50],letra;
int i;

void BoPan(void);
void PoCur(char f,char c);
void Escribir(void);
char Leer(void);

/*---------------------------------------------------------*/
void main()
{
 BoPan();
 PoCur(2,5);
 i = 0;letra = 0;
 while(letra != 0xd)
 {
  letra = Leer();
  letra &= 0xdf;	/*De minusculas a mayusculas*/
  texto[i] = letra;
  i++;
 }
 texto[i-1] = '$';
 PoCur(12,40);
 Escribir();
}
/*
---------------------------------------------------------
			Borra Pantalla
*/
void BoPan(void)
{
 asm mov ax,0700h;
 asm mov bh,7;
 asm mov cx,0000;
 asm mov dx,184fh;
 asm int 10h;
}
/*
---------------------------------------------------------
			 Poner cursor
*/
void PoCur(char f,char c)
{
 asm mov ah,2;
 asm mov bh,0;
 asm mov dh,f;
 asm mov dl,c;
 asm int 10h;
}
/*
---------------------------------------------------------
			 Escribir
*/
void Escribir(void)
{
 asm mov ah,9;
 asm lea dx,texto;
 asm int 21h;
}
/*
---------------------------------------------------------
			   Leer
*/
char Leer(void)
{
 char tecla;
 asm mov ah,1;
 asm int 21h;
 asm mov tecla,al;
 return(tecla);
}