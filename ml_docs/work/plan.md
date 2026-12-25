# Open work

State 2026-12-25, in this order.

1. **Battery:** measure idle drain without a cable, sleep without Wi-Fi, let the display hardware instead of the GPU put the screen together. Goal: better than stock.
2. **Speakers:** a calibration that every owner can run, then headphones.
3. **Camera:** phase detection at 60 fps, colours and contrast against stock, the rest of RAW, 1080p at 120 and 240 fps, 8K, HDR10, noise in video, a camera app that can choose 50 MP, electronic and optical stabiliser.
4. **eSIM.**
5. **Calls:** VoLTE, incoming calls, sound, then emergency calls. The first release waits for this.
6. **Recovery:** installing, backup and wiping are not tested.
7. **postmarketOS** from packages: first start, sound, sleep.
8. **Release:** images without root console and development access, own signing keys, installer that checks model and display.
9. GPS, NFC on Android, USB host mode, DisplayPort, Bluetooth calls, compass, the two missing cooling limits by surface.
10. CSOT displays, the other models, two systems next to each other, sending patches upstream.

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

# Not tested with the current kernel

A SIM, a finger on the reader, video recording. System sleep was tried for some seconds at a time. All of them worked with the kernel before it, which differs in configuration and
in the removed workarounds.
