/* LABORATORIO Nº 7 - RELOJ CON SDL2 */
/* Compilación: gcc -o Lab7md Lab7md.c -lmingw32 -lSDL2main -lSDL2 -lSDL2_gfx -lSDL2_ttf -lm */
/* Dependencias en MSYS64: */
/* - mingw-w64-ucrt-x86_64-SDL2 */
/* - mingw-w64-ucrt-x86_64-SDL2_gfx */
/* - mingw-w64-ucrt-x86_64-SDL2_ttf */

#include <stdio.h>
#include <SDL2/SDL.h>
#include <time.h>
#include <math.h>
#include <SDL2/SDL2_gfxPrimitives.h>
#include <SDL2/SDL_ttf.h>

/* Definiciones y variables globales */
#define SCREEN_WIDTH 1000
#define SCREEN_HEIGHT 800
#define CLOCK_RADIUS 320
#define PI 3.14159265358979323846
int clockRadius = CLOCK_RADIUS; // Radio del reloj
int clockCenterX = SCREEN_WIDTH / 2, clockCenterY = SCREEN_HEIGHT / 2; // Centro del reloj
double baseAngle = 0; // Ángulo base para rotación

/* Declaracion de funciones */
void initializeSDL(SDL_Window **window, SDL_Renderer **renderer);
void handleEvents(int *running);
double degreesToRadians(double degrees);
void getClockHandCoords(int centerX, int centerY, double angle, int length, int *x, int *y);
void VerticesMan(SDL_Renderer *renderer, int x1, int y1, int x2, int y2, int thickness, Sint16 vx[4], Sint16 vy[4]);
void drawClockMarks(SDL_Renderer *renderer, int centerX, int centerY, int radius, double baseAngle);
void drawText(SDL_Renderer *renderer, const char *text, int x, int y, int fontSize, SDL_Color color);
void drawHourNumbers(SDL_Renderer *renderer, int centerX, int centerY, int radius, double baseAngle);
void renderClock(SDL_Renderer *renderer);
void cleanup(SDL_Window *window, SDL_Renderer *renderer);

/* Programa principal */
int main(int argc, char *argv[]) {
    SDL_Window *window = NULL;
    SDL_Renderer *renderer = NULL;

    initializeSDL(&window, &renderer);

    int running = 1;
    while (running) {
        handleEvents(&running);
        renderClock(renderer);
        SDL_Delay(100);
    }

    cleanup(window, renderer);
    return 0;
}

/* Inicializa SDL, ventana, renderer y SDL_ttf */
void initializeSDL(SDL_Window **window, SDL_Renderer **renderer) {
    if (SDL_Init(SDL_INIT_VIDEO) != 0) {
        printf("Error inicializando SDL: %s\n", SDL_GetError());
        exit(1);
    }

    *window = SDL_CreateWindow("Reloj Analógico", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED, SCREEN_WIDTH, SCREEN_HEIGHT, SDL_WINDOW_SHOWN);
    if (!*window) {
        printf("Error creando la ventana: %s\n", SDL_GetError());
        SDL_Quit();
        exit(1);
    }

    *renderer = SDL_CreateRenderer(*window, -1, SDL_RENDERER_ACCELERATED);
    if (!*renderer) {
        printf("Error creando el renderer: %s\n", SDL_GetError());
        SDL_DestroyWindow(*window);
        SDL_Quit();
        exit(1);
    }

    if (TTF_Init() == -1) {
        printf("Error inicializando SDL_ttf: %s\n", TTF_GetError());
        SDL_DestroyRenderer(*renderer);
        SDL_DestroyWindow(*window);
        SDL_Quit();
        exit(1);
    }
}

/* Manejo de eventos */
void handleEvents(int *running) {
    SDL_Event event;
    while (SDL_PollEvent(&event)) {
        if (event.type == SDL_QUIT || 
           (event.type == SDL_KEYDOWN && event.key.keysym.sym == SDLK_ESCAPE)) {
            *running = 0;
        } else if (event.type == SDL_KEYDOWN) {
            switch (event.key.keysym.sym) {
                case SDLK_PLUS:
                case SDLK_KP_PLUS:
                    if (clockRadius < 400) clockRadius += 10;
                    break;
                case SDLK_MINUS:
                case SDLK_KP_MINUS:
                    if (clockRadius > 50) clockRadius -= 10;
                    break;
                case SDLK_UP:
                    if (clockCenterY - clockRadius > 0) clockCenterY -= 10;
                    break;
                case SDLK_DOWN:
                    if (clockCenterY + clockRadius < SCREEN_HEIGHT) clockCenterY += 10;
                    break;
                case SDLK_LEFT:
                    if (clockCenterX - clockRadius > 0) clockCenterX -= 10;
                    break;
                case SDLK_RIGHT:
                    if (clockCenterX + clockRadius < SCREEN_WIDTH) clockCenterX += 10;
                    break;
                case SDLK_d:
                    baseAngle += degreesToRadians(5);
                    break;
                case SDLK_i:
                    baseAngle -= degreesToRadians(5);
                    break;
            }
        }
    }
}

/* Convierte grados a radianes */
double degreesToRadians(double degrees) {
    return degrees * (PI / 180.0);
}

/* Calcula coordenadas de las manecillas */
void getClockHandCoords(int centerX, int centerY, double angle, int length, int *x, int *y) {
    *x = centerX + (int)(length * cos(angle));
    *y = centerY + (int)(length * sin(angle));
}

/* Calcula vértices de las manecillas */
void VerticesMan(SDL_Renderer *renderer, int x1, int y1, int x2, int y2, int thickness, Sint16 vx[4], Sint16 vy[4]) {
    int dx = x2 - x1;
    int dy = y2 - y1;
    double length = sqrt(dx * dx + dy * dy);

    double offsetX = -dy / length;
    double offsetY = dx / length;

    vx[0] = x1 + (int)(offsetX * (thickness / 2.0));
    vy[0] = y1 + (int)(offsetY * (thickness / 2.0));
    vx[1] = x1 - (int)(offsetX * (thickness / 2.0));
    vy[1] = y1 - (int)(offsetY * (thickness / 2.0));
    vx[2] = x2 - (int)(offsetX * (thickness / 2.0));
    vy[2] = y2 - (int)(offsetY * (thickness / 2.0));
    vx[3] = x2 + (int)(offsetX * (thickness / 2.0));
    vy[3] = y2 + (int)(offsetY * (thickness / 2.0));
}

/* Dibuja las marcas del reloj con grosor */
void drawClockMarks(SDL_Renderer *renderer, int centerX, int centerY, int radius, double baseAngle) {
    int innerHourRadius = radius * 0.95; // Radio interno para marcas de horas
    int innerMinuteRadius = radius * 0.98; // Radio interno para marcas de minutos
    int outerRadius = radius; // Radio externo (borde del círculo)
    int x1, y1, x2, y2;

    for (int i = 0; i < 60; i++) {
        double angle = baseAngle + degreesToRadians(i * 6); // Cada minuto: 6°

        // Coordenadas de inicio y fin de la línea
        int isHourMark = (i % 5 == 0); // Cada 5 minutos es una hora
        int innerRadius = isHourMark ? innerHourRadius : innerMinuteRadius;

        x1 = centerX + (int)(innerRadius * cos(angle));
        y1 = centerY + (int)(innerRadius * sin(angle));
        x2 = centerX + (int)(outerRadius * cos(angle));
        y2 = centerY + (int)(outerRadius * sin(angle));

        // Dibujar líneas gruesas
        if (isHourMark) {
            thickLineRGBA(renderer, x1, y1, x2, y2, 4, 247, 128, 91, 255); // Earth yellow (#F7805B), grosor 4
        } else {
            thickLineRGBA(renderer, x1, y1, x2, y2, 2, 204, 88, 3, 255); // Tawny (#CC5803), grosor 2
        }
    }
}

/* Dibuja texto en pantalla */
void drawText(SDL_Renderer *renderer, const char *text, int x, int y, int fontSize, SDL_Color color) {
    TTF_Font *font = TTF_OpenFont("C:\\Windows\\Fonts\\Arial.ttf", fontSize);
    if (!font) {
        printf("Error cargando fuente: %s\n", TTF_GetError());
        return;
    }

    SDL_Surface *textSurface = TTF_RenderText_Solid(font, text, color);
    if (!textSurface) {
        printf("Error creando superficie de texto: %s\n", TTF_GetError());
        TTF_CloseFont(font);
        return;
    }

    SDL_Texture *textTexture = SDL_CreateTextureFromSurface(renderer, textSurface);
    SDL_Rect textRect = {x - textSurface->w / 2, y - textSurface->h / 2, textSurface->w, textSurface->h};

    SDL_RenderCopy(renderer, textTexture, NULL, &textRect);

    SDL_FreeSurface(textSurface);
    SDL_DestroyTexture(textTexture);
    TTF_CloseFont(font);
}

/* Dibuja números romanos para las horas */
void drawHourNumbers(SDL_Renderer *renderer, int centerX, int centerY, int radius, double baseAngle) {
    const char *romanNumerals[] = {
        "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"
    };
    for (int i = 0; i < 12; i++) {
        double angle = baseAngle + degreesToRadians(270 + (i + 1) * 30);
        int textRadius = radius * 0.85;

        int x = centerX + (int)(textRadius * cos(angle));
        int y = centerY + (int)(textRadius * sin(angle));

        SDL_Color ColorHora = {255, 193, 94, 255}; // Xanthous (#FFC15E)
        drawText(renderer, romanNumerals[i], x, y, radius*0.1, ColorHora);
    }
}

/* Renderiza el reloj */
void renderClock(SDL_Renderer *renderer) {
    time_t now = time(NULL);
    struct tm *localTime = localtime(&now);
    int hours = localTime->tm_hour % 12;
    int minutes = localTime->tm_min;
    int seconds = localTime->tm_sec;

    double secondAngle = baseAngle + degreesToRadians(270 + seconds * 6);
    double minuteAngle = baseAngle + degreesToRadians(270 + minutes * 6 + seconds * 0.1);
    double hourAngle = baseAngle + degreesToRadians(270 + hours * 30 + minutes * 0.5);

    SDL_SetRenderDrawColor(renderer, 31, 19, 0, 255); // Licorice (#1F1300)
    SDL_RenderClear(renderer);

    SDL_Color TextColor = {255, 193, 94, 255}; // Xanthous (#FFC15E)
    drawText(renderer, "Imp. de Reloj Analogico", SCREEN_WIDTH/2, 20, 24, TextColor);
    drawText(renderer, "Por: Ivan Mendoza", SCREEN_WIDTH/2, 50, 24, TextColor);

    drawText(renderer, "Instrucciones:", 50 + 70, SCREEN_HEIGHT - 120, 18, TextColor);
    drawText(renderer, "+ / - : Inc./Dec tamanio", 50 + 70, SCREEN_HEIGHT - 100, 18, TextColor);
    drawText(renderer, "Flechas: Mover reloj", 50 + 70, SCREEN_HEIGHT - 80, 18, TextColor);
    drawText(renderer, "D / I : Rotar derecha/izquierda", 50 + 70, SCREEN_HEIGHT - 60, 18, TextColor);
    drawText(renderer, "ESC: Salir", 50 + 70, SCREEN_HEIGHT - 40, 18, TextColor);

    // Dibujar el borde del reloj con grosor (Sandy brown #F7934C)
    for (int r = clockRadius - 2; r <= clockRadius + 2; r++) {
        circleRGBA(renderer, clockCenterX, clockCenterY, r, 247, 147, 76, 255);
    }

    drawClockMarks(renderer, clockCenterX, clockCenterY, clockRadius, baseAngle);
    drawHourNumbers(renderer, clockCenterX, clockCenterY, clockRadius, baseAngle);

    int x, y;
    Sint16 vx[4], vy[4];

    getClockHandCoords(clockCenterX, clockCenterY, hourAngle, clockRadius * 0.45, &x, &y);
    VerticesMan(renderer, clockCenterX, clockCenterY, x, y, 0.05*clockRadius, vx, vy);
    filledPolygonRGBA(renderer, vx, vy, 4, 247, 147, 76, 255); // Sandy brown (#F7934C)

    getClockHandCoords(clockCenterX, clockCenterY, minuteAngle, clockRadius * 0.65, &x, &y);
    VerticesMan(renderer, clockCenterX, clockCenterY, x, y, 0.035*clockRadius, vx, vy);
    filledPolygonRGBA(renderer, vx, vy, 4, 247, 128, 91, 255); // Earth yellow (#F7805B)

    getClockHandCoords(clockCenterX, clockCenterY, secondAngle, clockRadius * 0.80, &x, &y);
    VerticesMan(renderer, clockCenterX, clockCenterY, x, y, 0.02*clockRadius, vx, vy);
    filledPolygonRGBA(renderer, vx, vy, 4, 204, 88, 3, 255); // Tawny (#CC5803)

    SDL_RenderPresent(renderer);
}

/* Libera recursos */
void cleanup(SDL_Window *window, SDL_Renderer *renderer) {
    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    SDL_Quit();
}