# Snake Game — x86 Assembly Edition

A graphical Snake game written in **32-bit x86 Assembly (MASM)**, combining Irvine32 with the Win32 API, Windows GDI, and arcade-style sound effects. Developed as a Computer Organization and Assembly Language (COAL) Open-Ended Lab project at FAST-NUCES Islamabad, Fall 2026.

The project demonstrates how a real-time graphical game can be implemented directly in assembly using coordinate arrays, timer-driven movement, collision detection, graphical rendering and file handling.

## Gameplay

<p align="center">
  <img src="docs/screenshots/gameplay.jpg" alt="Live Snake gameplay showing the snake, food, bonus food, obstacles and scoreboard" width="900">
</p>

## Features

- **Graphical game board:** 40 × 20 grid, bitmap sprites and a resizable window.
- **Progressive difficulty:** Every five normal foods, the game advances a level, adds up to two obstacles and reduces movement delay by 15 ms, down to 50 ms.
- **Food and bonus rewards:** Normal food awards 10 points and grows the snake by one segment. Golden bonus food appears after every five normal foods, expires after five seconds, awards 65 points and grows the snake by two segments over consecutive moves.
- **Three-life system:** Wall, obstacle and self-collisions reduce lives. If lives remain, the snake respawns at length three without losing score, level or obstacles.
- **Live scoreboard:** Score, high score, level, lives, snake length, elapsed time and bonus countdown.
- **Game states:** Start, pause/resume, exit confirmation, life lost, game over and replay.
- **Sound effects:** Five asynchronous WAV effects for food, bonus food and the three collision types.
- **Persistent high scores:** Save and load records via Irvine32 file routines.
- **Double-buffered rendering:** Draws the game onto a 1280 × 720 off-screen surface before presenting the frame.

## Screenshots

| Start screen | Pause screen |
| :---: | :---: |
| <img src="docs/screenshots/start-screen.jpg" alt="Ready-to-play screen" width="440"> | <img src="docs/screenshots/pause-screen.jpg" alt="Paused game with resume instruction" width="440"> |

| Life lost | Exit confirmation |
| :---: | :---: |
| <img src="docs/screenshots/life-lost.jpg" alt="Life-lost notification after collision" width="440"> | <img src="docs/screenshots/exit-confirmation.jpg" alt="Exit game confirmation" width="440"> |

| Game over | New high score |
| :---: | :---: |
| <img src="docs/screenshots/game-over.jpg" alt="Final game statistics" width="440"> | <img src="docs/screenshots/new-high-score.jpg" alt="Game-over statistics with a new high score" width="440"> |

These screenshots were extracted from the original project submission report.

## Technologies

| Technology | Purpose |
| --- | --- |
| x86 Assembly / MASM | Game logic, coordinate arrays, arithmetic and collision checks |
| Irvine32 | Random numbers, time measurement and high-score file I/O |
| Win32 API | Window creation, message dispatch, timers and keyboard input |
| Windows GDI / MSIMG32 | Bitmap rendering, sprite transparency and double buffering |
| Windows Multimedia (WinMM) | Asynchronous WAV playback via `PlaySoundA` |
| Visual Studio / MSBuild | Build and debugging |

## How it works

1. **Initialize:** Load the bitmap assets and saved high score, initialize the snake and create the game window.
2. **Handle input:** Process keyboard and window messages, prevent direct reverse movement and support pause/exit states.
3. **Advance game:** Timer messages measure elapsed active play time and move the snake after the configured movement delay.
4. **Check collisions and rewards:** Test the proposed head position against the boundaries, obstacles, body and food. Update score, length and remaining lives.
5. **Increase difficulty:** Generate obstacles and temporary bonus food after every five normal foods, increasing the level and movement speed.
6. **Render:** Draw the playing field, sprites, scoreboard and overlays into the memory buffer and scale the frame to the window.
7. **Persist score:** Write new records to `highscore.txt` in the working directory.

The snake is represented by parallel `snakeX` and `snakeY` arrays, with the head at index zero. Food and obstacles are placed in free grid cells.

## Controls

| Key | Action |
| --- | --- |
| Space / Enter | Start |
| W / Up arrow | Move up |
| A / Left arrow | Move left |
| S / Down arrow | Move down |
| D / Right arrow | Move right |
| P | Pause / resume |
| Esc | Open exit confirmation |
| Y / N | Confirm / cancel exit; replay / quit after game over |
| R | Restart after game over |

## Game rules

| Event | Effect |
| --- | --- |
| Normal food | +10 points, +1 segment |
| Bonus food | +65 points, +2 segments |
| Five normal foods | Next level, faster movement, up to two new obstacles, temporary bonus food |
| Collision | Lose one life; respawn if lives remain |
| All lives lost | End game and display final statistics |

## Setup and run

### Requirements

- Windows 10 or 11.
- Visual Studio with the **Desktop development with C++** workload, MSVC x86 tools, MASM and a Windows SDK. The supplied project uses platform toolset `v145` (Visual Studio 2026).
- The **Irvine32** library distribution, including `Irvine32.inc`, `SmallWin.inc`, `Irvine32.lib` and supporting files. The supplied project expects it at `C:\Irvine`.

Irvine32 is an external dependency and is not bundled with this repository.

### Build

1. Clone the repository or extract the ZIP.
2. Install the Irvine32 library in `C:\Irvine`, or configure the installed path as described in [build troubleshooting](docs/build.md).
3. Open `SnakeGame.slnx` in Visual Studio.
4. Select **Debug / x86** (Win32) in the toolbar.
5. In the project's **Debugging** properties, set the **Working Directory** to `$(ProjectDir)`.
6. Build with **Ctrl + Shift + B** and run with **Ctrl + F5**.
7. Press Space or Enter to start.

Keep the complete `assets/` folder beside `SnakeGame.asm` and the project file. The game expects the original relative paths, and its working directory must be writable to save high scores.

The application is Windows-specific. Refer to [build troubleshooting](docs/build.md) for linker settings, Irvine32 setup and local verification checks.

## Repository structure

```text
x86-assembly-snake-game/
├── README.md
├── .gitignore
├── SnakeGame.slnx
├── SnakeGame/
│   ├── SnakeGame.asm
│   ├── SnakeGame.vcxproj
│   ├── SnakeGame.vcxproj.filters
│   └── assets/
│       ├── background.bmp
│       ├── gameover.bmp
│       ├── snake_head.bmp
│       ├── snake_body.bmp
│       ├── food.bmp
│       ├── bonus.bmp
│       ├── obstacle.bmp
│       ├── heart.bmp
│       ├── food.wav
│       ├── bonus.wav
│       ├── wall.wav
│       ├── obstacle.wav
│       ├── self.wav
│       └── README.txt
└── docs/
    ├── build.md
    └── screenshots/
        ├── start-screen.jpg
        ├── gameplay.jpg
        ├── life-lost.jpg
        ├── pause-screen.jpg
        ├── exit-confirmation.jpg
        ├── game-over.jpg
        └── new-high-score.jpg
```

The source, solution, project configuration and original game assets are preserved. The game generates `highscore.txt` as needed; local high scores, executables and Visual Studio caches are excluded from version control.

## Learning outcomes

- Assembly procedures, register usage, arrays and indexed memory addressing.
- Real-time event handling and state management.
- Coordinate-based collision detection and randomized object placement.
- Native Windows graphics and multimedia integration.
- File handling and numerical conversion for persistent scores.

## Author

**Aftab Nafees** — BS Artificial Intelligence, FAST-NUCES Islamabad  
Computer Organization and Assembly Language (COAL) Open-Ended Lab, Fall 2026.
