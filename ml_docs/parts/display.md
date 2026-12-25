# Display, GPU, touch

## Panel

`nt37703` drives the Tianma v2 panel, 1080x2400, with display stream compression. Other panels:
[hardware](../system/hardware.md).

- 60, 90, 120 and 144 Hz change without a modeset.
- Panel commands go out in the vertical front porch (line 15, as in the stock description). Sent at
  other times they land in the middle of a picture. A brightness command takes 14 ms,
  so the composer sends it from its own thread.
- All modes must be in one configuration group (`group=1` in `dumpsys SurfaceFlinger`). Otherwise the
  composer shows a black picture at each change.
- **60 and 90 Hz are darker than 120 and 144 Hz.** The panel has one factory gamma set per rate
  (command `2F`), as stock has it. Matching them needs a colour meter, not guessed registers. Xiaomi's
  "flat mode" for this controller is programmed per module: do not copy it. So the default is a fixed 120 Hz, with the others as a
  choice, and no automatic change.
- `disp_cc_mdss_ahb_clk` stayed prepared in the DSI PHY driver and kept a power domain on in sleep. Fixed by a
  backport from Linux 7.5.

## GPU

Adreno 730, `msm` with Mesa Turnip and freedreno; GLES on Android is ANGLE.

- Three faults could make the GPU's power controller (GMU) stop answering or stay dead after a hang:
  replies lost by clearing too many interrupt bits, an interrupt before the start was finished, and a
  warm restart after a hang. All fixed, patches by others.
- 60 s of full load at 900 MHz: 84.8 °C at most, the driver lowered the clock by itself.

## Composition

The r22 Android report counted 54,399 frames, 6,566 failed test commits and zero failed
present commits. The composer estimated 42.9% of pixel operations off the GPU
(`1 - gpu_pixops / total_pixops`). A single layer dump showing only CLIENT layers
does not describe the whole run.

Compare two `dumpsys SurfaceFlinger` reports around the same interaction. Use differences
in total frames, failed test commits and pixel operations. If failures rise, capture the
validation error and check plane formats, scaling, rotation and blending before changing policy.

## Touch

Goodix GT9916P on SPI, `goodix_berlin`. Motorola ships different touch firmware for each display.
The chip detects a double tap by itself: command `0xA6` with mask `0xFF7F`, gesture `0xCC`. It is off by default
(`double_tap_wake` of the touch device). The same path reports a finger on the fingerprint reader while the
screen is off.

## Logo

The sm8475 logo replaces the penguins: `fbcon=logo-count:1 fbcon=logo-pos:center`.
