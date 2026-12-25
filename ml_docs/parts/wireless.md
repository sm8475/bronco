# Wi-Fi, Bluetooth, NFC

## Wi-Fi

WCN6855 hw2.1 on PCIe, `ath11k`, with Motorola's firmware and board data.

- The supply S3E (2.2 V, the chip's own amplifier) must be on. Without it scans work, but no access point ever answers.
- Motorola's firmware crashed because ath11k sent zero as size of the TWT pools. Fixed; without the fix use the generic firmware.
- **In system sleep** the connection stays and a packet wakes the phone from its deepest CPU state. This needed the number of the wake interrupt for
  the firmware (QMI host capability, vector "WAKE"), and no commands after the firmware confirmed sleep: a channel list 2 ms later crashed it.
- When packets were pending, suspend failed with `-EBUSY` and then waited with interrupts off for a minute. Fixed, but the case was not seen
  again, so not proven.
- The link needs no L0s.
- Without a known set of addresses, take them from the command line, where the bootloader puts them.

The audio processor takes over the PCIe link in [deep sleep](power.md).
Scan ages use boot time since r24. This fixed missing networks after a router restart.

Older logs show repeated firmware crashes during recovery. The reset worker has a failure limit.
Capture reset completion and the failure count before concluding that retries are unbounded.
Android screen-off reconnection remains open. Suspend network detection in wow.c and
normal scheduled scans through mac80211 are separate paths.

## Bluetooth

`hci_qca`. The address is `androidboot.btmacaddr` from the bootloader; `hci0` needs it before the system uses it. Headsets pair. Calls are not
done.

## NFC

`nxp-nci_i2c` at 0x28, enable pin GPIO 34, interrupt GPIO 46, 1.8 V. Reads tags on Linux with a small test program. `neard` 0.20 lost its D-Bus
connection. Removing the driver while the device was up deadlocked, fixed. No Android service yet.
