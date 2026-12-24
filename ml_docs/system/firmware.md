# Firmware

[sm8475/bronco-firmware](https://github.com/sm8475/bronco-firmware) holds the files that the phone's chips load at the start, for
both systems. `firmware/` goes to `/lib/firmware` or `/vendor/firmware`; `sensors/` is what `hexagonrpcd` serves to the
sensor processor. This page is the record of origin and licence: change it together with the files.

"Stock" is Motorola's release W1TBS36H.1-63-2-10, `NON-HLOS.bin` and `BTFM.bin`, unless noted. Most files are signed: the phone only starts them unchanged.

| File | Used for | Origin | Licence |
| --- | --- | --- | --- |
| `ath11k/WCN6855/hw2.1/amss.bin`, `m3.bin`, `regdb.bin` | Wi-Fi | stock, `amss20.bin`, `m3.bin`, `regdb.bin` | Qualcomm, none stated |
| `ath11k/WCN6855/hw2.1/board-2.bin` | Wi-Fi board data | stock, `bdwlang.elf.bronco.ipa` in the container that ath11k reads | Qualcomm, Motorola, none stated |
| `qca/hpbtfw21.tlv`, `hpnv21g.bin` | Bluetooth | stock, `hpbtfw21.tlv`, `hpnv21g.b9b` | Qualcomm, none stated |
| `qcom/a730_sqe.fw`, `gmu_gen70000.bin` | GPU | identical in linux-firmware | `LICENSES/LICENSE.qcom` |
| `…/bronco/a730_zap.*` | GPU, signed for this phone | another stock release | Qualcomm, Motorola, none stated |
| `…/bronco/vpu20_4v.mbn` | video | stock | Qualcomm, none stated |
| `…/bronco/adsp.mbn` | audio, battery, USB-C | another stock release, from [esteuwu](https://github.com/esteuwu/firmware-motorola-bronco) | Qualcomm, Motorola, none stated |
| `…/bronco/slpi.*` | sensors | stock | Qualcomm, Motorola, none stated |
| `…/bronco/modem.mbn.zst`, `modem_pr/` | modem | stock, joined and compressed; from esteuwu | Qualcomm, Motorola, none stated |
| `…/bronco/ipa_fws.mbn` | mobile data | another stock release, from esteuwu | Qualcomm, none stated |
| `egisfod64.*` | fingerprint app of the secure world | stock | Egis, Qualcomm, none stated |
| `sensors/` | settings of the sensor processor | stock vendor partition; `sns_reg.conf` and `socinfo/` from esteuwu | Qualcomm, Motorola, none stated |

`…` is `qcom/sm8475/motorola`. "None stated" means that the owner published the file in its firmware without a licence for others: all rights stay with the owner. Owners can ask for removal in the issues.

`sha256sum -c SHA256SUMS` in the repository checks the files.
