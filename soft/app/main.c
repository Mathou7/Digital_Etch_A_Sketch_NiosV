#include <stdio.h>
#include <stdint.h>
#include <unistd.h>

#include "system.h"
#include "altera_avalon_pio_regs.h"
#include "altera_avalon_i2c.h"

int main()
{
    ALT_AVALON_I2C_DEV_t *i2c_dev;
    uint8_t txbuffer[2];
    uint8_t rxbuffer[6];
    int16_t x, y, z;
    int led;

    i2c_dev = alt_avalon_i2c_open("/dev/i2c_0");
    alt_avalon_i2c_master_target_set(i2c_dev, 0x53);

    // Test Connexion
    txbuffer[0] = 0x00;
    alt_avalon_i2c_master_tx_rx(i2c_dev, txbuffer, 1, rxbuffer, 1, ALT_AVALON_I2C_NO_INTERRUPTS);
    printf("DEVID = 0x%02X\n", rxbuffer[0]);

    // Démarrage
    txbuffer[0] = 0x2D;
    txbuffer[1] = 0x08;
    alt_avalon_i2c_master_tx(i2c_dev, txbuffer, 2, ALT_AVALON_I2C_NO_INTERRUPTS);

    while (1)
    {
        // Lecture des 6 registres
        txbuffer[0] = 0x32;
        alt_avalon_i2c_master_tx_rx(i2c_dev, txbuffer, 1, rxbuffer, 6, ALT_AVALON_I2C_NO_INTERRUPTS);

        // Mise en forme
        x = (rxbuffer[1] << 8) + rxbuffer[0];
        y = (rxbuffer[3] << 8) + rxbuffer[2];
        z = (rxbuffer[5] << 8) + rxbuffer[4];

        IOWR_ALTERA_AVALON_PIO_DATA(PIO_1_BASE, (z < -128) ? 1 : 0);

        // Niveau à bulle
        led = (y + 256) * 10 / 512;
        if (led < 0) led = 0;
        if (led > 9) led = 9;

        IOWR_ALTERA_AVALON_PIO_DATA(PIO_0_BASE, 1 << led);
        usleep(50000);
    }

    return 0;
}
