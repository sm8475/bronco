# Hardware

Motorola ThinkPhone, code name `bronco`. Qualcomm SM8475 (Snapdragon 8+ Gen 1, "cape"), close to
SM8450 ("waipio"), whose drivers and device tree mainline has. 8 or 12 GB memory, UFS 3.1.

## Models

| Model | Sold in | This port |
| --- | --- | --- |
| XT2309-1 | China | unknown: other bands and a 16 MP front camera without a driver |
| XT2309-2 | Europe, Asia, Latin America | works, the test phone |
| XT2309-3 | USA, Canada | should start: same boards and device tree. Nobody tried it |
| XT2309-4 | USA, FirstNet | unknown |

A -3 needs its own modem firmware, carrier settings and Wi-Fi board data. The variant is in
`androidboot.radio`: `PRC`, `ROW`, `NA`, `ROWE` (EU) or `NAE`. Only `ROWE` and `NAE` have an eSIM.

## Boards

Motorola's source names EVB1 (0xA100), EVT1 (0xA300), EVT2 (0xA400), DVT1 (0xB100) and DVT2
(0xB200). Sold phones can be newer: the test phone is a PVT2 (0xC200, `fastboot getvar hwrev`).
The bootloader does not need an exact match.

## Displays decide more than the model

| Display | Driver |
| --- | --- |
| Tianma, NT37703 controller, v0, v1, v2 | v2 only |
| CSOT, VTDR6115 controller, three versions | none |

They need different start commands, picture compression (slice height 20 or 12) and controller
voltage (1.25 or 1.296 V). The bootloader names the display:

    tr -d '\0' < /proc/device-tree/chosen/mmi,panel_name

The panel driver compares this name and refuses a display it does not know. On stock Android the
file needs root. Nothing is known about which phones got which display.

## Parts

| Part | Chip |
| --- | --- |
| Touch | Goodix GT9916P, SPI |
| Main camera | OV50A, 50 MP, C-PHY, lens AK7377 (4095 steps) |
| Ultrawide | HI1336, D-PHY, lens DW9800 (1023 steps) |
| Front camera | OV32B40, 32 MP, fixed focus |
| Depth camera | GC02M1B, monochrome, supplied by a WL2864C |
| Speakers | two WSA8835 amplifiers on SoundWire; the left one is also the earpiece |
| Headphones, microphones | WCD9385 |
| Wi-Fi, Bluetooth | WCN6855 (hw2.1) |
| Fingerprint | Egis ET528, optical, under the display |
| NFC | NXP, id 0xC1 (SN220 family), other phones PN560 |
| Vibration | PM8350B |
| Motion, light, proximity | ICM-4x6xx, STK3ACx, behind the sensor processor (SLPI) |
| USB-C | Parade PS5169 redriver, UCSI in the audio processor |

Two battery profiles exist, chosen by the battery's serial number.
