


# 🤖 TP FPGA Avancé  #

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


