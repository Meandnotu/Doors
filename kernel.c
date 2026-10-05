void kernel_main(void) {
    char *video = (char*) 0xB8000;

    for (int i = 0; i < 4000; i += 2) {
        video[i] = ' ';
        video[i + 1] = 0x0F;
    }
    
    const char *message= "Hello from C";
    int i = 0;

    while (message[i]!='\0')
    {
        video[i * 2] = message[i];
        video[i * 2 + 1] = 0x0F;
        i++;
    }
    
}
