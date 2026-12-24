# Secure world: keys, PIN, fingerprint

`qcom_qseecom_compat` gives a few allowed user space programs access to trusted apps, with the interface of the stock driver
`/dev/qseecom`. Based on [omamobile's driver](https://github.com/omamobile/linux-omamobile/pull/283).

- Only listed apps can be used; the secure world knows some under another name (`egisfod64` is `fingerprint`).
- For `keymaster64` the kernel has a list of **allowed** command numbers. Provisioning commands (`0x209` to `0x20c`, `0x214`), "delete all keys", root
  of trust and device state are refused, and so is every number nobody looked at. Do not extend it without knowing the command.
- App images must start at a 4 MiB boundary and be shared in whole 4 MiB blocks. Otherwise the load call answers -2.

## Keys and PIN

The stock `keymint` service runs unchanged and reports a trusted environment. It needs `ro.vendor.build.security_patch`,
`vendor.sys.listeners.registered=true` and the time listener `0xb` (without it every key fails with -49); `qsee-timed` provides that. A small
bridge connects the stock gatekeeper library with Android's current interface.

Every PIN check counts wrong tries in RPMB, a protected part of the storage chip. Without it every command fails with -30.

- The kernel serves RPMB itself. No program can.
- `rpmb_write=0x68-0x97` allows only the PIN's own blocks. "Program key" is always refused.
- Both slots share RPMB. A wrong write cannot be undone.

Not tested: waiting time after many wrong PINs, attestation. The phone states truthfully that its bootloader is unlocked, so of Play
Integrity only "basic" can be expected. StrongBox runs on another processor and is not supported.

## Fingerprint reader

The sensor's bus belongs to the secure world. Linux supplies power (L9C), the reset pin and light.

- **L9C must be 3.296 V.** 3.300 V is not a step of this regulator; the kernel then refuses all regulators of that chip and the phone hangs at the logo.
- The panel lights a spot under the finger, for 2 s at most.
- Our service loads the closed `libRbsFlow.so`, which talks to the app. The two trusted apps check each other with a key from `keymaster64` (command
  `0x205`, type 2 only).
- Listener `0x7000` stores the app's encrypted files. A write request has an extra word before the data; without it the files are 4 bytes off and the
  print is gone after a restart. Transfers are cut to `0x7d000` bytes.
- Listener `0xa` reads the factory calibration. The service gets a copy; `persist` stays read-only.
- Finger down and up are reported with extra call 7 (101, 102).
- `config_biometric_sensors` must be empty.

Unlocks in about 0.13 s, with the screen off and after sleep too. After 5 wrong tries it waits 30 s, after 20 it asks for the PIN.
Open: the count is lost when the service restarts; long use; nobody tried fake fingers although it is announced as "strong".
