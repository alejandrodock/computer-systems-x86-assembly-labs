#include <stdio.h>
#include <dos.h>

char letra;
char texto[50] = "la verdad os hara libres$";

void BoPan(void);
void PoCur(void);
void Escribir(void);
/*---------------------------------------------------------*/
void main()
{
 BoPan();
 PoCur();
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
void PoCur(void)
{
 asm mov ah,2;
 asm mov bh,0;
 asm mov dx,02afh;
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