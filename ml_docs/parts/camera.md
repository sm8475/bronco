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

## RAW

All three cameras offer 16-bit RAW next to the processed picture (`prebuilt/libcamera/0005` in `bronco-android`). Android's own
`DngCreator` writes a DNG that LibRaw develops with correct colours. Apps still see level LIMITED, and no RAW capability yet.

- The sensors send packed 10-bit, the Android layer unpacks it. The picture has the same crop as the processed one.
- minigbm must be built for `msm` (`soong_config_set`) and patched, or it has no 16-bit format.
- `DngCreator` refuses to write without `POST_RAW_SENSITIVITY_BOOST` in the results. We report 100, no extra gain.
- Colour matrices are worked out at start from the installed tuning file, so no closed value is in the code.
- With a RAW stream, the 60 fps and 50 MP modes are off.

Noise, from the difference of two frames with the same settings: variance = light x gain x brightness + read x gain^2 + fixed,
with brightness from 0 (black) to 1 (white).

| Sensor | light | read | fixed |
| --- | --- | --- | --- |
| OV50A | 5.16e-5 | 1.14e-8 | 4.87e-7 |
| HI1336 | 1.82e-4 | 9.02e-8 | 2.62e-7 |
| OV32B40 | 1.44e-4 | 7.17e-8 | 3.52e-7 |

The light part follows the gain up to 16x. Above that the OV50A has up to 30 % less. To measure again, run `cam` with `role=raw` and set the
gain on the sensor subdevice. Name the camera by its path: the numbers change at every start.

Missing: lens shading map, manual exposure and gain (MANUAL_SENSOR), burst, sync latency.

## Compared with other apps

One indoor scene at a high gain, main camera: 15 RAW frames merged by PhotonCamera and developed with LibRaw show small print clearly
that our photo smears, and have darker blacks and stronger colours. They also have more colour noise. So our noise
reduction is too strong for fine detail and our tone curve lifts the blacks. Daylight and dark scenes are not compared yet.

- PhotonCamera 0.88 writes into a buffer that it opened for reading, and crashes with minigbm. Its own JPEG is white on our graphics driver,
  the reason is unknown. The DNG is good.
- GCam ports were not tried. `libgcastartup.so` files only work inside the version they were made for, are closed, and must not be
  put in our repositories.

## Open

Detail and blacks of photos, the rest of RAW, 4K, noise in video, optical stabiliser, moving people in merged photos, photos from the
hand at 1/15 s, depth camera for portraits.
