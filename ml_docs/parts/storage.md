# Storage and encryption

UFS on `ufs-qcom`, HS-G4. For the core voltage see [power](power.md).

## File encryption

Android's file-based encryption, AES-256-XTS for content and AES-256-CTS for names. The storage controller encrypts (`inlinecrypt`), at about
1.4 GB/s. The keys come from the PIN and the [secure world](secure-world.md).

**The key slot must be set by the kernel.** TrustZone accepts the data unit size of 4096 but leaves the register at 0, which means 512 bytes:
data can then only be read with the same request sizes it was written with, and comes back damaged without an error. Details that
matter in the register:

- It takes a new value only while the slot is disabled.
- A read right after a write can return the old value. A first version of our patch trusted such a read: a slot ran with AES-128
  instead of AES-256 for a while, and two files were read wrong. The driver now never uses what the register holds. It writes the whole value, waits until
  it reads back, and refuses the key otherwise.

Checked: blocks on the disk against AES-256-XTS calculated on a PC (2048 of 2048), 6000 fresh keys, 3928 reloads, 850 files read by the
controller and by the CPU. Not checked: after system sleep.

## Limits

- No metadata encryption: sizes, dates and the folder layout are readable. Needs `dm-default-key`, not in mainline.
- Keys are in the kernel's memory. Hardware-wrapped keys are not tried.
- The bootloader is unlocked. Someone with the phone in hand can install a changed system that records the PIN.
- Development images have a root console on USB. A release must not.

Compressed swap in memory: 65 % of memory, lz4, as in stock, set up by Android's `mmd`.
