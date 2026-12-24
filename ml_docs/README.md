# Notes on the ThinkPhone port

For people and AI agents who work on this port. One page per part: how it works, what was
hard to find out, what is open. This is the only documentation of the project; the other
repositories have none of their own.

**Read [work/rules.md](work/rules.md) before anything touches a phone.** Some mistakes cannot
be undone.

| Repository | Content |
| --- | --- |
| [linux](https://github.com/sm8475/linux) | Linux 7.4 with the changes for this phone, one kernel for both systems |
| [bronco-android](https://github.com/sm8475/bronco-android) | LineageOS 24 device tree |
| [bronco-firmware](https://github.com/sm8475/bronco-firmware) | firmware files, see [system/firmware.md](system/firmware.md) |
| [bronco](https://github.com/sm8475/bronco) | progress, postmarketOS packages, these notes |

| Page | About |
| --- | --- |
| [system/hardware.md](system/hardware.md) | models, boards, displays, chips |
| [system/kernel.md](system/kernel.md) | how the kernel repository is made, building, state upstream |
| [system/boot.md](system/boot.md) | bootloader, partitions, flashing, start |
| [system/android.md](system/android.md) | how the LineageOS tree is made |
| [system/firmware.md](system/firmware.md) | origin and licence of each firmware file |
| [system/postmarketos.md](system/postmarketos.md) | packages, what is known from earlier images |
| [system/recovery.md](system/recovery.md) | OrangeFox on this kernel |
| [parts/display.md](parts/display.md) | panel, refresh rates, GPU, touch |
| [parts/camera.md](parts/camera.md) | sensors, focus, photos, flash |
| [parts/audio.md](parts/audio.md) | speakers, protection, microphones |
| [parts/video.md](parts/video.md) | hardware decoder and encoder |
| [parts/modem.md](parts/modem.md) | start, data, SMS, calls, VoLTE, eSIM |
| [parts/wireless.md](parts/wireless.md) | Wi-Fi, Bluetooth, NFC |
| [parts/power.md](parts/power.md) | battery, heat, memory speed, sleep |
| [parts/storage.md](parts/storage.md) | UFS, inline encryption, file encryption |
| [parts/secure-world.md](parts/secure-world.md) | keys, PIN, fingerprint reader |
| [parts/sensors.md](parts/sensors.md) | sensors, vibration, USB |
| [work/rules.md](work/rules.md) | what may break a phone, how to test |
| [work/debugging.md](work/debugging.md) | methods that worked, traps |
| [work/plan.md](work/plan.md) | open work in order |
| [work/references.md](work/references.md) | related projects and their licences |

Words used: **tested** means seen on a phone, **by the source** means read in code only.
"The test phone" is an XT2309-2, board PVT2, Tianma v2 display.
Dates are given where a statement can age.
