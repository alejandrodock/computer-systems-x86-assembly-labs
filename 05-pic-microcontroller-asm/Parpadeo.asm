PROCESSOR 16F877A ;Microcontrolador a utilizar
#include <xc.inc> ;Incluye al compilador XC8
; Configuración inicial del microcontrolador
CONFIG FOSC = XT ; Selección del oscilador (XT oscilador de 4MHz)
CONFIG WDTE = OFF ; Inhabilita Watchdog Timer
CONFIG PWRTE = OFF ; Inhabilita Power-up Timer
CONFIG BOREN = ON ; Habilita Brown-out Reset (Restablecimiento por caida de tensión)
CONFIG LVP = OFF ; Inhabilita Low-Voltage (referente a comunicación serial)
CONFIG CPD = OFF ; Inhabilita protección de datos de la EEPROM Memory
CONFIG WRT = OFF ; Inhabilita la protección de escritura de la Flash Program Memory
CONFIG CP = OFF ; Inhabilita la protección de código de la Flash Program Memory

;Reserva espacios de memoria
PSECT udata
r_conta: ;nombre de la variable 1
    DS 1 ;reserva 1 byte para r_conta
r_contb: ;nombre de la variable 2
    DS 1 ;reserva 1 byte para r_contb
r_contc: ;nombre de la variable 3
    DS 1 ;reserva 1 byte para r_contc
    
;Espacio de memoria para el programa
PSECT PROGRAMA,class=CODE,delta=2
    
PROGRAMA: ;generación de programa
    PAGESEL principal ;selecciona la página principal
    goto principal
    PSECT code ;"code" debe estar anotado con letras minúsculas
;Configuración inicial del microcontrolador
principal:
    
;En Banco 1 se configura los puertos de entrada y salida
    bcf STATUS,6 ;selecciona Banco 1
    bsf STATUS,5
    movlw 0x06 ;inhabilita los puertos analógicos
    movwf ADCON1
    movlw 0 ;configura puerto B como salida
    movwf TRISB
    bcf STATUS,5 ;selecciona Banco 0
    movlw 0 ;inicializa todo el puerto B en 0 (leds apagados)
    movwf PORTB
bucle:
    bsf PORTB,7 ;enciende led RB7
    call RETARDO_1S ;retardo de 1 segundo
    bcf PORTB,7 ;apaga led RB7
    call RETARDO_1S ;retardo de 1 segundo
    goto bucle ;encierra proceso
retardo_1s: ;subrutina de retardo de 1 segundo
    movlw 10 ;10 -> 1seg , 20 -> 2seg , etc
retardo_1decima:
    movwf r_contc
r1decima_bucleexterno2:
    movlw 100
    movwf r_contb
r1decima_bucleexterno:
    movlw 249
    movwf r_conta
r1decima_bucleinterno:
    nop
    decfsz r_conta,1
    goto r1decima_bucleinterno
    decfsz r_contb,1
    goto r1decima_bucleexterno
    decfsz r_contc,1
    goto r1decima_bucleexterno2
    return ;retorno de subrutina
    END programa ;fin de programa


