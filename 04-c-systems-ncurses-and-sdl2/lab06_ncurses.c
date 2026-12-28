/* ---------------------------------------- */
/* UMSA - ETN903----------------------------*/
/* FACULTAD DE INGENIERÍA-------------------*/

/* LABORATORIO N° 6 - ANSI-CURSES(MATRIZ 3X3) */
/* UNIV.: MENDOZA MENDOZA IVAN ALEJANDRO      */
/* ---------------------------------------- */
/* Ejecucion en Windows:*/
/* gcc -o Lab6md Lab6md.c -lpdcurses -static */
/* Ejecucion en Linux:*/
/* gcc -Wall Lab6md.c -o Lab6md -lcurses */
/* ---------------------------------------- */

#include <stdio.h>
#include <stdlib.h>
#include <curses.h>
#include <ctype.h>

/* ---------------------------------------- */
/*        Datos o Variables Globales        */
/* ---------------------------------------- */
int matrizA[9] = {0, 0, 0, 0, 0, 0, 0, 0, 0};
int matrizB[9] = {0, 0, 0, 0, 0, 0, 0, 0, 0};
int matrizR[9] = {0, 0, 0, 0, 0, 0, 0, 0, 0};
int letter, flag, num; // Para estado del mouse
int xMouse, yMouse;    // Posición del mouse
int selectedMatrix = 0, selectedCell = -1; // Indica la matriz seleccionada y la celda seleccionada
char teclas[] = {'M', 'S', 'a'};

/* ---------------------------------------- */
/*   Inicializa ncurses y define colores    */
/* ---------------------------------------- */
void inicio() {
    initscr();
    cbreak();
    noecho();
    start_color();
    init_pair(1, COLOR_WHITE, COLOR_BLACK);   // Modo oscuro: fondo negro, texto blanco
    init_pair(2, COLOR_CYAN, COLOR_BLACK);    // Botones
    init_pair(3, COLOR_YELLOW, COLOR_BLACK);  // Mensajes destacados
    init_pair(4, COLOR_GREEN, COLOR_BLACK);   // Valores de matrices
    init_pair(5, COLOR_RED, COLOR_BLACK);     // Errores o advertencias
    init_pair(6, COLOR_MAGENTA, COLOR_BLACK); // Corchetes
    bkgd(COLOR_PAIR(1));                      // Fondo principal: negro con texto blanco
    keypad(stdscr, TRUE);
    mousemask(ALL_MOUSE_EVENTS, NULL);        // Activa eventos del mouse
}

/* ---------------------------------------- */
/*       Dibuja el marco rectangular        */
/* ---------------------------------------- */
void marco(int posx1, int posy1, int posx2, int posy2, int colorR) {
    int x, y;
    attron(COLOR_PAIR(colorR));
    for (x = posx1 + 1; x < posx2 - 1; x++) { // Líneas horizontales
        mvaddch(posy1, x, ACS_HLINE);
        mvaddch(posy2 - 1, x, ACS_HLINE);
    }
    for (y = posy1 + 1; y < posy2 - 1; y++) { // Líneas verticales
        mvaddch(y, posx1, ACS_VLINE);
        mvaddch(y, posx2 - 1, ACS_VLINE);
    }
    mvaddch(posy1, posx1, ACS_ULCORNER); // Esquinas
    mvaddch(posy1, posx2 - 1, ACS_URCORNER);
    mvaddch(posy2 - 1, posx1, ACS_LLCORNER);
    mvaddch(posy2 - 1, posx2 - 1, ACS_LRCORNER);
}

/* ---------------------------------------- */
/*      Dibuja corchetes para matrices      */
/* ---------------------------------------- */
void corch(int posx, int posy, int esp) {
    int y;
    attron(COLOR_PAIR(6));                    // Texto magenta sobre fondo negro
    for (y = posy + 1; y < posy + 4; y++) {   // Líneas verticales
        mvaddch(y, posx, ACS_VLINE);
        mvaddch(y, posx + esp, ACS_VLINE);
    }
    mvaddch(posy, posx, ACS_ULCORNER);        // Esquinas
    mvaddch(posy + 4, posx, ACS_LLCORNER);
    mvaddch(posy, posx + esp, ACS_URCORNER);
    mvaddch(posy + 4, posx + esp, ACS_LRCORNER);
}

/* ---------------------------------------- */
/*         Dibuja la barra de menú          */
/* ---------------------------------------- */
void menu(void) {
    char menu[][12] = {"Multiplicar", "Sumar", "Salir"};
    for (int i = 0; i < 3; i++) {
        attron(COLOR_PAIR(1));                // Texto blanco sobre fondo negro
        mvaddstr(4 + 3 * i, 3, menu[i]);
        attron(COLOR_PAIR(2));                // Letras específicas en cian
        if (i == 0)
            mvaddch(4 + 3 * i, 3, 'M');
        else if (i == 1)
            mvaddch(4 + 3 * i, 3, 'S');
        else if (i == 2)
            mvaddch(4 + 3 * i, 4, 'a');
    }
}

/* ---------------------------------------- */
/*       Imprimir datos de la matriz        */
/* ---------------------------------------- */
void printMat(int mat[], int posx, int posy) {
    int i, j, k = 0;
    attron(COLOR_PAIR(4));                    // Texto verde sobre fondo negro
    for (j = 0; j < 3; j++) {
        for (i = 0; i < 3; i++) {
            mvprintw(posy + j, 6 * i + posx, "%4d", mat[k]); // Espacio para 4 dígitos
            k++;
        }
    }
}

/* ---------------------------------------- */
/*            Dibuja la interfaz            */
/* ---------------------------------------- */
void interfaz(void) {
    int maxx, maxy; // Valores máximos de la pantalla
    getmaxyx(stdscr, maxy, maxx);
    marco(0, 0, maxx, maxy, 1);        // Marco de pantalla
    marco(1, 3, 16, 6, 2);             // Botones
    marco(1, 6, 16, 9, 2);
    marco(1, 9, 16, 12, 2);
    mvprintw(1, 28, "LABORATORIO 8 Y PROYECTO GNU/LINUX");
    mvprintw(2, 28, "Introducir numeros del 0 al 99"); // Mensaje informativo
    mvprintw(4, 26, "MULTIPLICACION Y SUMA DE MATRICES 3x3");
    menu();                            // Texto de Botones
    corch(20, 5, 20);                  // Corchetes ajustados
    corch(44, 5, 20);
    corch(67, 5, 22);                  // Mayor espacio para resultados
    printMat(matrizA, 22, 6);          // Imprime valor inicial
    printMat(matrizB, 46, 6);
    printMat(matrizR, 69, 6);
    mvprintw(6, 43, "+");              // Signos
    mvprintw(8, 43, "*");
    mvprintw(7, 66, "=");
}

/* ---------------------------------------- */
/*             Suma de matrices             */
/* ---------------------------------------- */
void sumaMat(void) {
    for (int i = 0; i < 9; i++) {
        matrizR[i] = matrizA[i] + matrizB[i];
    }
}

/* ---------------------------------------- */
/*        Multiplicación de matrices        */
/* ---------------------------------------- */
void multMat(void) {
    for (int i = 0; i < 9; ++i) {
        matrizR[i] = 0;
    }
    for (int i = 0; i < 3; ++i) {
        for (int j = 0; j < 3; ++j) {
            matrizR[i * 3 + j] = 0;
            for (int k = 0; k < 3; ++k) {
                matrizR[i * 3 + j] += matrizA[i * 3 + k] * matrizB[k * 3 + j];
            }
        }
    }
}

/* ---------------------------------------- */
/*            Posición del Mouse            */
/* ---------------------------------------- */
void report_choice(int xMouse, int yMouse, int *p_letter, int *p_flag) {
    int i, iX, iY;
    letter = 0;
    flag = 0;
    iX = 1;
    iY = 3;
    for (i = 0; i < 3; i++) {
        if ((yMouse >= iY) && (yMouse <= iY + 2)) {
            if ((xMouse >= iX) && (xMouse <= iX + 14)) {
                switch (i) {
                    case 0:
                        letter = 0;
                        break;
                    case 1:
                        letter = 1;
                        break;
                    case 2:
                        letter = 2;
                        break;
                    default:
                        letter = 0;
                        break;
                }
                flag = 1;
            } else {
                iX = iX + 15;
            }
            i = 3;
        } else {
            iY = iY + 3;
        }
    }
}

/* ---------------------------------------- */
/*     Identifica la celda seleccionada     */
/* ---------------------------------------- */
void moStatus(int xMouse, int yMouse) {
    int cellWidth = 6;  // Ancho ajustado para dos dígitos
    int cellHeight = 1;
    int startAx = 22, startAy = 6;
    int startBx = 46, startBy = 6;
    if (yMouse >= startAy && yMouse < startAy + 3 * cellHeight &&
        xMouse >= startAx && xMouse < startAx + 3 * cellWidth) {
        selectedMatrix = 1;
        selectedCell = (yMouse - startAy) * 3 + (xMouse - startAx) / cellWidth;
    } else if (yMouse >= startBy && yMouse < startBy + 3 * cellHeight &&
               xMouse >= startBx && xMouse < startBx + 3 * cellWidth) {
        selectedMatrix = 2;
        selectedCell = (yMouse - startBy) * 3 + (xMouse - startBx) / cellWidth;
    } else {
        selectedMatrix = 0;
        selectedCell = -1;
    }
}

/* ---------------------------------------- */
/*  Administra entradas de teclado y mouse  */
/* ---------------------------------------- */
void admInfaz() {
    int i = 0, j = 0, k = 0;
    int px = 22, py = 6;
    int fMAt = 0;
    MEVENT event;
    flag = 0;
    do {
        move(py + j, px + (i) * 6); // Posicionar cursor ajustado
        refresh();
        num = getch();
        if (num == KEY_MOUSE) {
            if (nc_getmouse(&event) == OK) {   //linea para Windows
         /* if (getmouse(&event) == OK) {*/    //linea para Linux     
                if (event.bstate & BUTTON1_CLICKED) {
                    report_choice(event.x, event.y, &letter, &flag);
                    if (flag == 1) {
                        num = teclas[letter];
                    }
                    moStatus(event.x, event.y);
                    if (selectedMatrix > 0 && selectedCell >= 0) {
                        move(py + j, px + (i) * 6); // Posicionar cursor en la celda seleccionada
                        attron(COLOR_PAIR(3)); // Color destacado para mensajes
                        mvprintw(10, 24, "Matriz (1 o 2): %d ", selectedMatrix);
                        mvprintw(12, 24, "Celda (0 a 8) : %d ", selectedCell);
                        echo();
                        char inputBuffer[3]; // Buffer para leer hasta 2 dígitos
                        getnstr(inputBuffer, 2); // Leer entrada del usuario
                        noecho();
                        if (isdigit(inputBuffer[0])) {
                            int value = atoi(inputBuffer);
                            if (selectedMatrix == 1) {
                                matrizA[selectedCell] = value;
                                printMat(matrizA, 22, 6);
                            } else if (selectedMatrix == 2) {
                                matrizB[selectedCell] = value;
                                printMat(matrizB, 46, 6);
                            }
                        }
                    }
                }
            }
        } else if (isdigit(num) || num == '-') { // Permitir números negativos
            char inputBuffer[3] = {0};
            inputBuffer[0] = num;
            int nextChar = getch();
            if (isdigit(nextChar)) {
                inputBuffer[1] = nextChar;
            } else {
                ungetch(nextChar);
            }
            int value = atoi(inputBuffer);
            if (fMAt == 0) {
                matrizA[k] = value;
                printMat(matrizA, 22, 6);
            } else {
                matrizB[k] = value;
                printMat(matrizB, 46, 6);
            }
            k++;
            i++;
            if (i == 3) {
                i = 0;
                j++;
            }
            if (k == 9) {
                i = 0;
                j = 0;
                k = 0;
                if (fMAt == 1) {
                    fMAt = 0;
                    px = 22;
                    py = 6;
                } else {
                    fMAt = 1;
                    px = 46;
                    py = 6;
                }
            }
        }
        if (num == 's' || num == 'S' || num == '+') {
            sumaMat();
        }
        if (num == 'm' || num == 'M' || num == '*') {
            multMat();
        }
        printMat(matrizR, 69, 6); // Actualizar resultados
    } while (num != 'A' && num != 'a'); // Salir con 'A' o 'a'
}

/* ---------------------------------------- */
/*            Programa principal            */
/* ---------------------------------------- */
int main() {
    inicio();
    interfaz();
    admInfaz();
    endwin();
    return 0;
}