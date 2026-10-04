void kernel_main(void) {
    char *video = (char*) 0xB8000;
    const char *message= "Hello from C";
    int i = 0;

    while (message[i]!='\0')
    {
        video[i * 2] = message[i];
        video[i * 2 + 1] = 0x0F;
        i++;
    }
    
}