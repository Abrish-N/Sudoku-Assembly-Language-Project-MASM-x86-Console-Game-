# Sudoku Assembly Language Project (MASM x86 Console Game)

A console-based Sudoku game written in 32-bit MASM assembly using the Irvine32 library. It includes a built-in puzzle and its solution, single-player and two-player modes, scoring, and a high-score file.

## Features

- Single-player and two-player game modes
- Console display of the 9x9 board, with empty cells shown as dots
- Points for correct answers and deductions for incorrect answers
- High-score display and persistence in `highscore.txt`
- In-game rules screen

The game checks each entered value against the solution built into the source. It is designed around this one puzzle rather than generating or validating arbitrary Sudoku puzzles.

## Requirements

- Windows
- 32-bit Microsoft Macro Assembler (MASM) and linker
- The Irvine32 library, with its include and library paths configured for your build environment

The Irvine32 library and build tools are not included in this repository.

## Build and run

Build `sudoko.asm` as a 32-bit MASM console application in an environment configured for Irvine32 (for example, a Visual Studio Developer Command Prompt with the Irvine32 files available). Link against `Irvine32.lib` and the Windows system libraries required by your Irvine32 setup, then run the resulting executable.

At the menu, choose single-player, two-player, show high score, show rules, or exit. During a game, enter a row from 1 to 9; enter `0` at the row prompt to end the game. Then enter a column and a digit, each from 1 to 9.

The game creates or updates `highscore.txt` in its current working directory when a new high score is saved.

## Source

- `sudoko.asm` — main MASM source file

Temporary build outputs and the older `sudoko.temp.asm` file are not needed to build from the main source.
