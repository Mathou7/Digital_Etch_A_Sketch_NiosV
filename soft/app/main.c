#include <unistd.h>

#include "system.h"
#include "altera_avalon_pio_regs.h"

#define NB_LED   10
#define DELAY_US 100000

int main(void)
{
    int i = 0;

    while (1)
    {
        IOWR_ALTERA_AVALON_PIO_DATA(PIO_0_BASE, 1 << i);
        usleep(DELAY_US);

        i++;
        if (i >= NB_LED)
            i = 0;
    }

    return 0;
}
