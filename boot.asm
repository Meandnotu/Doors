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

    push dx                ; on sauvegarde dl (numéro de disque, donné par le BIOS) pour plus tard
    mov si, message

.boucle:
    lodsb
    cmp al, 0
    je verifier_edd     ; Une fois le message affiché, on vérifie la prise en charge d'EDD
    mov ah, 0x0E
    int 0x10
    jmp .boucle

verifier_edd:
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

message_edd: db "EDD non disponible", 0

charger_disque:
    pop dx                 ; Récupération du numéro de disque BIOS

    mov si, dap            ; Adresse du paquet DAP
    mov ah, 0x42           ; Fonction BIOS : lecture LBA
    int 0x13               ; Lecture du disque

    jc erreur_disque       ; Erreur si la lecture échoue
    jmp bascule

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
message_erreur: db "Erreur lors de la lecture du disque", 0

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
