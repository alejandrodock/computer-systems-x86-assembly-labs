#include <stdio.h>
#include <dos.h>

void PoCur(char x, char y);
void EscCar(char a);
void BoPan(void);
void Escribir(void);

/*.........................................................*/
main()
{
 BoPan();
 PoCur(10,40);
 Escribir();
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
void Escribir(void)
{
 union REGS reg;
 reg.h.ah = 9;
 reg.x.dx = (unsigned)"La verdad os hara libres\n\r$";
 int86(0X21,&reg,&reg);
}