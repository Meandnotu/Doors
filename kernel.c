static inline void outb(unsigned short port, unsigned char val) {
    __asm__ __volatile__ ("outb %0, %1" : : "a"(val), "Nd"(port));
}

static inline unsigned char inb(unsigned short port) {
    unsigned char val;
    __asm__ __volatile__ ("inb %1, %0" :"=a"(val) : "Nd"(port));
    return val;
}

static volatile char *video = (volatile char*) 0xB8000;
static int ligne = 0;
static int colonne = 0;


void update_cursor(int pos) {
    outb(0x3D4, 0x0F);                          // registre : octet bas de la position
    outb(0x3D5, (unsigned char)(pos & 0xFF));
    outb(0x3D4, 0x0E);                          // registre : octet haut de la position
    outb(0x3D5, (unsigned char)((pos >> 8) & 0xFF));
}

void scroll(void) {
    // 1) copier chaque ligne vers celle du dessus
    for (int i = 0; i < 3840; i++) {
        video[i] = video[i + 160];
    }

    // 2) effacer la dernière ligne
    for (int i = 3840; i < 4000; i += 2) {
        video[i] = ' ';
        video[i + 1] = 0x0F;
    }

    ligne = 24;
}

void putchar(char c) {
    if (c == '\n') {
        colonne = 0;
        ligne++;
    } else {
        int offset = (ligne * 80 + colonne) * 2;
        video[offset] = c;
        video[offset + 1] = 0x0F;
        colonne++;
    }

    if (colonne == 80) {
        colonne = 0;
        ligne++;
    }

    if (ligne == 25) {
        scroll();
    }

    update_cursor(ligne * 80 + colonne);
}

void print(const char *s) {
    int i = 0;
    while (s[i] != 0) {
        putchar(s[i]);
        i++;
    }
}


void kernel_main(void) {
    for (int i = 0; i < 4000; i += 2) {
        video[i] = ' ';
        video[i + 1] = 0x0F;
    }

    print("Hello from C\n");
    print("Ligne deux\n");

    for (int k = 0; k<30; k++){
        print("ligne\n");
    }
}
