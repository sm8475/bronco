#!/system/bin/sh
# Read from an existing shell. Do not mount debugfs or change power state.
uname -r
cat /proc/uptime
for file in /sys/power/mem_sleep /sys/power/suspend_stats/{success,fail,last_failed_step} \
    /sys/class/power_supply/qcom-battmgr-bat/{status,charge_counter,current_now,voltage_now,temp} \
    /sys/class/power_supply/qcom-battmgr-usb/online; do
    if [ -r "$file" ]; then
        printf '%s ' "${file##*/}"
        cat "$file"
    fi
done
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
