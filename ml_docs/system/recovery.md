# Recovery

**Do not start an OrangeFox made for the stock kernel (as of 2026-12-24).** It mounts `persist` writable: the
program saves its settings there (`.fsec`), and the secure processor's programs update their
counters. `OF_DEVICE_WITHOUT_PERSIST` does not reach the compiler in that source.

The `recovery` partition only holds a ramdisk. The bootloader combines it with the kernel in `boot` and
the drivers in `vendor_boot` of the same slot, so it has to fit this kernel.

An image for this kernel is packed and checked on a PC, but was never started:

- the same partitions are made read-only as on Android before the program starts; `persist` and the
  modem's stores are not in its tables at all
- PINs are checked by `keymint` and our gatekeeper bridge; the secure processor is not used
- `/data` with plain keys and `aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized`, no metadata encryption

| Stock name | Name here |
| --- | --- |
| battery `battery` | `qcom-battmgr-bat` |
| brightness `panel0-backlight` | `ae94000.dsi.0`, same range (4095) |
| flash `led:torch_1`, `led:switch_1` | `white:flash` |
| USB `a600000.ssusb/mode` | controller `a600000.usb`, no `mode` file |

First test, with the owner present: it starts, reports the partitions read-only, screen and touch
work, checksums of `persist` are equal. Only then unlock a test area with a test PIN.
