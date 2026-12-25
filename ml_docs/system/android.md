# LineageOS 24

[sm8475/bronco-android](https://github.com/sm8475/bronco-android) is a LineageOS device tree. Apache-2.0;
`audio/topology` is BSD-3-Clause, and patches have the licence of the project they change.

## Build

```sh
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
mkdir -p .repo/local_manifests
curl -Lo .repo/local_manifests/bronco.xml \
	https://raw.githubusercontent.com/sm8475/bronco-android/lineage-24.0/manifest/bronco.xml
repo sync

device/motorola/bronco/patches/apply.sh
device/motorola/bronco/proprietary/fetch.sh

source build/envsetup.sh
breakfast bronco
m libcrypto.vendor libexif.vendor libjpeg.vendor libyuv.vendor
device/motorola/bronco/prebuilt/build.sh
brunch bronco
```

`fetch.sh` downloads 14 closed files (keys, fingerprint, camera and speaker tuning) from TheMuppets and checks
them. They belong to their makers and are not part of this repository. Do not publish what is
made from them.

Read [the rules](../work/rules.md) before you flash anything.

## What is ours, what is not

| Part | From |
| --- | --- |
| Screen | `drm_hwcomposer`, minigbm (`msm`), ANGLE on Mesa Turnip |
| Camera | libcamera with patches, small service in `camera/` |
| Audio | AOSP's audio service with one patch, controls made from the ALSA profile |
| Video | AOSP's `v4l2_codec2` with one patch |
| Radio | `radio-hal-open` of qcom-open-daemons with patches, `rmtfs`, `tqftpserv` |
| Sensors | own service, `hexagonrpcd` |
| Keys, PIN | closed keymint service and gatekeeper library, own time service and bridge in `tee/` |
| Fingerprint | own service in `fingerprint/`, closed `libRbsFlow.so` |
| Vibration, power | own services |
| Bluetooth, Wi-Fi, health, USB, boot control | AOSP and LineageOS |

- `manifest/bronco.xml` pins the kernel and firmware by commit. The device tree follows `lineage-24.0`.
- `patches/apply.sh` applies the patches; each says what it changes and why.
- `proprietary/files.txt` lists the few closed files with checksums.
- `prebuilt/build.sh` builds Mesa, libcamera and the sound topology, for which Android has no rules here.
- The analysis of the tree (`soong_build`) took more than 32 GB of memory on a PC with 32 GB. With Go's garbage
  collector set to 25 % it stayed at about 24 GB.

## Things that cost time

- `ueventd.rc` needs `subsystem drm` with `dirname /dev/dri`, or the permissions never match.
- Without `ro.hardware.gralloc=minigbm` Mesa guesses the buffer layout: the screen looks right,
  screenshots are scrambled.
- `ro.vendor.build.security_patch` must be set, or the key service waits for ever.
- Vendor scripts need `toolbox` in `/vendor/bin` for `setprop`.
- Vendor init may not load modules itself and may not wait for `apexd.status`. Use
  `exec u:r:vendor_modprobe:s0`.
- Codecs are AIDL services here. Without `media.c2.hal.selection=aidl` Android looks for HIDL ones and
  finds almost no codec.
- A service that AOSP already defines is changed with `override` in our `.rc` file.
- AOSP's example power service claims every performance hint and ignores them. Ours says that it
  takes none, and switches double tap to wake.
- If init tries to restart into recovery after each start, look for a missing `/bin` link. Never
  hide it by leaving out the `misc` partition.

SELinux is enforcing from the first start.

For local builds, use the manifest and device tree from the same checkout.
The published manifest may lag local changes. Keep both test options off for the baseline.

- `BRONCO_TEST_PDAF60=1` on `prebuilt/build.sh` applies the local experimental camera patch.
- `BRONCO_TEST_GNSS=true` at product configuration includes the standalone QMI LOC service,
  its permissions and SELinux policy. On the next image the framework connects. The modem
  rejected registration with QMI error 48 until the HAL identified itself as an Android
  framework client. See [libqmi 532de37e](https://chromium.googlesource.com/external/gitlab.freedesktop.org/mobile-broadband/libqmi/+/532de37e84dac82936b056e28fb71ce4c7af60d6).
  Standalone mode succeeded but Start returned QMI error 46. No position fix yet.
