September 26th, 2026:
- install nasm and qemu
- print Hello World

September 28th, 2026:
- turn into protect mode
- create the GDT

September 30th, 2026:
- made the A20 lines

October 4th, 2026:
- charge disk
- Install WSL
- Bridge between ASM and C
- kernel.c
- linker script
- compile string
- Modify the bootloader

October 10th, 2026:
- create a Makefile file
- correct the cursor position
- Fixed the dh/dx order before int 0x13 (pop dx, then mov dh, 0)
- Initialized ds, es, ss and sp at the start of the bootloader
- Added cld before using lodsb
- Added disk read error check (jc) and tested it with an invalid sector count
- Added volatile to the video pointer in kernel.c
- Increased disk read to 20 sectors and added a kernel size check in the Makefile
- Loaded fs and gs with the data selector in protected mode

October 11th, 2026:
- Fixed A20 comment (status register bit 1, not bit 2)
- Added putchar(), print() and screen scrolling in kernel.c
- Moved to Debian on WSL, using i686-linux-gnu-gcc

November 22, 2026:
- Implemented VGA text-mode output, cursor management and scrolling.
- Created hexadecimal output with print_hexa().
- Implemented PS/2 keyboard input through port polling.
- Tested keyboard scancodes in QEMU with AZERTY layout.
- Started designing scancode-to-character mapping tables.
- Planned Shift handling for uppercase characters.

November 27, 2026
- Continued development of the keyboard input system in kernel.c.
- Implemented and tested PS/2 keyboard input handling.
- Configured AZERTY keyboard mapping and Shift handling.
- Implemented Caps Lock toggling and keyboard LED synchronization.
- Fixed Backspace cursor positioning and character deletion.
- Identified a limitation with Backspace being able to erase the shell prompt (>> ).
- Started implementing prompt protection using a global prompt_col variable.
- Worked on making delete_char() respect the start of user input rather than allowing deletion of the prompt.

November 28, 2026
- Continued implementing PS/2 keyboard input handling.
- Expanded the AZERTY keyboard mapping with special characters and symbols.
- Added CP437 character codes for non-ASCII characters, including °, ¨, £, µ, and §.
- Worked on Shift-dependent character mappings and keyboard layout consistency.
- Continued debugging and refining the keyboard scancode table.

December 11, 2026
Bootloader — Kernel Loading Improvements
Changes made
- Added an EDD (Extended Disk Drive) compatibility check.
- Introduced a DAP (Disk Address Packet) for LBA disk reads.
- Replaced CHS disk reading (AH = 0x02) with LBA reading (AH = 0x42).
- Preserved the BIOS boot drive number (DL).
- Added an error message in case of disk read failure.
Tests performed
- Rebuilt the project using make clean && make.
- Successfully launched Doors using QEMU (make run).
- Verified that the OS boots correctly after the changes.
Result: All performed tests passed successfully.
Next steps
- Verify that the A20 line is actually enabled after initialization.
- Gradually improve the protected-mode transition.