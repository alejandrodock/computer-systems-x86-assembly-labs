#include <stdio.h>
#include <stdlib.h>
#include <curses.h> /*#include <ncurses.h>*/
#include <ctype.h>

/* gcc -o lab8 lab8.c -lpdcurses  En Windows*/
/* gcc -o lab8 lab8.c -lncurses   En Linux*/

/* ------------------------------- */
/*            DATOS           -----*/
int matrizA[9] = {0,0,0,0,0,0,0,0,0};
int matrizB[9] = {0,0,0,0,0,0,0,0,0};
int matrizR[9] = {0,0,0,0,0,0,0,0,0};
int letter, flag, num; // Para estado del mouse
int xMouse, yMouse;    // mouse position
char teclas[] = {'M','S','E'};
/* ----------------------- */
/* Inicia curses y colores */
/* ----------------------- */
void inicio()
{
    initscr();
    cbreak();
    noecho();
    start_color();
    init_pair(1,COLOR_BLUE,COLOR_WHITE);
    init_pair(2,COLOR_RED,COLOR_WHITE);
    init_pair(3,COLOR_RED,COLOR_BLUE);
    init_pair(4,COLOR_BLACK,COLOR_WHITE);
    bkgd(COLOR_PAIR(1));
    keypad(stdscr, TRUE);
    mousemask(BUTTON1_CLICKED, NULL);
}
/* ------------------------------- */
/* Dibuja el marcos (rectangulares) */
/* ------------------------------- */
void marco(int posx1, int posy1,int posx2, int posy2, int colorR)
{
    int x,y;
    attron(COLOR_PAIR(colorR));
    for(x=posx1+1; x<posx2-1; x++)		// Lineas horizontales
    {
        mvaddch(posy1,x,ACS_HLINE); //2>>posicion 2 de fila para la segunda linea
        mvaddch(posy2-1,x,ACS_HLINE);
    }
    for(y=posy1+1; y<posy2-1; y++)		// Lineas verticales
    {
        mvaddch(y,posx1,ACS_VLINE);
        mvaddch(y,posx2-1,ACS_VLINE);
    }
    mvaddch(posy1,posx1,ACS_ULCORNER);		// Esquinas
    mvaddch(posy1,posx2-1,ACS_URCORNER);
    mvaddch(posy2-1,posx1,ACS_LLCORNER);
    mvaddch(posy2-1,posx2-1,ACS_LRCORNER);
}
/* --------------------------------------------------------------- */
/* Dibuja 2 corchetes en un direcion y espacio def. por el usuario */
/* --------------------------------------------------------------- */
void corch(int posx, int posy,int esp)
{
    int y;
    attron(COLOR_PAIR(2));
    for(y=posy+1; y<posy+4; y++)		// Lineas verticales
    {
        mvaddch(y,posx,ACS_VLINE);
        mvaddch(y,posx+esp,ACS_VLINE);
    }
    mvaddch(posy,posx,ACS_ULCORNER);		// Esquinas
    mvaddch(posy+4,posx,ACS_LLCORNER);
    mvaddch(posy,posx+esp,ACS_URCORNER);
    mvaddch(posy+4,posx+esp,ACS_LRCORNER);
}
/* ----------------------- */
/* Dibuja la barra de menu */
/* ----------------------- */
void menu(void)
{
    char menu[][12] = {"Multiplicar","Sumar","Exit"};
    int i;
    for(i=0; i<3; i++)
    {
        attron(COLOR_PAIR(1));
        mvaddstr(4+3*i,3,menu[i]);
        attron(COLOR_PAIR(2));
        mvaddch(4+3*i,3,teclas[i]);
    }
}
/* -------------------------------- */
/* Imprimir   datos de la matriz    */
/* -------------------------------- */
void printMat(int mat[], int posx, int posy)
{
    int i,j,k=0;
    
    attron(COLOR_PAIR(4));
    for(j=0; j<3; j++)
        {
            for(i=0; i<3; i++)
            {
                mvprintw(posy+j,4*i+posx,"%d ",mat[k]);
                k++;                             
            }
        }    
}
/* ----------------------- */
/* Dibuja la Interfaz      */
/* ----------------------- */
void interfaz(void)
{
    int maxx,maxy;                 //valores maximos de la pantalla
    getmaxyx(stdscr,maxy,maxx);
    marco(0,0,maxx,maxy,1);        //marco de pantalla
    marco(1,3,16,6,2);             //botones
    marco(1,6,16,9,2);
    marco(1,9,16,12,2);
    mvprintw(1,22,"MULTIPLICACION Y SUMA DE MATRICES 3x3"); 
    menu();                        //Texto de Botones
    corch(20,5,12);                //corchetes
    corch(38,5,12);    
    corch(56,5,14); 
    printMat(matrizA,22,6);        //Imprime 
    printMat(matrizB,40,6);        //Valor Inicial
    printMat(matrizR,58,6);        //De matrices
    mvprintw(6,35,"+");            //Signos
    mvprintw(8,35,"*");            //De operaciones
    mvprintw(7,53,"=");
}
/* -------------------------------- */
/* Suma de Matrices                 */
/* -------------------------------- */
void sumaMat(void)
{
    int i; 
    for(i=0; i<9; i++){
        matrizR[i]= matrizA[i]+matrizB[i];                             
    }
}
/* -------------------------------- */
/* Multiplicacion de Matrices       */
/* -------------------------------- */
void multMat(void) {
    int i, j, k;
    //primero inicializar la matrizR
    for (int i = 0; i < 9; ++i) {
        matrizR[i] = 0;
    }
    //Multiplicar
    for (i = 0; i < 3; ++i) {
        for (j = 0; j < 3; ++j) {
            matrizR[i * 3 + j] = 0;
            for (k = 0; k < 3; ++k) {
                matrizR[i * 3 + j] += matrizA[i * 3 + k] * matrizB[k * 3 + j];
            }
        }
    }
}
/* ------------------ */
/*  POSICION DEL MOUSE*/
/* ------------------ */
// Determina la posicion del mouse, define un puntero que apunta al
// valor correspondiente en la cadena teclas
void report_choice(int xMouse, int yMouse, int *p_letter,int *p_flag )
{
    int i,iX,iY;
    letter = 0; flag=0;
	iX=1; iY=3;                                        //primera tecla inicia en (1,3)
	for (i=0; i<3; i++)	{                          //3 teclas verticales
	  if((yMouse >= iY) && (yMouse <= iY+2)) {         //verifica si esta dentro de la altura de la tecla
	        if((xMouse >= iX) && (xMouse <= iX +14)) { //verifica si esta dentro del ancho de la tecla
	           switch (i) {
	              case 0:                              //fila 0
	                 letter = 0; break;
	              case 1:                              //fila 1                   
	                 letter = 1; break;
	              case 2:                              //fila 2
	                 letter = 2; break;
	              default:
	                 letter = 0; break;
               }
	           flag=1; 
            }
	        else iX=iX+15;
	     i=3;
      }
	  else iY=iY+3;
    }
}
/* ---------------- */
/*   Mouse status   */
/* ---------------- */
void moStatus() // Detecta en que tecla se hizo click
{
MEVENT event;
flag=0;
     if(nc_getmouse(&event)==OK){ //En Linux getmouse(&event)==OK
        if(event.bstate & BUTTON1_CLICKED){
           report_choice(event.x, event.y, &letter, &flag);
           if(flag == 1){
              num= teclas[letter];
           }
        }
     }
}
/* --------------------------------- */
/* Administra la interfaz de usuario */
/* --------------------------------- */
void admInfaz(){
    int i=0,j=0,k=0;
    int px=22,py=6;
    int fMAt=0;               		//bandera para saber que matriz imprimir
    do{
        move(py+j,px+(i)*4);            //posicionar cursor
        num= getch();
        if (num == KEY_MOUSE) // Entrada via MOUSE ?
        {
              moStatus();           	// Si es asi, analiza el mouse -num-
           }
           if (num >= '0' && num <= '9') {  // diferenciar si es numero
            if (fMAt ==0) {              // imprimir matrizA
                matrizA[k] = num - '0';  // Convertir de caracter a entero
                printw("%d",matrizA[k]);
            }
            else{                        // imprimir matrizB
                matrizB[k] = num - '0';  // Convertir de caracter a entero
                printw("%d",matrizB[k]);
            }
            k++;i++;
            if (i==3) {                  // iniciar en nueva fila de la 
                i=0;j++; 		 // matriz
            } 
            if(k==9){
                i=0; j=0; k=0;           //reiniciar punteros
                if (fMAt ==1) {          //imprimir matrizA
                    fMAt =0;
                    px=22;
                    py=6;
                }else{                   //imprimir matrizB
                    fMAt =1;
                    px=40;
                    py=6;
                }                            
            }               
        }
        if(num == 's' || num == 'S' || num == '+'){
            sumaMat();
        }  
        if(num == 'm' || num == 'M' || num == '*'){
            multMat();
        }    
        printMat(matrizR,58,6);   
    }while(num != 'E' && num != 'e');
}
/* ------------------ */
/* Programa principal */
/* ------------------ */
int main()
{
    inicio();
    interfaz();
    admInfaz();
    endwin();
    return 0;
}
