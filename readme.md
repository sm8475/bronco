<p align="center"><img src="logo.png" width="200" alt="Logo"></p>

<h3 align="center">Beatrice: ThinkPhone mainline kernel</h3>

Experimental Linux 7.4 port for the Motorola ThinkPhone. The test device has a Tianma v2 panel.
**Calls and emergency calling are unavailable. Keep another phone for calls.**

[Documentation](ml_docs/README.md) · [Development plan](ml_docs/work/plan.md) · [Safety](ml_docs/work/rules.md)

## Development status · 2026-12-25

Android testing has moved from r28 to bronco-next. Results below include earlier builds.
The current postmarketOS packages still need a first boot. Earlier Linux tests used a hand-built image.

| Area | Observed on the test phone | Still open |
|---|---|---|
| Boot and storage | USB console, UFS with memory scaling, file encryption | Long-term use, encrypted storage after sleep |
| Display and GPU | 60–144 Hz, touch, GPU acceleration, frame deadline fix | Composition fallbacks, panel identification, other panels |
| Power | Battery reporting, CPU and GPU throttling, full SoC sleep in s2idle | Surface temperature limits, sleep reliability and drain with cellular service |
| USB | Device mode, reconnect after sleep with role switching | Host mode and DisplayPort |
| Cameras | GPU processing, 4K60, maximum-resolution photos, DNG | 60 fps focus, image quality, RAW capability, stabilization |
| Video | Hardware encoding and decoding | Android HEVC encoding and H.264 thumbnails |
| Audio | Speakers and microphones | Per-device calibration, headphones, calls |
| Sensors | Accelerometer, gyroscope, magnetic field, rotation vector, light, proximity, vibration | Compass accuracy, resume tests |
| Security | PIN and fingerprint unlock | Persistent retry count, attestation, metadata encryption |
| Connectivity | Wi-Fi, Bluetooth, cellular data, SMS reception | Wi-Fi recovery, Bluetooth reliability, roaming |
| Telephony | Incoming indication on 2G | LTE incoming calls, voice routing, IMS, eSIM |
| Location and NFC | NFC tag reading on the earlier Linux image | GPS, Android NFC |
| Recovery | PIN decryption | Installation, backup and wipe |
| Operating systems | Android development images, earlier Plasma Mobile image | Clean LineageOS 24 build and packaged postmarketOS |
