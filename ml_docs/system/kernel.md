# Kernel

Beatrice r28 uses commit `7a1fe1d209d15746cf1a341572854766000de9d6`.
Both build recipes set `LOCALVERSION=-beatrice-r28+`. The earlier r28 test image
was kernel build #120 and retained the r18+ suffix. Do not mix its modules with a new build.

[sm8475/linux](https://github.com/sm8475/linux) has one branch, `main`: one commit with the release from
kernel.org, now 7.4, then the work of other authors with their names, then ours, one commit per topic.
Each message names its sources. GPL-2.0.

For a new Linux version the patches move to it and the history of `main` is replaced.
Tags mark tested versions. The last tag is `v7.4.0-sm8475-r22`.
Android and postmarketOS pin the same commit, including for untagged development builds.

One source and one configuration (`sm8475_defconfig`) serve Android and Linux. Differences
belong in user space.

## Build

    make ARCH=arm64 LLVM=1 sm8475_defconfig
    make ARCH=arm64 LLVM=1 LOCALVERSION=-beatrice-r28+ -j$(nproc) Image modules dtbs

Needs clang and lld, plus rustc with its sources and bindgen: mainline only has the Rust
version of Android's binder since 7.4. LineageOS builds the kernel itself.

The configuration has about 320 modules. **When trimming it, compare with the drivers that a
running phone uses, not with a list.** A first try by list lost mobile data, video, the secure
world and the fingerprint reader.

## Command line

`firmware_class.path=/vendor/firmware` on Android. No other option is needed. Earlier versions
used `clk_ignore_unused`, `pd_ignore_unused`, `regulator_ignore_unused` and
`fw_devlink=permissive`; all four are gone and must not come back. See also
[the SMMU option](../work/rules.md).

## Maintenance

Keep the local fixes when rebasing. Check for equivalent changes in each new Linux version.
The DSI sleep fix, speaker protection, inline encryption, haptics, watchdog and CAMSS need particular attention.

## Android options

Compared with AOSP's list for 6.12. Missing, because upstream Linux does not have them:
`DM_DEFAULT_KEY` (metadata encryption), `UID_SYS_STATS`, `CPU_FREQ_TIMES` (statistics per app).
To decide before a release: `MODVERSIONS`, `STATIC_USERMODEHELPER`, `DEVMEM`.
`xt_quota2` (data limits) and moving tasks between cgroups with `CAP_SYS_NICE` are added.
Android's ashmem is served by memfd: `sys.use_memfd=true` and `policycap memfd_class`.

## Optional Android development build

Run `tools/prepare-kernelsu.sh NEW_DIRECTORY` from bronco with the sibling Linux
checkout. This prepares separate r28 and KernelSU sources. Set `KSU_SOURCE` to
a local full KernelSU clone for offline builds.

From the new directory, with the toolchain above, run

    make -C linux O="$PWD/out" ARCH=arm64 LLVM=1 sm8475_defconfig
    make -C linux O="$PWD/out" ARCH=arm64 LLVM=1 headers
    make -C linux O="$PWD/out" ARCH=arm64 LLVM=1 LOCALVERSION=-beatrice-r28+ -j$(nproc) security/selinux/
    make -C linux O="$PWD/out" ARCH=arm64 LLVM=1 LOCALVERSION=-beatrice-r28+ -j$(nproc) Image modules qcom/sm8475-motorola-bronco.dtb

Check `CONFIG_KSU=y` and `CONFIG_ANDROID_BINDER_IPC_RUST=y`. Only the Android
development boot image should pass `kernelsu.enabled=1`. Build vendor modules
from the same output. Keep these images private.
