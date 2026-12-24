# Cameras

`camss` in the kernel, libcamera with its software ISP on the GPU. Works in LineageOS's own camera app and with
libcamera programs on Linux. Motorola's camera app needs Qualcomm's closed kernel driver and is not used.

| Camera | Modes that ran without lost frames |
| --- | --- |
| Main OV50A | 8192x6144 at 20, 4096x3072 at 30, 3840x2160 at 60, 1920x1080 at 60 and 120, 1280x720 at 240 |
| Ultrawide HI1336 | 4208x3120 at 30, 1920x1080 at 60 |
| Front OV32B40 | 6528x4896 at 15, 3264x2448 at 30 |
| Depth GC02M1B | 1600x1200, monochrome, not offered to apps |

Android offers photos of 12 MP, 1080p at 30 fps on all three, and 60 fps on the main and ultrawide cameras.

## Kernel

- CAMSS interrupts must be edge triggered. The camera power domains need `RETAIN_FF_ENABLE`, or the
  second start of a camera can fail.
- HI1336 sends no more frames when its start list is written twice.
- LDO7 of the WL2864C is preset to 2.8 V; the depth camera needs 1.8 V. The driver sets it while it is off.
- Lens motors get power with the first focus setting, not when the device is opened.
- The calibration EEPROMs are read-only in the device tree.

## Focus

- The lens moves only within the range that the factory stored in the EEPROM, plus an eighth.
- Sharpness is measured in 5 x 5 cells on every frame while the lens moves; each cell votes for a distance, and the
  middle and near things count a little more. A pass with small steps follows. About 0.6 s for a scan.
- Sharpness is the product of the differences on two neighbouring lines of one colour. Noise is on one
  line, detail on both; otherwise dim scenes focus on noise.
- A lens movement shows three frames later.
- A new scan starts when a third of the area changed.
- `focus_map.cpp` does not know cameras, so simulated scenes test it on a PC.
- For close-ups use the ultrawide (2.5 cm); the main camera stops at 10 cm.

## Photos

- In dim light up to eight frames are aligned in tiles and averaged. Places that differ more than the measured
  noise are left out, so moving things leave no copies.
- They are averaged by the light they stand for, not after the brightness curve, which darkens noisy colours.
- The GPU reads 8 of the sensor's 10 bits. The mean of the lost bits is added; without it
  dark areas turn olive.
- libcamera measures before the lens correction, so white balance and exposure allow for it.
- White balance looks for the likeliest light on the measured curve of the sensor, corrected with the
  factory values of the module.
- Colours, shading and tone curve come from the owner's stock tuning files. `tuning.py` in `bronco-android` converts them at build
  time. They are closed: never commit the result.
- The steady flash light runs at 39 mA. The device tree allows 125 mA; more than 39 mA was not tested.

## 50 MP

Built, off by default (`full_res`). Android would list the size among the normal ones, and apps would then take it for every photo. It
must first be offered as a slow or maximum resolution size.

## Other camera apps, and what RAW needs

GCam ports and PhotonCamera (open source, GPL-3) take RAW pictures from Camera2 and do everything after that themselves. Our service offers none:
level LIMITED, only BACKWARD_COMPATIBLE.

- The Android layer of libcamera accepts only 16-bit RAW; the sensors send packed 10-bit. It has to unpack them.
- Apps also need the black and white level, colour matrices, noise profile, lens shading map and neutral colour of each picture.
- Manual exposure and gain per picture (MANUAL_SENSOR) and burst are hard-wired to "no" in libcamera, and the sync latency is unknown.
- `libgcastartup.so` files are Google's image processing with changed tuning. They only work inside the GCam version they were made for,
  are closed, and must not be put in our repositories.
- XML configs only choose settings of the app. They help after RAW and its metadata are right.

To compare: the same scene from a tripod with our photo, PhotonCamera and GCam, in daylight, indoors and in the dark.

## Open

RAW, 4K, noise in video, optical stabiliser, moving people in merged photos, photos from the hand at 1/15 s.
