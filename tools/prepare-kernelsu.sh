#!/bin/sh
set -eu

dest=${1:?usage: prepare-kernelsu.sh NEW_DIRECTORY}
here=$(cd "$(dirname "$0")" && pwd)
mkdir "$dest"
git clone -q --no-checkout "$here/../../linux" "$dest/linux"
git clone -q --no-checkout "${KSU_SOURCE:-https://github.com/tiann/KernelSU.git}" "$dest/KernelSU"
cd "$dest"
git -C linux checkout -q --detach 7a1fe1d209d15746cf1a341572854766000de9d6
git -C KernelSU checkout -q --detach dc48a9d7b929957d5d0204390aaa1d4f6e37f8e6
git -C KernelSU apply --unidiff-zero "$here/kernelsu-opt-in.patch"
ln -s ../../KernelSU/kernel linux/drivers/kernelsu
echo 'obj-$(CONFIG_KSU) += kernelsu/' >> linux/drivers/Makefile
echo 'source "drivers/kernelsu/Kconfig"' >> linux/Kconfig
echo 'CONFIG_KSU=y' >> linux/arch/arm64/configs/sm8475_defconfig
