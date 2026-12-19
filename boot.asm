[BITS 16]
[ORG 0x7C00]

start:
    mov ax, 0
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov sp, 0x7C00
    cld

    mov [boot_drive], dl
    push dx
    mov si, message

.boucle:
    lodsb
    cmp al, 0
    je verifier_edd     ; Une fois le message affiché, on vérifie la prise en charge d'EDD
    mov ah, 0x0E
    int 0x10
    jmp .boucle

verifier_edd:
    mov dl, [boot_drive]
    mov ah, 0x41
    mov bx, 0x55AA
    int 0x13
    jc erreur_edd

    cmp bx, 0xAA55
    jne erreur_edd

    test cx, 1
    jz erreur_edd

    jmp charger_disque

erreur_edd:
    mov si, message_edd
    call afficher
    jmp $

afficher:
    lodsb
    test al, al
    jz .fin

    mov ah, 0x0E
    int 0x10
    jmp afficher

.fin:
    ret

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

afficher_chiffre:
    mov bx, hex_table
    xlat
    mov ah, 0x0E
    int 0x10
    ret

message_edd: db "EDD non disponible", 0

charger_disque:
    pop dx
    mov byte [tentatives], 3

.lire:
    mov dl, [boot_drive]

    ; Restaurer le nombre de secteurs à lire
    mov word [dap+2], 20

    mov si, dap
    mov ah, 0x42
    int 0x13

    jnc bascule

    mov [erreur_bios], ah

    ; Échec : réinitialiser le lecteur
    xor ah, ah
    mov dl, [boot_drive]
    int 0x13

    dec byte [tentatives]
    jnz .lire

    jmp erreur_disque

erreur_disque:
    mov si, message_erreur
    call afficher
    jmp $                  ; boucle infinie : le programme s'arrête là

bascule:
    cli

    ; Activation de la ligne A20
    .attente1:
    in al, 0x64
    test al, 2
    jnz .attente1          ; attend que le contrôleur soit prêt (bit 1 = 0)
    mov al, 0xD1
    out 0x64, al

    .attente2:
    in al, 0x64
    test al, 2
    jnz .attente2 
    mov al, 0xDF
    out 0x60, al

        ; Vérification de la ligne A20
    push ax
    push bx
    push si
    push di
    push ds
    push es

    xor ax, ax
    mov ds, ax

    mov ax, 0xFFFF
    mov es, ax

    mov si, 0x0500
    mov di, 0x0510

    ; Sauvegarde des valeurs originales
    mov al, [ds:si]
    mov bl, al

    mov al, [es:di]
    mov bh, al

    ; Test d'indépendance des deux adresses
    mov byte [ds:si], 0x00
    mov byte [es:di], 0xFF

    cmp byte [ds:si], 0x00

    ; Restauration de la mémoire
    mov [ds:si], bl
    mov [es:di], bh

    pop es
    pop ds
    pop di
    pop si
    pop bx
    pop ax

        jne erreur_a20

    mov si, message_a20_ok
    call afficher
    jmp continuer

erreur_a20:
    mov si, message_a20_erreur
    call afficher
    jmp $

continuer:
    lgdt [gdt_descriptor]
    mov eax, cr0
    or eax, 0x1
    mov cr0, eax
    jmp 0x08:protected_mode_start


[BITS 32]
protected_mode_start:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    jmp 0x7E00


gdt_start:

; Descripteur nul (obligatoire)
    dd 0x0
    dd 0x0

; Descripteur de code
    dw 0xFFFF       ; Limite (bits 0-15)
    dw 0x0          ; Base (bits 0-15)
    db 0x0          ; Base (bits 16-23)
    db 0x9A         ; Access byte (code)
    db 0xCF         ; Flags + Limite (bits 16-19)
    db 0x0          ; Base (bits 24-31)

; Descripteur de données
    dw 0xFFFF       ; Limite (bits 0-15)
    dw 0x0          ; Base (bits 0-15)
    db 0x0          ; Base (bits 16-23)
    db 0x92         ; Access byte (données)
    db 0xCF         ; Flags + Limite (bits 16-19)
    db 0x0          ; Base (bits 24-31)
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

message: db "Hello World", 0
message_erreur: db "Erreur disque : 0x", 0
message_a20_ok: db "A20 active", 0
message_a20_erreur: db "Erreur A20", 0
hex_table: db "0123456789ABCDEF"
boot_drive: db 0
tentatives: db 0
erreur_bios: db 0

align 4
dap:
    db 0x10             ; Taille du paquet (16 octets)
    db 0x00             ; Réservé
    dw 20               ; Nombre de secteurs à lire
    dw 0x7E00           ; Offset de destination
    dw 0x0000           ; Segment de destination
    dq 1                ; LBA de départ

times 510-($-$$) db 0
dw 0xAA55
