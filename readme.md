| Component | Driver | Progress | Open |
|---|---|---|---|
| **Linux overall** | postmarketOS | `███████░░░` 72% | average of its rows below |
| **Android overall** | LineageOS 24 | `███████░░░` 74% | average of its rows below |
| Boot, USB shell, logs | ABL, `dwc3` | `██████████` 100% |  |
| CPU, thermal | `qcom-cpufreq-hw`, `tsens` | `█████████░` 90% | memory clock scaling |
| Storage | `ufs-qcom` | `█████████░` 95% | link errors at lower bus clocks, so memory stays at full speed |
| Inline encryption | `qcom-ice` | `██████░░░░` 60% | off after a wrong read, the CPU encrypts; fix not tested yet |
| Secure world | `qcom_qseecom`, KeyMint | `████████░░` 80% | attestation |
| Sleep | PSCI, `rpmh` | `█████░░░░░` 55% | SoC never reaches deep sleep |
| Charging, fuel gauge | `qcom_battmgr` | `████████░░` 80% | charge limit |
| USB-C, PD | `ucsi_glink`, `ps5169` | `████████░░` 85% | role switch |
| USB host, DisplayPort |  | `░░░░░░░░░░` 0% | not started |
| Panel | `msm` DPU/DSI, `nt37703` | `█████████░` 93% | only Tianma v2 panels work |
| GPU | `msm`, Mesa Turnip/freedreno | `████████░░` 85% | long-term stability |
| Touch | `goodix_berlin` | `█████████░` 95% | double tap to wake on Linux |
| Buttons | `gpio-keys`, `pm8941-pwrkey` | `██████████` 100% |  |
| Vibration | PM8350B haptics | `████████░░` 85% | Linux |
| Fingerprint | Egis ET528, trusted app | `████████░░` 80% | long-term use, screen-off unlock |
| Sensors | `fastrpc`, SLPI | `█████████░` 90% |  |
| Video decoder | `iris` | `█████████░` 90% | long playback, limits not measured |
| Video encoder | `iris` | `█░░░░░░░░░` 10% | freezes the phone, disabled |
| Camera | `camss`, libcamera | `█████████░` 90% | 4K, RAW, 50 MP, OIS |
| Speakers, microphones | `q6apm`, `wcd938x`, `wsa883x` | `██████░░░░` 65% | low volume only until speaker protection works |
| Mobile data | `ipa`, QMI | `█████████░` 90% | roaming |
| Calls, SMS | QMI | `████░░░░░░` 40% | incoming calls do not arrive; VoLTE |
| Wi-Fi | `ath11k_pci` | `█████████░` 90% | link power in sleep |
| Bluetooth | `hci_qca` | `████████░░` 80% | calls |
| NFC | `nxp-nci_i2c` | `██████░░░░` 60% | desktop and Android support |
| eSIM, GPS |  | `░░░░░░░░░░` 0% | not started |
| postmarketOS | Plasma Mobile | `████████░░` 80% | suspend, packaging |
| LineageOS 24 | SELinux enforcing | `█████████░` 90% | packaging |
| File encryption | FBE, on the CPU | `████████░░` 85% | metadata encryption |
