[BITS 16]
[ORG 0x7C00]

start:
    mov si, message

.boucle:
    lodsb
    cmp al, 0
    je bascule
    mov ah, 0x0E
    int 0x10
    jmp .boucle

bascule:
    cli

    ; Activation de la ligne A20
    .attente1:
    in al, 0x64
    test al, 2
    jnz .attente1          ; attend que le contrôleur soit prêt (bit 2 = 0)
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
    mov edi, 0xB8000

.boucle32:
    lodsb
    cmp al, 0
    je fin32
    mov byte [edi], al
    mov byte [edi+1], 0x0F
    add edi, 2
    jmp .boucle32

fin32:
    jmp $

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

times 510-($-$$) db 0
dw 0xAA55
