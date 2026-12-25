# Sensors, vibration, USB

## Sensors

Acceleration, rotation rate, magnetic field, light and proximity are behind the sensor processor (SLPI). `hexagonrpcd` attaches to `/dev/fastrpc-sdsp` and
serves the settings files from `bronco-firmware`; **without it, started within seconds after boot, the sensors never appear.** Restarting it needs a restart
of the phone. The first data can take 20 s.

Android's service in `sensors/` speaks QMI service `0x190` over QRTR. Its messages were worked out from
[libssc](https://codeberg.org/DylanVanAssche/libssc) and written anew:

- control message `0x20`, answers `0x21` and `0x22`, protobuf inside
- find sensors with message 512 to id `0xABABABABABABABAB`; start continuous 513, on change 514, stop 10
- samples: `0x401`, proximity `0x301`
- Acceleration already has the axes that Android wants. `iio-sensor-proxy` on Linux expects the opposite sign: use `-x, -y, z` there

On the Android next build, start the file server when vendor.modules stops. The module
loader starts the SLPI. Starting the file server at init let it exit before the FastRPC node
existed, leaving Android with a sensor list but no events. The bounded wait needs vendor_init
to be able to stat the device.

Android received acceleration, light, gyroscope and magnetic field samples and supplied a
rotation vector. The magnetic field starts at unreliable accuracy. A per-boot estimate of
hard-iron bias needs rotation around all three axes and rejects inconsistent field strengths.
Check axis signs and headings against a known reference before relying on the compass.
The new sensors' range, resolution and power metadata still need confirmation from the DSP.

## Vibration

Own small driver for the PM8350B, registers from Motorola's published driver: constant vibration at 2.8 V, short waveforms at 6 or 8 V. Only
hardware revision 2 is accepted, nothing plays while the charger uses the shared boost converter, and after a short circuit it stays off until a
restart. Very soft ticks are left silent, because the motor has no waveform for them.

## USB

Device mode at 5 Gbit/s in both directions of the plug, through the PS5169 redriver. Role switching restored USB reconnect after sleep in r25. The kernel builds dual-role DWC3 and xHCI.
Host mode remains untested. DisplayPort still needs a verified display path and lane routing.
