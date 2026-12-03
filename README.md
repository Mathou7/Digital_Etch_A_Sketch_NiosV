# 🤖 TP FPGA Avancé  #

<img width="1080" height="720" alt="FPGA" src="https://github.com/user-attachments/assets/7c169b1f-f641-46bb-b76f-ad23c4d37da1" />

### 
Soft-processeur Nios V/m sur Cyclone V (5CSEBA6U23I7), Quartus Prime 24.1 

[![Quartus](https://img.shields.io/badge/Quartus-v24.1-green.svg)](#versions)
[![Version Projet](https://img.shields.io/badge/Version-1.0-blue.svg)](#outils)
[![Status](https://img.shields.io/badge/status-Terminé-green.svg)](#)

> Réalisation en 6 séances de TP d'un "écran magique" avec de multiples options comme le reset de la page ou la possibilité de lever le stylo

👥 Équipe : 
- BIBENS Mathis
- GRAVE Yanis

---



## 1. Hello, world!

```c
#include <stdio.h>

int main(void)
{
    printf("Hello, world!\n");
    return 0;
}
```

Sortie dans `juart-terminal` :

<img width="685" height="179" alt="Capture d&#39;écran 2026-11-30 105228" src="https://github.com/user-attachments/assets/71793411-fa1a-41de-87ec-432461636ecf" />

## 2. Chenillard

```c
#include <unistd.h> // for usleep

#include "system.h"
#include "altera_avalon_pio_regs.h"

int main(void)
{
    int i = 0;

    while (1)
    {
        IOWR_ALTERA_AVALON_PIO_DATA(PIO_0_BASE, 1 << i);
        usleep(100000);

        i++;
        if (i >= 10)
            i = 0;
    }

    return 0;
}
```

Vidéo : 

https://github.com/user-attachments/assets/e3675527-8723-4d07-8105-db800d9b51f6

## 3. Niveau à bulle

Code : [`soft/app/main.c`](soft/app/main.c)

```c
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

        // Niveau à bulle
        led = (y + 256) * 10 / 512;
        if (led < 0) led = 0;
        if (led > 9) led = 9;

        IOWR_ALTERA_AVALON_PIO_DATA(PIO_0_BASE, 1 << led);
        usleep(50000);
    }

    return 0;
}

```

Modifications matérielles :
- Ajout d'un contrôleur **Avalon I2C (Master)** dans Platform Designer (IRQ reliée au processeur).
- Ajout des ports I2C dans le VHDL (`io_i2c_scl`, `io_i2c_sda`, `o_i2c_ncs`, `o_i2c_sdo`) et des pins dans le `.qsf`.

Fonctionnement :
- L'ADXL345 est lu en I2C à l'adresse `0x53` (SDO à 0). Le registre `DEVID` renvoie bien `0xE5`.
- Le bit `Measure` du registre `POWER_CTL` (`0x2D`) est mis à 1 pour démarrer les mesures.
- Les 6 registres `DATAX0` à `DATAZ1` sont lus en une seule transaction.
- En mode par défaut (±2 g, 10 bits), 1 g correspond à environ 256 LSB. L'axe Y varie donc entre -256 et +256 et est converti en numéro de LED : `led = (y + 256) * 10 / 512`.

Vidéo :

https://github.com/user-attachments/assets/7838ad51-85eb-4d57-b7b9-1924680ae9c5

## 4. Le retour de l'écran magique

Intégration du télécran de mineure ([Digital_Etch_A_Sketch_Project](https://github.com/Mathou7/Digital_Etch_A_Sketch_Project)) dans le projet Nios V. Le Nios V lit l'accéléromètre et envoie un signal d'effacement au télécran quand la carte est retournée.

### Platform Designer
- Ajout d'un PIO de sortie de 1 bit (`pio_1`). C'est le seul lien entre le logiciel (accéléromètre) et le matériel (écran).

<img width="1033" height="716" alt="Capture d&#39;écran 2026-12-02 173315" src="https://github.com/user-attachments/assets/c054f9fe-9bc9-43e5-8ca6-f57402d49950" />

### VHDL

- `telecran.vhd` : ajout d'une entrée `i_clear`.
  - `i_clear` vient du domaine 50 MHz du Nios V alors que le télécran fonctionne à 27 MHz. Il est donc synchronisé par 2 bascules (`r_clear_sync`) pour éviter la métastabilité.
  - Une détection de front montant (`s_clear_pulse`) génère une impulsion d'un cycle : un retournement de carte ne déclenche qu'un seul effacement.
  - L'effacement démarre sur `s_left_btn_pulse or s_clear_pulse`, le bouton gauche fonctionne donc toujours.
- `tp_nios_v.vhd` : ajout des ports HDMI et encodeurs, et instanciation du télécran (`i_clk_50 => i_clk`, `i_clear => s_clear`). Les LEDs restent pilotées par le Nios V (`o_leds => open`).

### Contraintes
- `tp_nios_v.qsf` : ajout des fichiers du télécran (VHDL, I2C HDMI, PLL) et des pins HDMI et encodeurs. Les pins d'horloge, de reset et de LEDs, déjà présentes, ne sont pas dupliquées.
- `telecran.sdc` : contrainte d'horloge sur `i_clk` (50 MHz), `derive_pll_clocks` pour le 27 MHz, et `set_false_path` vers `r_clear_sync[0]` car le passage entre les deux horloges est volontairement asynchrone.

### Register Map Accéléromètre

<img width="793" height="698" alt="Capture d&#39;écran 2026-12-03 081231" src="https://github.com/user-attachments/assets/3f5aa036-f3bb-48a0-aa2a-eec2db66d604" />

### Code C
Carte à plat, l'axe Z vaut environ +256 (+1 g). Carte retournée, il vaut environ -256 (-1 g). Le seuil de -128 (environ -0,5 g) évite les effacements par accident quand on incline la carte :

```c
IOWR_ALTERA_AVALON_PIO_DATA(PIO_1_BASE, (z < -128) ? 1 : 0);
```

Vidéo :

https://github.com/user-attachments/assets/01a365e7-4c45-4381-889d-3479561e128b


