# Development order

2026-12-25. Keep one kernel and configuration for both systems.

1. Verify r28 images, modules, firmware and boot logs. Keep a matching fallback set.
2. Keep the build instructions and package pins in sync.
3. Check Wi-Fi recovery, screen-off reconnect, Bluetooth and USB after suspend.
4. Review battery reporting, thermal protection and daily stability. Defer unplugged drain tests.
5. Build the Android components and postmarketOS packages from pinned sources.
6. Validate autofocus in daylight, including 1080p60. Compare photos, 4K30 and 4K60.
7. Test sensors across startup and resume. Check gyro bias, magnetometer axes, hard-iron calibration and heading against a reference.
8. Trace rejected display plane configurations and check GPU deadlines. Measure consumption when unplugged testing resumes.
9. Boot packaged postmarketOS without overwriting Android data.
10. Trace QMI LOC Start error 46 and verify an outdoor GPS fix. Bring up Android NFC, USB host and DisplayPort.
11. Check calls, voice routing, IMS and eSIM before the full build. Test platform-signed IMS components on our own build.
12. Build LineageOS 24 userdebug once the shared baseline is stable. Repeat the device tests.
13. Complete speaker calibration, headphones, Bluetooth calls, RAW, stabilization and high-speed video.
14. Verify recovery, encryption, retry limits, signing, updates and model checks. Remove development access for release.
15. Support other panels, variants and dual boot.

Working calls, including emergency calling, are required for release. Never place emergency test calls.

# Full feature parity with a desktop Linux

Everything the hardware can do must work in LineageOS **and** in Linux (postmarketOS) on the same kernel. Not yet tested in Linux with
the current kernel, so test each and note the result here:

| Area | To test in Linux |
| --- | --- |
| Start | first start from packages, screen, touch, boot logo, two systems next to each other |
| Graphics | GPU with Mesa (OpenGL, Vulkan), 60/90/120/144 Hz, brightness, always-on |
| Sound | speakers with protection, microphones, headphones by USB-C and Bluetooth |
| Cameras | all three with libcamera and PipeWire, on the GPU and not on the processor |
| Video | hardware decoding and encoding with V4L2 or VA-API |
| Radio | mobile data, SMS, calls with ModemManager; Wi-Fi, hotspot, Bluetooth, NFC, GPS |
| Sensors | rotation, light, proximity, compass, fingerprint, vibration |
| USB-C | host mode, DisplayPort, charging both ways, network and file transfer |
| Power | deep sleep (all three counters), wake by key, Wi-Fi and call, idle drain, heat limits |
| Storage | encrypted home, trim, long writing |

# Workarounds in use

| Workaround | Real fix |
| --- | --- |
| Speaker bus never stops its clock | find out why the amplifiers drop off after a clock stop |
| Wake lock while a computer is connected | USB suspend that does not wake the phone |
| 5G off by hand for roaming SIMs | react to the network's refusal in the radio service |
| Emergency calls refused | working calls |
| Count of wrong fingers only in memory | store it |

# Retest on a matched build

Check SIM registration, fingerprint unlock, video recording, encrypted storage and repeated suspend.
Keep the Wi-Fi-off resume test separate with a watchdog and a person present. See [rules](rules.md).
