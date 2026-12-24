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

Memory still runs at full speed (3196 MHz), held by the votes of the boot process. Releasing them used to stop the storage:

- Cause: the storage clock at 300 MHz needs the core rail CX at turbo (384). Motorola's nominal level (256) is not enough once the buses run
  slower. The first signs are NAC frames and expired replay timers after hibern8. The Lenovo Y700 port found the same.
- With turbo, 30 of 30 rounds of traffic and idle passed with the shipping driver, read-only disks.
- `icc-bwmon` works; it raises the speed under load.

**Next step: release the votes in normal use.** First read-only, with the owner present.

## Sleep

`s2idle` works: the phone sleeps and wakes by key, touch, finger, timer and Wi-Fi. The CPU cluster reaches its deepest state. `deep` makes the
Wi-Fi chip lose its state.

**The chip as a whole never sleeps** (`aosd`, `cxsd` and `ddr` in `/sys/kernel/debug/qcom_stats` stay 0). Known holders:

| Holder | State |
| --- | --- |
| Memory votes of the boot process | see above |
| PCIe link of the Wi-Fi chip | stock hands it to the audio processor in sleep; written, switched off (`pcie_qcom.dsp_handover`), untested |
| Display clocks | fixed |
| USB, serial port, one I2C bus | seen before sleep, not measured in sleep |

All must go before a counter moves, so use the counters to judge a change. One test without the Wi-Fi chip did not come back from sleep. Repeat such tests only
with the watchdog armed.
`clk_summary` and `regulator_summary` wake what they show: read `runtime_status` and the power domains first.

Measured on 2026-12-22, before any sleep, screen off: 330 mA, 1.45 W. Not measured since.
A wake lock keeps the phone awake while a computer is connected, because suspending the USB link wakes it at once.
