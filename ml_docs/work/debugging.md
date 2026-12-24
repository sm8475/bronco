# Methods that worked

- **Freeze without a log:** put a kretprobe on each step of the suspected path and write the log to the phone's disk with `fsync`. It showed the exact register
  write that froze the phone, without a new kernel.
- **Wrong data without an error:** save the wrong bytes and calculate which mistake gives exactly them. This proved the AES-128 fault.
- **Random failures of the storage bus:** make a round of traffic and idle, count good rounds, change one thing, and repeat the good version in between.
- **Decoder faults:** decode the same file with a small V4L2 program and compare checksums with a software decoder, before looking at Android.
- **Picture quality:** compare numbers of one fixed scene (spread on a plain wall, contrast of print), not impressions.
- **Pops and distortion:** record with the phone's own microphone; the left speaker with microphone 2.
- **Kernel configuration and device tree:** compare the running phone (`/proc/config.gz`, `/proc/device-tree`, bound drivers) before and after.
- `pstore` keeps the last kernel log over a crash. A hang without a crash leaves nothing.

# Traps

- Two builds that differ in more than one thing prove nothing. A wrong cause was announced once because of it.
- Reading `clk_summary` or `regulator_summary` wakes hardware, and amplifier registers must not be read while sound plays.
- Missing firmware files wait 60 s each when the fallback to user space is on.
- Never use sysrq `u` before a restart: ext4 keeps an error flag.
- When a second ACM port runs a shell, set the PC's side to `raw -echo` first, or both sides answer each other.
- Wi-Fi answers of 0.2 s are normal power save, no sign of sleep.
- A regulator voltage has to be a step the regulator can make.
- PIN tests in the secure world use another user number than the owner's.
