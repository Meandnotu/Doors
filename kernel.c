static inline void outb(unsigned short port, unsigned char val) {
    __asm__ __volatile__ ("outb %0, %1" : : "a"(val), "Nd"(port));
}

static inline unsigned char inb(unsigned short port) {
    unsigned char val;
    __asm__ __volatile__ ("inb %1, %0" :"=a"(val) : "Nd"(port));
    return val;
}

// Écriture dans les registres VGA

void vga_write_register(unsigned short port, unsigned char index, unsigned char value) {
    outb(port, index);
    outb(port + 1, value);
}
void vga_load_glyph(unsigned char index, const unsigned char *glyph){
    unsigned char old_seq2;
    unsigned char old_seq4;

    unsigned char old_gc4;
    unsigned char old_gc5;
    unsigned char old_gc6;
}


void keyboard_wait_write(void){
    while(inb(0x64)&0x02){
    }
}

void keyboard_set_leds(unsigned char leds){
    //Demander le modification des LED
    keyboard_wait_write();
    outb(0x60, 0xED);

    //Attendre l'acquittement du clavier
    while (!(inb(0x64) & 0x01)){
    }

    unsigned char response = inb(0x60);

    if (response != 0xFA){
        return;
    }

    //Envoyer le nouvel état des LED
    keyboard_wait_write();
    outb(0x60, leds);
}

unsigned char keyboard_read(void){
    while ((inb(0x64)&1)==0){
    }
    return inb(0x60);
}



static volatile char *video = (volatile char*) 0xB8000;
static int ligne = 0;
static int colonne = 0;
int prompt_col = 0;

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

void putchar(unsigned char c) {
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

void print_hex(unsigned char value){
    char hex[]="0123456789ABCDEF";

    putchar('0');
    putchar('x');

    putchar(hex[value >> 4]);
    putchar(hex[value & 0x0F]);

}

void print(const char *s) {
    int i = 0;
    while (s[i] != 0) {
        putchar((unsigned char) s[i]);
        i++;
    }
}

void delete_char(void){
    if (colonne > prompt_col) {
        colonne--;

        int offset = (ligne * 80 + colonne) * 2;

        video[offset] = ' ';
        video[offset + 1] = 0x0F;

        update_cursor(ligne * 80 + colonne);
    }
}

//Symbols
unsigned char diaeresis[16] = {
    0x00,
    0x00,
    0x00,
    0x00,
    0x24,
    0x24,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00
};

unsigned char keyboard_map[128]={
    [0x10]='a',
    [0x11]='z',
    [0x12]='e',
    [0x13]='r',
    [0x14]='t',
    [0x15]='y',
    [0x16]='u',
    [0x17]='i',
    [0x18]='o',
    [0x19]='p',
    [0x1E]='q',
    [0x1F]='s',
    [0x20]='d',
    [0x21]='f',
    [0x22]='g',
    [0x23]='h',
    [0x24]='j',
    [0x25]='k',
    [0x26]='l',
    [0x27]='m',
    [0x2C]='w',
    [0x2D]='x',
    [0x2E]='c',
    [0x2F]='v',
    [0x30]='b',
    [0x31]='n',

    //Special charactère
    [0x02]='&',
    [0x03]=0x82, //é
    [0x04]='"',
    [0x05]='\'',
    [0x06]='(',
    [0x07]='-',
    [0x08]=0x8A, //è
    [0x09]='_',
    [0x0A]=0x87, //ç
    [0x0B]=0x85, //à
    [0x0C]=')',
    [0x0D]='=',
    [0x1A]='^',
    [0x1B]='$',
    [0x28]=0x97, //ù
    [0x2B]='*',
    [0x32]=',',
    [0x33]=';',
    [0x34]=':',
    [0x35]='!',

};
unsigned char keyboard_map_shift[128] = {
    [0x10]='A',
    [0x11]='Z',
    [0x12]='E',
    [0x13]='R',
    [0x14]='T',
    [0x15]='Y',
    [0x16]='U',
    [0x17]='I',
    [0x18]='O',
    [0x19]='P',
    [0x1E]='Q',
    [0x1F]='S',
    [0x20]='D',
    [0x21]='F',
    [0x22]='G',
    [0x23]='H',
    [0x24]='J',
    [0x25]='K',
    [0x26]='L',
    [0x27]='M',
    [0x2C]='W',
    [0x2D]='X',
    [0x2E]='C',
    [0x2F]='V',
    [0x30]='B',
    [0x31]='N',

    //Special charactère
    [0x02]= '1',
    [0x03]= '2',
    [0x04]='3',
    [0x05]='4',
    [0x06]='5',
    [0x07]='6',
    [0x08]='7',
    [0x09]='8',
    [0x0A]='9', 
    [0x0B]='0', 
    [0x0C]=0xF8,
    [0x0D]='+',
    [0x1A]=0xF9, //¨
    [0x1B]=0x9C, //£
    [0x28]='%', 
    [0x2B]=0xE6,
    [0x32]='?',
    [0x33]='.',
    [0x34]='/',
    [0x35]=0xF5, //§
};

void kernel_main(void) {
    for (int i = 0; i < 4000; i += 2) {
        video[i] = ' ';
        video[i + 1] = 0x0F;
    }

    print("Hello, this is Doors\n");
    print("My own OS\n\n");
    print(">>");
    prompt_col = colonne;

    int shift_left = 0;
    int shift_right = 0;
    int caps_lock = 0;
    unsigned char c;
    
    keyboard_set_leds(0x00);

    while(1) {
        unsigned char scancode = keyboard_read();

        //Touches spéciales
        if (scancode == 0x2A) {
            shift_left = 1;
        }
        if (scancode == 0xAA) {
            shift_left = 0;
        }
        if (scancode == 0x36) {
            shift_right = 1;
        }
        if (scancode == 0xB6) {
            shift_right = 0;
        }
        if (scancode == 0x0E){
            delete_char();
            continue;
        }
        if (scancode & 0x80) {
            continue;
        }
        if (scancode == 0x3A) {
            caps_lock = !caps_lock;
            keyboard_set_leds(caps_lock ? 0x04 : 0x00);
            continue;
        }
        if (scancode == 0x39)
        {
            print(" ");
            continue;
        }
        

        int uppercase = caps_lock ^ (shift_left || shift_right);



        if (uppercase) {
            c = keyboard_map_shift[scancode];
        } else {
            c = keyboard_map[scancode];
        }

        if (c != 0){
            putchar(c);
        }
    }
}

