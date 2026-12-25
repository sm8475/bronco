# postmarketOS

The packages in [`pmos/`](../../pmos) are for `pmbootstrap`. They follow the usual split: one kernel package for the chip, one device
package, one firmware package.

Link the three folders into `device/testing` of a pmaports checkout, then:

    pmbootstrap build firmware-motorola-bronco
    pmbootstrap build linux-postmarketos-qcom-sm8475
    pmbootstrap build device-motorola-bronco

- Needs pmbootstrap 3.13.1; 3.13.0 cannot read the package index of Alpine edge.
- It stops with "Command failed: adb kill-server" while another program uses port 5038.
- The kernel and firmware packages name a commit and its checksum. Change both together.
- The intended layout uses `vendor_boot` (device tree, start files) and `boot` (kernel). `dtbo` and
  `vbmeta` must stay as they are.
- `pmbootstrap flasher flash_rootfs` writes to `userdata`: **it erases everything Android has stored.**

**Status, 2026-12-25.** pmbootstrap 3.13.1 resolved the three packages for aarch64.
Only the firmware package has been built. The r28 kernel and device packages need a native
build environment and a first boot. Check early sensor service startup on the chosen init system. Until 2026-12-24 postmarketOS ran from a hand-made
image in `super`, with the same kernel source. That image is gone. What it showed:

| Worked | Did not |
| --- | --- |
| Plasma Mobile, touch, GPU, rotation | sleep was switched off |
| Wi-Fi, Bluetooth, mobile data over ModemManager | calls have no sound |
| four cameras, flash, both microphones | headphones not tested |
| both speakers at a low level | loud playback, protection was not set up on Linux |
| NFC tag reading with a test program | `neard` lost its D-Bus connection |

What a device needs besides the kernel:

- `hexagonrpcd-sdsp` must start within seconds after boot, or the sensors stay silent.
  `iio-sensor-proxy` 3.9 never enables a sensor that is claimed while it is being opened.
- ModemManager needs `rmnet`, `ipa`, `rmtfs`, `tqftpserv` and an opened SIM session. The modem's factory
  settings come from the phone's own `fsg` partition, see [modem](../parts/modem.md).
- Use `polkit-elogind`, not the `noelogind` version, which cannot see the desktop session.
- `qt6-qtsensors` for screen rotation in KWin.
- The clock chip cannot be set. Save the difference to the real time and apply it at start.
- Speakers: use the levels of the driver without protection. Do not raise them, see
  [audio](../parts/audio.md).
