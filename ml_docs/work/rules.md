# Rules

## Never

- **Never write, format or restore `persist`.** It holds calibration and keys made for this one
  phone. No copy from another phone replaces it. Neither may a recovery mount it writable.
- Never write `fsg`, `utags`, `hw`, or anything else with the phone's identity. The modem itself
  saves to `modemst1`, `modemst2` and `fsc`; nothing else may.
- Never send "program key" to RPMB. It works once in the life of the storage chip.
- Never write the settings of the NFC chip, and never drive a pin or supply whose use is guessed.
- Never start a speaker amplifier at high gain, or turn off the speaker protection to get more
  volume. A voice coil burns while the amplifier stays cool. See [audio](../parts/audio.md).
- Never use `arm-smmu.disable_bypass=0` with this device tree: the phone freezes when the
  video encoder starts.
- Never call emergency numbers to test.
- Never publish anything that identifies a phone or person: IMEI, serial, EID, ICCID, numbers,
  cell ids, MAC addresses, network names, test photos. `/proc/cmdline` contains MAC addresses.
- Never commit values from closed tuning files (camera, audio).

## Before enabling hardware

Charging, regulators, clocks, amplifiers, radio, display power and motors can be damaged by
software. A driver that probes proves nothing about safety.

1. Start read-only.
2. Take pins, voltages, currents and limits from Motorola's published sources. Compare two
   sources. If they disagree or a value is missing, leave the part off and write that down.
3. Do not raise a stock limit. The two known exceptions are explained on their pages.
4. The owner of the phone agrees to the test, by name of the part.
5. Watch temperature, current and log. Stop at anything unexpected.

## Testing

- A test that may freeze the phone runs with the owner next to it and **USB unplugged or
  detached by software**. A frozen phone on the cable can take down the PC's USB controller.
  Log to the phone's disk and keep the watchdog armed.
- Change one thing per test. Rebuild the good version as a control, so that a different
  compiler or configuration is not taken for the cause.
- Tests of the storage bus run with every disk read-only.
- Compare images that belong together: kernel, `vendor_boot` and `vendor` of one build.
- Take a checksum of `persist` before and after any test near it.
- Say what was not tested.

## Code

- Fix the cause. A workaround is off by default or marked as one, with the real fix in
  [plan.md](plan.md).
- Take the way upstream Linux and AOSP do it. Look for an existing patch first, keep its author,
  and check its licence. No licence means facts only, no code.
- One topic per commit. The message says what was wrong, how it is fixed and where values are from.
