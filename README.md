# 🐍 Snake — RISC-V Assembly

A full implementation of the classic **Snake** game, written entirely in **RISC-V assembly** and designed to run on the **RARS** (RISC-V Assembler and Runtime Simulator) simulator.

---

## Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [How to Run](#how-to-run)
- [Controls](#controls)
- [Architecture & Key Concepts](#architecture--key-concepts)
  - [Image & Unit System](#image--unit-system)
  - [Obstacle Management](#obstacle-management)
  - [Snake as a Circular Queue](#snake-as-a-circular-queue)
  - [Game Loop](#game-loop)
- [File-by-File Breakdown](#file-by-file-breakdown)
  - [Partie 1 — Basics & Loops](#partie-1--basics--loops)
  - [Partie 2 — Keyboard Input](#partie-2--keyboard-input)
  - [Partie 3 — Graphics & Obstacles](#partie-3--graphics--obstacles)
  - [Partie 3Red / Partie 3Red_Unit — Memory Fills](#partie-3red--partie-3red_unit--memory-fills)
  - [Partie 4 — Circular Queue (File)](#partie-4--circular-queue-file)
  - [Niveau 1 — Single-Cell Snake](#niveau-1--single-cell-snake)
  - [Niveau 2 — Full Snake (Final Version)](#niveau-2--full-snake-final-version)
- [Color Legend](#color-legend)
- [Memory Layout](#memory-layout)

---

## Overview

This project was built step by step, starting from basic RISC-V concepts (loops, syscalls, I/O) and progressively assembling them into a complete, playable Snake game. The final playable versions are:

| File | Description |
|---|---|
| `Final_Niveau1.s` | Snake game where the snake is a **single cell** |
| `Final_Niveau2.s` | Snake game where the snake is a **growing body** (full version) |

The other files (`Partie1` through `Partie4`, `Partie3Red`, `Partie3Red_Unit`) are the intermediate building blocks and test harnesses used during development.

---

## Project Structure

```
├── Final_Partie1.s          # Basic loop & print (learning syscalls)
├── Final_Partie2.s          # Keyboard input reading via memory-mapped I/O
├── Final_Partie3.s          # Graphics engine + obstacle creation & display
├── Final_Partie3Red.s       # Memory fill test (full image, red)
├── Final_Partie3Red_Unit.s  # Memory fill test (single unit, red)
├── Final_Partie4.s          # Circular queue (file) implementation & tests
├── Final_Niveau1.s          # ▶ Playable game — single-cell snake
└── Final_Niveau2.s          # ▶ Playable game — growing snake (final)
```

---

## How to Run

1. Download and open **[RARS](https://github.com/thomasernet/rars)** (RISC-V Assembler and Runtime Simulator).
2. Open one of the two playable files:
   - `Final_Niveau1.s` for the single-cell version.
   - `Final_Niveau2.s` for the full growing-snake version.
3. **Enable the bitmap display plugin** in RARS: go to `Tools → Bitmap Display` and set it up with the following parameters:

   | Parameter | Value |
   |---|---|
   | Unit width (pixels) | 32 |
   | Unit height (pixels) | 32 |
   | Image width (pixels) | 512 |
   | Image height (pixels) | 512 |
   | Base address for display | `0x10040000` |

4. Run the program. The snake will appear in the top-left corner of the arena.

---

## Controls

| Key | Direction |
|---|---|
| `z` | Up |
| `s` | Down |
| `q` | Left |
| `d` | Right |

The game ends when the snake collides with a wall or an internal obstacle, printing **"Jeu terminé!"** to the console.

---

## Architecture & Key Concepts

### Image & Unit System

The arena is a **512 × 512 pixel** image, subdivided into a grid of **32 × 32 pixel** units (cells). This gives a playable grid of **16 × 16 units**. Each unit is represented by a single 4-byte integer in memory, whose value encodes its color. The key functions that manage this are:

- **`I_coordToAdresse`** — converts a grid coordinate `(x, y)` into the corresponding memory address using the formula: `address = firstAddress + (x + y × width) × 4`.
- **`I_adresseToCoord`** — does the inverse: extracts `x` and `y` from a memory address using integer division and remainder by the grid width.
- **`I_plot`** — writes a color value at a given `(x, y)` coordinate by combining the two functions above.

### Obstacle Management

Obstacles are stored in a dynamically allocated array of memory addresses (one per obstacle cell). The array contains:

- The **border walls**: all cells on the top, bottom, left, and right edges of the arena.
- A small number of **randomly placed internal obstacles**, generated using the RARS random syscall (`a7 = 42`).

The function `comparer_obstacles` performs a linear search through this array to check whether a given pixel address belongs to an obstacle, which is used for both food placement and collision detection.

### Snake as a Circular Queue

In **Niveau 2**, the snake's body is represented as a **circular queue (file)**. The first two words of the allocated array store the **head index** and **tail index**; the rest of the array stores the sequence of pixel addresses that make up the snake's body.

- **Moving**: a new head position is enqueued and the old tail is dequeued, so the snake "slides" forward.
- **Eating**: when the snake eats food, the tail is **not** dequeued — only the head advances — so the snake grows by one cell.
- **Wrapping**: when the head or tail index reaches the end of the array, it wraps back to index 2 (the first data slot), making it a true circular buffer.

The relevant functions are `augmentation_taille` (enqueue the new head), `effacer_serpent` + `F_defiler` (dequeue the tail), and `afficherSerpent` (iterate through the queue to draw every body cell in green).

### Game Loop

Both Niveau 1 and Niveau 2 share the same high-level loop structure:

```
LancerJeu:
    initialize arena, obstacles, food, snake

BoucleJeu:
    verifierClavier              → read input, move the snake
    verifierCollisionNourriture  → eat food? regenerate it, grow
    verifierCollisionObstacle    → hit a wall? game over
    (afficherSerpent)            → redraw the snake (Niveau 2 only)
    → repeat
```

---

## File-by-File Breakdown

### Partie 1 — Basics & Loops

`Final_Partie1.s` is a simple introductory program. It prints the integers from 1 to 10, with a 500 ms delay between each one, using basic RISC-V syscalls (print integer, print string, sleep).

### Partie 2 — Keyboard Input

`Final_Partie2.s` introduces **memory-mapped I/O** for reading keyboard input. It uses two special addresses:

- `RCR (0xffff0000)` — a control register that becomes non-zero when a key has been pressed.
- `RDR (0xffff0004)` — a data register that holds the ASCII code of the pressed key.

The program polls `RCR` in a loop, then reads `RDR` to increment, decrement, or exit a counter depending on whether `p`, `o`, or `x` was pressed.

### Partie 3 — Graphics & Obstacles

`Final_Partie3.s` is the core **graphics engine**. It implements the image/unit coordinate system (`I_creer`, `I_coordToAdresse`, `I_adresseToCoord`, `I_plot`) and the obstacle system (`O_creer`, `O_afficher`, `O_contient`). The `main` block at the bottom runs a quick integration test: it creates the arena, generates 5 obstacles, displays them in red, plots a blue pixel, and checks containment.

### Partie 3Red / Partie 3Red_Unit — Memory Fills

These two small programs are **test utilities**. They fill a region of the bitmap display memory with a solid red color by iterating through addresses 4 bytes at a time:

- `Final_Partie3Red.s` fills the **entire display** (`0x10010000` → `0x10050000`).
- `Final_Partie3Red_Unit.s` fills only a **single unit-sized block** (`0x10010000` → `0x10011000`), useful for verifying that the unit size and memory layout are correct.

### Partie 4 — Circular Queue (File)

`Final_Partie4.s` implements and tests the **circular queue** data structure that will later represent the snake's body. It provides:

| Function | Purpose |
|---|---|
| `F_creer` | Allocates the queue and sets the initial head/tail indices |
| `F_enfiler` | Enqueues a new element (adds to the tail) |
| `F_defiler` | Dequeues an element (advances the head) |
| `F_valeurIndice` | Returns the value at the *i*-th logical position in the queue |
| `F_contient` | Checks whether a given value exists anywhere in the queue |
| `F_lister` | Prints every element of the queue in order (head → tail) |

The `main` block runs a sequence of enqueue, dequeue, and query operations to validate the circular behavior.

### Niveau 1 — Single-Cell Snake

`Final_Niveau1.s` is the first **fully playable** version of the game. The snake is a single green cell whose memory address is stored in `position_serpent`. Movement is handled by directly manipulating this address:

- **Left / Right**: subtract or add 4 bytes (one unit horizontally).
- **Up / Down**: convert to coordinates, adjust `y`, and convert back.

Collision with food triggers a new food generation. Collision with an obstacle ends the game.

### Niveau 2 — Full Snake (Final Version)

`Final_Niveau2.s` is the **complete game**. The snake is now a full body managed by the circular queue from Partie 4. Key upgrades over Niveau 1:

- The snake **grows** when it eats food (the tail is not removed on that turn).
- The entire body is **redrawn each frame** in green by `afficherSerpent`.
- The old tail pixel is **erased** (painted black) each frame by `effacer_serpent`.
- Collision detection checks the **head of the queue** against obstacles and food, not just a single address.

---

## Color Legend

| Color | Hex Value | Represents |
|---|---|---|
| 🔴 Red | `0x00FF0000` | Walls & obstacles |
| 🔵 Blue | `0x000000FF` | Food |
| 🟢 Green | `0x0000FF00` | Snake body |
| ⚫ Black | `0x00000000` | Empty cell (background) |

---

## Memory Layout

| Address | Role |
|---|---|
| `0x10040000` | Start of the bitmap display buffer (set in RARS Bitmap Display plugin) |
| `0xFFFF0000` | `RCR` — keyboard control register (memory-mapped I/O) |
| `0xFFFF0004` | `RDR` — keyboard data register (memory-mapped I/O) |
| Heap | Dynamically allocated arrays for obstacles and the snake queue (via syscall `a7 = 9`) |
