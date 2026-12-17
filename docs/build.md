# Build and troubleshooting

The original solution, project configuration, assembly source and assets are unchanged. The project relies on an external Irvine32 installation and the 32-bit MASM toolchain.

## Visual Studio configuration

Open `SnakeGame.slnx`. Select **Debug / x86**. The solution refers to the inner `SnakeGame/SnakeGame.vcxproj` project. If your IDE does not recognize the solution format, open that existing project directly or add it to a new solution.

Install the **Desktop development with C++** workload, x86 build tools, Windows SDK and the Irvine32 distribution. The original project uses MSVC platform toolset `v145`. If an older IDE does not have that toolset, retarget locally to an available compatible toolset and test.

Verify the following project properties for **Debug / Win32**:

| Property | Original or required setting |
| --- | --- |
| General → Platform Toolset | `v145` (or locally installed compatible toolset) |
| Microsoft Macro Assembler → General → Include Paths | `C:\Irvine` |
| Linker → General → Additional Library Directories | `C:\Irvine` |
| Linker → System → SubSystem | Console (/SUBSYSTEM:CONSOLE) |
| Linker → Input → Additional Dependencies | `Irvine32.lib;kernel32.lib;user32.lib;gdi32.lib;msimg32.lib` |
| Debugging → Working Directory | `$(ProjectDir)` |

If you installed Irvine32 elsewhere, replace both Irvine paths in your **local** configuration. The source already declares `INCLUDELIB winmm.lib` for Windows audio playback.

The original project imports MASM build customizations and includes `SnakeGame.asm` as a MASM item. If necessary, verify **Build Dependencies → Build Customizations → masm** and the source file item type.

The `assets` folder is relative to the working directory, not necessarily the compiled executable's directory. If launching the executable independently, place a copy of `assets` alongside it and launch using that directory as the working directory.

## Common problems

| Problem | What to check |
| --- | --- |
| Irvine32.inc / SmallWin.inc not found | Install the complete external Irvine32 distribution and check the MASM include path. |
| Irvine32.lib not found | Verify the linker library directory. |
| Toolset not found | Install the required toolset or retarget Debug/Win32 locally. |
| Unresolved external symbols | Verify Irvine32, Windows SDK libraries, MASM settings and Win32 architecture. |
| Game fails to initialize | Confirm that all original asset files are accessible in the `assets` directory under the working directory. |
| Sound effects do not play | Check the five WAV files, working directory, WinMM dependency and system sound output. |
| High score does not save | Use a writable working directory. |
| Architecture mismatch | Select Win32/x86, not x64. |

## Assignment configuration

The supplied version uses custom graphical confirmation panels (`USE_NATIVE_CONFIRM EQU 0`) rather than the optional Irvine32 native confirmation dialogs. The original value remains unchanged.

## Verification checklist

- [ ] Build Debug / Win32 successfully from the preserved source.
- [ ] Launch the graphical window, verify assets and start a game.
- [ ] Test WASD and arrow keys, normal and bonus food.
- [ ] Test difficulty progression and collision/resurrection behavior.
- [ ] Check the five WAV effects.
- [ ] Pause, resume, confirm/cancel exit and restart after game over.
- [ ] Confirm a new record is saved and reloaded on the next launch.

Do not commit the generated build output or `highscore.txt`.
