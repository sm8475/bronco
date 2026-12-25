# Modem

Data over 4G, 5G next to 4G and 5G alone works, with IPv4 and IPv6. Receiving SMS works. **Calls do not work, and the
radio service refuses emergency calls until they do. Do not use this as your only phone.**

## Start

1. `rmtfs` gives the modem its partitions `modemst1`, `modemst2` and `fsc`, which only it may write.
2. `fsg` is mounted read-only. It is an ext4 file system with one signed settings file per board revision and variant,
   for example `broncopvt2_dsds_rowe.img.gz`: a gzip-packed tar archive at offset 0xec0. `modem-up.sh` picks the one for this phone, as
   Motorola's `rmt_storage` does.
3. `tqftpserv` serves carrier files (`modem_pr`, may stay compressed) and the unpacked settings.
4. The modem also reads files that were made for the one phone, from `persist`. They are copied once to `/data`; `persist` stays read-only.
   Without them: "dhob functionality blocked".
5. IPA (`0x3f40000`, version 5.1) must run, or the modem answers `DeviceNotReady`.

After a fresh start the modem says "shutting down" until it is asked for another mode. The radio service asks for low power once.

## Radio service

`radio-hal-open` of [qcom-open-daemons](https://github.com/christiaan/qcom-open-daemons) with patches: IPA 5.1 (pipes 2 and 23, QMAPv5), network
types as the modem reports them and as chosen in the settings, mobile data and roaming decided by Android, "ims" connections with their
servers, SIM authentication for IMS.

- With a roaming SIM the modem tries 5G after 12 s, is refused and loses 4G too. Leaving 5G out of the allowed types helps.
- The pop-up of a message can be held back by Android for two minutes after the first unlock.

## Calls and VoLTE

- On 2G only, an incoming call is reported. On 4G nothing arrives: it needs VoLTE or a fallback.
- No sound path for calls. esteuwu has the same.
- Plan: LineageOS's open IMS stack (`hardware/lineage/generic-ims`), which runs on the main processor, codecs included. Kernel options are on.
  Still missing in the radio service: `IRadioIms`.
- The network's servers come in TLV `0x2E` of "WDS Get Current Settings" (a count, then 16 bytes each), only for a connection started from the
  modem's own "ims" profile. libqmi does not list it.
- Parts of the IMS stack share user ids with the system, so the system has to be signed with the same key.

## Before a platform build

The pinned radio service declares only slot 1 and has no `IRadioIms`. Mock tests cover
circuit-switched call indications and dialing. Verify the voice graph and routes separately.
The QMI decoder retains all cards. The Android configuration service returns one slot.
`Card::is_empty_slot()` maps error 3 with no applications to an empty slot. This is a
removable SIM heuristic. Preserve the raw error for the embedded slot during diagnosis.
Check the variant and a real slot 2 response before advertising eUICC support.

## eSIM

Only `ROWE` and `NAE` phones have one. **Not working, cause unknown** (2026-12-24).

- Slot 2 is the eSIM. "UIM Get Card Status" says error 3, no answer to reset. The modem powers the slot and tries twice, so its pins (GPIO 134 to
  136) are routed.
- "Get Slot Status" looks like "no eSIM", because the type is known only after an answer. Do not rely on it.
- The NFC chip is probably not involved: it lists only an ordinary SIM connection. Starting it changes nothing. Never write its setting A0ED.
- LineageOS and Motorola's files name no pin or supply for it. Other phones with this chip have a control pin.
- `/nv/item_files/modem/uim/uimdrv/uim_hw_config` differs by variant in byte 36, probably the card detection of slot 2.
- Next: start the original LineageOS once, check that the eSIM shows its number, and record all pins, supplies and the radio log to
  compare. After that: second slot in the radio service, and `android.hardware.telephony.euicc` for the two variants only.
