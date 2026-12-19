Date : September 26th, 2026:
- install nasm and qemu
- print Hello World

Date : September 28th, 2026:
- turn into protect mode
- create the GDT

Date : September 30th, 2026:
- made the A20 lines

Date : October 4th, 2026:
- charge disk
- Install WSL
- Bridge between ASM and C
- kernel.c
- linker script
- compile string
- Modify the bootloader

Date : October 10th, 2026:
- create a Makefile file
- correct the cursor position
- Fixed the dh/dx order before int 0x13 (pop dx, then mov dh, 0)
- Initialized ds, es, ss and sp at the start of the bootloader
- Added cld before using lodsb
- Added disk read error check (jc) and tested it with an invalid sector count
- Added volatile to the video pointer in kernel.c
- Increased disk read to 20 sectors and added a kernel size check in the Makefile
- Loaded fs and gs with the data selector in protected mode

Date : October 11th, 2026:
- Fixed A20 comment (status register bit 1, not bit 2)
- Added putchar(), print() and screen scrolling in kernel.c
- Moved to Debian on WSL, using i686-linux-gnu-gcc

Date : November 22, 2026:
- Implemented VGA text-mode output, cursor management and scrolling.
- Created hexadecimal output with print_hexa().
- Implemented PS/2 keyboard input through port polling.
- Tested keyboard scancodes in QEMU with AZERTY layout.
- Started designing scancode-to-character mapping tables.
- Planned Shift handling for uppercase characters.

Date : November 27, 2026
- Continued development of the keyboard input system in kernel.c.
- Implemented and tested PS/2 keyboard input handling.
- Configured AZERTY keyboard mapping and Shift handling.
- Implemented Caps Lock toggling and keyboard LED synchronization.
- Fixed Backspace cursor positioning and character deletion.
- Identified a limitation with Backspace being able to erase the shell prompt (>> ).
- Started implementing prompt protection using a global prompt_col variable.
- Worked on making delete_char() respect the start of user input rather than allowing deletion of the prompt.

Date : November 28, 2026
- Continued implementing PS/2 keyboard input handling.
- Expanded the AZERTY keyboard mapping with special characters and symbols.
- Added CP437 character codes for non-ASCII characters, including °, ¨, £, µ, and §.
- Worked on Shift-dependent character mappings and keyboard layout consistency.
- Continued debugging and refining the keyboard scancode table.

Date : December 11, 2026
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

Date : December 19, 2026
1. Correction de afficher_hex
Correction d'un problème dans la gestion de la pile (stack).

L'ordre des instructions push et pop était incorrect : à cause du fonctionnement LIFO (Last In, First Out), la valeur de BX était récupérée à la place de celle de AX.

La fonction a été corrigée :
afficher_hex:
    push ax
    push bx

    mov bl, al
    shr al, 4
    call afficher_chiffre

    mov al, bl
    and al, 0x0F
    call afficher_chiffre

    pop bx
    pop ax
    ret


Un test avec la valeur 0xAB a confirmé que les deux caractères hexadécimaux s'affichent correctement.
2. Affichage dynamique des erreurs BIOS
Mise en place de la variable erreur_bios afin de conserver le code d'erreur renvoyé par le BIOS lors d'un échec de lecture du disque.

Lorsqu'une lecture échoue, le registre AH contient le code d'erreur. Celui-ci est sauvegardé avant la réinitialisation du lecteur.
.lire:
    mov dl, [boot_drive]
    mov word [dap+2], 20
    mov si, dap
    mov ah, 0x42
    int 0x13

    jnc bascule

    mov [erreur_bios], ah

    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    dec byte [tentatives]
    jnz .lire

    jmp erreur_disque


La routine erreur_disque affiche désormais le code réellement enregistré :
erreur_disque:
    mov si, message_erreur
    call afficher

    mov al, [erreur_bios]
    call afficher_hex

    jmp $


Un test artificiel avec 0xAB a permis de valider l'affichage. Les instructions de simulation ont ensuite été retirées.
3. Vérification du code sur GitHub
Consultation de la version de boot.asm présente sur le dépôt GitHub.

Vérifications effectuées :
- La fonction afficher_hex contient la correction de la pile.
- Le code d'erreur BIOS est sauvegardé dans erreur_bios.
- Le mécanisme de trois tentatives de lecture est conservé.
- Le compteur de secteurs du DAP est réinitialisé avant chaque tentative.
- La simulation d'erreur a bien été retirée.
4. État actuel
Les corrections ont été intégrées au code. L'affichage hexadécimal fonctionne avec la valeur de test 0xAB.

Le chargeur conserve également ses mécanismes de détection EDD, d'activation de l'A20 et de gestion des erreurs de lecture.
5. Prochaines étapes
1. Recompiler le projet.
2. Tester un démarrage normal, sans simulation d'erreur.
3. Vérifier que le noyau est correctement chargé.
4. Tester le comportement lors d'une véritable erreur de lecture disque.
5. Vérifier que le code d'erreur BIOS affiché correspond bien à celui renvoyé par le BIOS.