#include <stdio.h>
#include <dos.h>

char cadena[] = "La verdad os hara libres$";
unsigned int *p;

void PoCur(char x, char y);
void EscCar(char a);
void BoPan(void);
void Escribir(unsigned int *p);

/*.........................................................*/
main()
{
 BoPan();
 PoCur(10,40);
 p = cadena;
 Escribir(p);
}
/*.........................................................*/
void PoCur(char x, char y)
{
 union REGS reg;
 reg.h.ah = 2;
 reg.h.bh = 0;
 reg.h.dh = x;
 reg.h.dl = y;
 int86(0X10,&reg,&reg);
}
/*.........................................................*/
void EscCar(char a)
{
 union REGS reg;
 reg.h.ah = 2;
 reg.h.dl = a;
 int86(0X21,&reg,&reg);
}
/*.........................................................*/
void BoPan(void)
{
 union REGS reg;
 reg.x.ax = 0X0600;
 reg.h.bh = 7;
 reg.x.cx = 0;
 reg.x.dx = 0X184f;
 int86(0X10,&reg,&reg);
}
/*.........................................................*/
void Escribir(unsigned int *p)
{
 union REGS reg;
 reg.h.ah = 9;
 reg.x.dx = p;
 int86(0X21,&reg,&reg);
}