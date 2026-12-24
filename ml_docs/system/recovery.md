# Recovery

**Do not start an OrangeFox made for the stock kernel (as of 2026-12-24).** It mounts `persist` writable: the
program saves its settings there (`.fsec`), and the secure processor's programs update their
counters. `OF_DEVICE_WITHOUT_PERSIST` does not reach the compiler in that source.

The `recovery` partition only holds a ramdisk. The bootloader combines it with the kernel in `boot` and
the drivers in `vendor_boot` of the same slot, so it has to fit this kernel.

An image for this kernel was started twice on 2026-12-24, without entering a PIN. In the second start
the picture, partitions, logical partitions and `keymint` worked and touch events arrived. Later that day
a PIN unlocked `/data` too. `persist`, `prodpersist`,
the modem's stores, `hw` and `cid` had the same checksums before, during and after. `utags` changes at every start, also of Android.
Not tested: installing a package, backup, wiping.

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

Three things the packed image has to do on mainline:

- `/dev/block/by-name` is a link made in `init.recovery.qcom.rc`: the name of the storage controller differs from the
  one the bootloader passes. Without it `super`, the secure world driver and `misc` are not found, and the
  uncleared note in `misc` starts recovery again and again. To leave that loop, clear only the first 2 KiB of `misc`.
- The recovery program lifts the write protection of all partitions at its start (`BLKROSET`). This call is removed.
- `/data` has to stay mounted once its keys were loaded, because they belong to the mount. The switch for this is
  `OF_FIX_DECRYPTION_ON_DATA_MEDIA`. Without it every PIN fails with "Unknown password type".

`Atomic commit failed ret=-22` in the log is harmless: the program draws while the screen is off.
