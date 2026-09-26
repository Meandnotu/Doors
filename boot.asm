[BITS 16]
[ORG 0x7C00]

start:
    mov si, message

.boucle:
    lodsb
    cmp al, 0
    je fin
    mov ah, 0x0E
    int 0x10
    jmp .boucle

fin:
    jmp $

message: db "Hello World", 0

times 510-($-$$) db 0
dw 0xAA55