# Power: battery, heat, memory speed, sleep

## Battery and charging

The audio processor does the charging and reports through `qcom_battmgr`. Charging was only observed, never changed. Open: charge limit.
The percentage shown stays high at first; use the charge counter to measure.

## Heat

- All 13 CPU sensors slow their own cluster from 80 °C. The stock value of 90 °C was too late here: one sensor reached 95 °C within seconds.
  With 80 °C a minute of full load peaked at 89 °C.
- The GPU slows down from 85 °C.
- Stock also limits by surface temperature from about 39 °C. Not done here.

## Memory speed

The boot process votes for full speed (3196 MHz) until the driver `icc-bwmon` takes over. Android has to load it (`modules.load`);
without it the votes stay for ever. **Released in normal use since 2026-12-24.**

- The storage clock at 300 MHz needs the core rail CX at turbo (384). Motorola's nominal level (256) is not enough once the buses run
  slower: NAC frames and expired replay timers after hibern8. The Lenovo Y700 port found the same.
- Tested with kernel r13: 12 of 12 rounds of idle and reading with read-only disks, 9 of 9 rounds of writing, idle and
  comparing in normal use, no storage errors. Not tested: days of use, and how much power it saves.
- `icc-bwmon` raises the speed under load.

The GPU votes for memory speed as well (`gfx-mem`), with the vendor's value for each of its clocks, capped at 3196 MHz, and only while it runs. Before, memory
followed the processor alone, and the GPU waited for it.

## Sleep

`s2idle` works: the phone sleeps and wakes by key, touch, finger, timer and Wi-Fi. The CPU cluster reaches its deepest state. `deep` makes the
Wi-Fi chip lose its state.

**The whole chip sleeps** since 2026-12-25 (`aosd`, `cxsd` and `ddr` in `/sys/kernel/debug/qcom_stats` rise). With Wi-Fi connected and the modem
quiet, 22.6 of 31 s, while another computer pinged the phone every 4 s; all 6 pings were answered. A SIM that no network accepts keeps the
modem searching, and little deep sleep remains. What held it awake:

| Holder | State |
| --- | --- |
| Memory votes of the boot process | gone, see above |
| PCIe link of the Wi-Fi chip | the audio processor takes it over in sleep, as with stock. It did not at first, because the event that tells it about an idle link (`L1SUB_TIMEOUT`) was masked |
| Display clocks | the controller still holds MMCX at 64 with the screen off, seen before sleep |
| USB | held CX and MX at 256 even without a cable, because `dwc3` starts with runtime power saving forbidden. `init` now writes `auto` to `power/control`: both fall to 64 |
| Serial port, one I2C bus | seen before sleep, not measured in sleep |

All must go before a counter moves, so use the counters to judge a change. One test without the Wi-Fi chip did not come back from sleep. Repeat such tests only
with the watchdog armed.
`clk_summary` and `regulator_summary` wake what they show: read `runtime_status` and the power domains first.

Measured on 2026-12-22, before any sleep, screen off: 330 mA, 1.45 W. On an earlier r22 run with airplane mode and Wi-Fi, the charge counter fell by
17 mAh in 7.7 h (2.2 mA average) with 96% deep sleep. Later a Bluetooth UART failure kept
the phone awake at about 63 mA. The interrupt fix passed short sleeps. The rare failure
has not been reproduced. These figures do not establish normal cellular drain.
A wake lock keeps the phone awake while a computer is connected, because suspending the USB link wakes it at once.
