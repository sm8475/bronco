# Kernel

The ThinkPhone's kernel is called **Beatrice**: `uname -r` says `7.4.0-beatrice-r13+`. The builds for the phone set
the name with `LOCALVERSION=-beatrice-r13+`, where `r13` is the release of the tag `v7.4.0-sm8475-r13`. The kernel
repository is for the chip and stays neutral.

[sm8475/linux](https://github.com/sm8475/linux) has one branch, `main`: one commit with the release from
kernel.org, now 7.4, then the work of other authors with their names, then ours, one commit per topic.
Each message names its sources. GPL-2.0.

- For a new Linux version the patches move to it and the history of `main` is replaced.
- Tags such as `v7.4.0-sm8475-r13` mark tested versions and never move. Android uses a tag, postmarketOS a
  commit.

One source and one configuration (`sm8475_defconfig`) serve Android and Linux. Differences
belong in user space.

## Build

    make ARCH=arm64 LLVM=1 sm8475_defconfig
    make ARCH=arm64 LLVM=1 LOCALVERSION=-beatrice-r13+ -j$(nproc) Image modules dtbs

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

## Fixes that belong upstream

| Topic | State |
| --- | --- |
| DSI clock kept on in sleep | in Linux 7.5, drop then |
| Speaker protection for WSA88xx, by Srinivas Kandagatla | in review (v6). Ours is a backport plus the older module ids of this chip |
| Clock and power of the inline encryption engine | in review |
| Vibration, `qcom-spmi-haptics` | in review (v7), other chip only. Replace ours when it supports PM8350B |
| Watchdog with Qualcomm's own hypervisor id | reviewed |
| CAMSS for SM8450 | in review |
| Everything in `drm/msm`, `iris`, `ath11k`, `ufs`, `nxp-nci`, `qcom_battmgr` that is not about this phone | to be sent |

## Android options

Compared with AOSP's list for 6.12. Missing, because upstream Linux does not have them:
`DM_DEFAULT_KEY` (metadata encryption), `UID_SYS_STATS`, `CPU_FREQ_TIMES` (statistics per app).
To decide before a release: `MODVERSIONS`, `STATIC_USERMODEHELPER`, `DEVMEM`.
`xt_quota2` (data limits) and moving tasks between cgroups with `CAP_SYS_NICE` are added.
Android's ashmem is served by memfd: `sys.use_memfd=true` and `policycap memfd_class`.
