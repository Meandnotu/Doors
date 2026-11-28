CC = i686-linux-gnu-gcc
OBJCOPY = i686-linux-gnu-objcopy
CFLAGS = -std=gnu99 -ffreestanding -fno-pie -fno-stack-protector

all: disk.img

# Bootloader (binaire brut, 512 octets)
boot.bin: boot.asm
	nasm -f bin $< -o $@

# Point d'entrée asm 32 bits (objet à lier avec le C)
boot.o: boot.s
	nasm -f elf32 $< -o $@

# Noyau C
kernel.o: kernel.c
	$(CC) $(CFLAGS) -c $< -o $@

# Édition de liens (boot.o en premier)
kernel.elf: boot.o kernel.o linker.ld
	$(CC) -T linker.ld -o $@ $(CFLAGS) -nostdlib boot.o kernel.o -lgcc

# ELF -> binaire brut
kernel.bin: kernel.elf
	$(OBJCOPY) -O binary $< $@
	@[ $$(stat -c %s $@) -le 10240 ] || (echo "Error, something wrong append" && false)

# Image disque : bootloader suivi du noyau, complétée à 64 Ko
# pour que le BIOS puisse lire les secteurs demandés
disk.img: boot.bin kernel.bin
	cat boot.bin kernel.bin > $@
	truncate -s 64K $@

run: disk.img
	qemu-system-i386 -drive format=raw,file=disk.img

clean:
	rm -f *.bin *.o *.elf disk.img

.PHONY: all run clean
