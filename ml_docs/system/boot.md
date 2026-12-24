# Start, partitions, flashing

## Bootloader (ABL)

- Takes boot image header version 4. The kernel is in `boot`, the device tree in `vendor_boot`.
- Applies Motorola's overlays from `dtbo` to our device tree. They all end in the node
  `/stock-overlay-sink`, which nothing uses. **Leave `dtbo` alone**: an empty or edited one keeps the
  phone from starting.
- Chooses the device tree by `qcom,msm-id` and `qcom,board-id`, so ours keeps the stock values.
- Calls the storage `soc/1d84000.ufshc`, mainline `soc@0/...`. Android reads
  `/firmware/android/boot_devices` in the device tree first, which has the right name. A second
  value in the boot config makes the kernel refuse all of it.
- Refuses to flash `metadata`. `fastboot erase userdata` works.
- Falls back to the other slot after failed starts. `fastboot --set-active=a` resets the counter;
  do that before each test restart.
- `fastboot getvar hwrev` and `product` identify the board.

## Android's partitions

| Partition | Content |
| --- | --- |
| `boot` | kernel, Android's first ramdisk |
| `vendor_boot` | device tree, `fstab.qcom` |
| `super` | system, system_ext, product, vendor (EROFS) |
| `userdata` | f2fs, file encryption, formatted at the first start |
| `metadata` | as stock leaves it |
| all others | stock, not touched |

`bronco-protect` sets `persist`, the modem's and the identity partitions read-only before anything is
mounted. SELinux lets no service write to them; root could undo it. Qualcomm's boot control
service marks a slot as good after a start. It changes only flags of the slot's own table.

## Flashing

`boot`, `vendor_boot` and `super` belong together. The drivers in `vendor` fit one kernel only.
Boot them from fastboot, then:

    fastboot flash vendor_boot_a vendor_boot.img
    fastboot flash super super.img
    fastboot flash boot_a boot.img
    fastboot --set-active=a
    fastboot reboot

Coming from another system, `fastboot erase userdata` is needed once and deletes all data.
Verified boot needs an unlocked bootloader and checks nothing here.

## Time to start (2026-12-24)

About 17 s to all services. The first start with new data takes about a minute, because Android
unpacks its system modules once. `modprobe` loads 48 modules from `modules.load` in 1.5 s; the audio
and sensor processors start as soon as `vendor` is mounted. The start animation of LineageOS
plays its ending for 3.5 s after the lock screen is ready.
