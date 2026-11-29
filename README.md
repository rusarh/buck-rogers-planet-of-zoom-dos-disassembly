# Buck Rogers: Planet of Zoom (IBM PC / MS-DOS) — Annotated Disassembly

Cleaned-up and structured x86 assembly disassembly of the 1984 IBM PC port of Sega's pseudo-3D rail shooter **Buck Rogers: Planet of Zoom** (originally released in Japanese arcades as *Zoom 909*, and sometimes mistakenly referred to as *"Planet of Doom"*).

## Credits & Project History
* **Original Arcade & PC Port:** SEGA Enterprises (1982 / 1984)
* **Original Disassembly:** Miroslav Nemecek (https://github.com/Panda381/DOS-Progs/tree/main/HRY/ZOOM) — initial reverse-engineering and code commentary.
* **Cleanup & Maintenance:** RuSt (https://github.com) (2026) — translated code comments into English, formatted the source, set up the build process.

## Project Structure
* `src/` — Disassembled x86 assembly source files
* `docs/` — Memory map, data structures, and technical notes
* `tools/` — Build scripts and helper utilities
* **Graphics:** CGA (4-color)
> *Note: This repository is based on publicly available disassembly files.*

## Building
1. Run `dosbox.cmd` to launch the DOSBox environment.
2. Execute `MAKE.BAT` inside DOSBox to assemble the source files.

## Legal & Disclaimer
*Buck Rogers* is a registered trademark of The Dille Family Trust. *Planet of Zoom* is a trademark of SEGA Corporation. 
