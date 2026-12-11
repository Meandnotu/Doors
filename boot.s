
[BITS 32]

global _start

extern kernel_main
extern __bss_start
extern __bss_end

section .text

_start:
    ; Initialisation de la direction des chaînes
    cld

    ; Initialisation de la section .bss
    mov edi, __bss_start
    mov ecx, __bss_end
    sub ecx, edi

    xor eax, eax
    rep stosb

    ; Initialisation de la pile
    mov esp, stack_top

    ; Appel du noyau C
    call kernel_main

    ; Arrêt si kernel_main retourne
    cli
    hlt

section .bss

align 16

stack_bottom:
    resb 16384

stack_top:
