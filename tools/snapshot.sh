#!/system/bin/sh
# Read from an existing shell. Do not mount debugfs or change power state.
uname -r
cat /proc/uptime
show_value() {
    if [ -r "$1" ]; then
        printf '%s ' "${1##*/}"
        cat "$1"
    fi
}
show_value /sys/power/mem_sleep
for key in success fail last_failed_step; do
    show_value "/sys/power/suspend_stats/$key"
done
for key in status charge_counter current_now voltage_now temp; do
    show_value "/sys/class/power_supply/qcom-battmgr-bat/$key"
done
show_value /sys/class/power_supply/qcom-battmgr-usb/online
for state in aosd cxsd ddr; do
    file=/sys/kernel/debug/qcom_stats/$state
    if [ -r "$file" ]; then
        printf '%s ' "$state"
        grep Accum "$file"
    fi
done
for service in vendor.hexagonrpcd-sdsp vendor.sensors-default; do
    printf '%s ' "$service"
    getprop "init.svc.$service"
done
grep -E '^(ath11k(_pci)?|hci_uart|icc_bwmon|qcom_q6v5_pas) ' /proc/modules | cut -d' ' -f1
if log=$(dmesg 2>/dev/null); then
    for pattern in 'firmware crashed' 'already resetting' 'nobody cared' 'NAC_RECEIVED' 'WARNING:'; do
        printf '%s ' "$pattern"
        printf '%s\n' "$log" | grep -ic "$pattern" || :
    done
fi
