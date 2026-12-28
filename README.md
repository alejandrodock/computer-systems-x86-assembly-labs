# Computer Systems, x86 MASM Assembly & Low-Level C Laboratories

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Languages: x86 Assembly (MASM) · C · C++ · PIC ASM](https://img.shields.io/badge/Languages-x86%20ASM%20%7C%20C%20%7C%20PIC%20ASM-6E4C13.svg)]()
[![Environments: DOSBox / MASM · ncurses · SDL2 · MPLAB](https://img.shields.io/badge/Env-DOSBox%20%7C%20ncurses%20%7C%20SDL2-blue.svg)]()

Low-level computer architecture, **16-bit x86 MASM/DOSBox assembly**, **Intel 8087 FPU coprocessor**, **VGA Mode 13h graphics**, **8253 PIT hardware timers**, **PIC microcontroller assembly**, and **C systems programming (`ncurses`, `SDL2`, inline ASM)** laboratories *(developed during B.Sc. Electronic Engineering studies at UMSA)*.

---

## Systems Architecture Coverage

```mermaid
flowchart TB
  CPU["16-bit x86 Real-Mode CPU (MASM / DOSBox)"]
  CPU --> INT["DOS / BIOS Interrupts\nINT 21h · INT 10h · INT 33h Mouse"]
  CPU --> VGA["VGA Graphics (0xA000:0000)\nPixel Plotting · Bresenham Lines · Analog Clock"]
  CPU --> FPU["Intel 8087 Math Coprocessor\nFloating-Point Trig & Stack Ops"]
  CPU --> PIT["Intel 8253 PIT Timers\nHardware Delays & Real-Time Clocks"]
  C["Systems C (Linux / MSYS2)"] --> TUI["ncurses TUI + Mouse Events"]
  C --> GFX["SDL2 2D Graphics"]
  C --> IASM["C + Inline x86 Assembly"]
```

---

## Module Structure

| # | Directory | Focus | Highlights |
|---|---|---|---|
| **01** | [`01-x86-assembly-labs-and-exams/`](01-x86-assembly-labs-and-exams/) | x86 MASM / DOSBox | Memory manipulation (`MEMIVAN.ASM`), traffic-light controller (`SEFOROMD1.ASM`), ASCII/BCD/Binary conversions, DOS interrupts, custom bitmap fonts, modular assembly libraries, and interactive console menus |
| **02** | [`02-vga-graphics-and-bresenham/`](02-vga-graphics-and-bresenham/) | x86 VGA / Video BIOS | Direct video memory plotting (`PIXEL0`–`PIXEL3`), **Bresenham line/circle rasterization** (`bres3.asm`, `bres5b.asm`), and analog clock rendering (`cloAna03.asm`) |
| **03** | [`03-fpu-coprocessor-and-timers/`](03-fpu-coprocessor-and-timers/) | x87 FPU, 8253 PIT, C++ | **8087 floating-point coprocessor** arithmetic & trigonometry (`copro1`–`copro6`, `senoX`), **8253 Programmable Interval Timer** real-time clocks (`clock2`, `reloj3`, `reloj4`), and Fibonacci algorithms |
| **04** | [`04-c-systems-ncurses-and-sdl2/`](04-c-systems-ncurses-and-sdl2/) | C, ncurses, SDL2 | Terminal TUI & mouse event handling with **ncurses** (`lab06_ncurses.c`, `lab08_ncurses_mouse.c`), 2D graphics with **SDL2** (`lab07_sdl2.c`), and **C + inline x86 assembly** integration (`c-inline-asm/`) |
| **05** | [`05-pic-microcontroller-asm/`](05-pic-microcontroller-asm/) | PIC Assembly (MPLAB X) | Bare-metal PIC LED blink firmware (`Parpadeo.asm`) |

---

## Build & Run Examples

```dos
:: Assemble & run a 16-bit MASM module inside DOSBox
masm SEFOROMD1.ASM;
link SEFOROMD1.OBJ;
SEFOROMD1.EXE
```

```bash
# Compile C ncurses & SDL2 systems labs (Linux / MSYS2)
gcc 04-c-systems-ncurses-and-sdl2/lab06_ncurses.c -lncurses -o lab06
gcc 04-c-systems-ncurses-and-sdl2/lab07_sdl2.c -lSDL2 -o lab07
```

---

## Author & License

Developed by **Ivan Alejandro Mendoza Mendoza** (`iamendoza@ieee.org`). Licensed under the [MIT License](LICENSE).
