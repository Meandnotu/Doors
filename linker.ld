
ENTRY(_start)

SECTIONS
{
    . = 0x7E00;

    .text :
    {
        *(.text*)
    }

    .rodata :
    {
        *(.rodata*)
    }

    .data :
    {
        *(.data*)
    }

    .bss (NOLOAD) :
    {
        . = ALIGN(16);
        __bss_start = .;

        *(COMMON)
        *(.bss*)

        . = ALIGN(16);
        __bss_end = .;
    }
}
