# Open work

State 2026-12-24, in this order.

1. **Battery:** release the memory votes, hand the Wi-Fi link over in sleep, then measure idle drain again. Goal: better than stock.
2. **Speakers:** a calibration that every owner can run, then headphones.
3. **Camera:** 4K, RAW, noise in video, 50 MP as its own size, optical stabiliser.
4. **eSIM.**
5. **Calls:** VoLTE, incoming calls, sound, then emergency calls. The first release waits for this.
6. **Recovery** on this kernel.
7. **postmarketOS** from packages: first start, sound, sleep.
8. **Release:** images without root console and development access, own signing keys, installer that checks model and display.
9. GPS, NFC on Android, USB host mode, DisplayPort, Bluetooth calls, compass, the two missing cooling limits by surface.
10. CSOT displays, the other models, two systems next to each other, sending patches upstream.

# Workarounds in use

| Workaround | Real fix |
| --- | --- |
| Speaker bus never stops its clock | find out why the amplifiers drop off after a clock stop |
| Wake lock while a computer is connected | USB suspend that does not wake the phone |
| 5G off by hand for roaming SIMs | react to the network's refusal in the radio service |
| Emergency calls refused | working calls |
| Count of wrong fingers only in memory | store it |

# Not tested with the current kernel

System sleep, a SIM, a finger on the reader, video recording. All of them worked with the kernel before it, which differs in configuration and
in the removed workarounds.
