#!/bin/bash
# Outputs key=value lines of live system info for the Radius Tech HUD wallpaper
read -r _ u n s i w x y z _ < /proc/stat
echo "cpu=$((u+n+s+x+y+z)) $((i+w))"
awk '/^MemTotal/{t=$2}/^MemAvailable/{a=$2}/^SwapTotal/{st=$2}/^SwapFree/{sf=$2}END{print "mem="t-a" "t; print "swap="st-sf" "st}' /proc/meminfo
rx=0; tx=0; for d in /sys/class/net/*; do [ "${d##*/}" = lo ] && continue; rx=$((rx+$(cat $d/statistics/rx_bytes))); tx=$((tx+$(cat $d/statistics/tx_bytes))); done
echo "net=$rx $tx"
df -B1 / | awk 'NR==2{print "disk="$3" "$2}'
read -r up _ < /proc/uptime; echo "uptime=${up%.*}"
read -r l1 l2 l3 pr _ < /proc/loadavg; echo "load=$l1 $l2 $l3"; echo "procs=${pr#*/}"
# Fan speeds (asus hwmon): more meaningful than this CPU's Tctl "temperature"
fans=""; for h in /sys/class/hwmon/hwmon*; do [ "$(cat $h/name)" = asus ] && for f in $h/fan*_input; do fans="$fans $(cat $f)"; done; done
echo "fans=${fans# }"
b=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1); [ -n "$b" ] && echo "bat=$(cat $b/capacity) $(cat $b/status)"
echo "host=$(cat /proc/sys/kernel/hostname)"; echo "user=${USER:-$(id -un)}"; echo "kernel=$(uname -r)"; echo "cores=$(nproc)"
echo "ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $2" "$4}' | head -1)"
ps -eo pcpu,pmem,comm --sort=-pcpu --no-headers | grep -vE " (ps|sysinfo.sh|bash|sh|awk|head|grep)$" | head -6 | awk '{print "top="$1" "$2" "$3}'
journalctl -n 6 -o short --no-pager -q 2>/dev/null | cut -c17- | sed "s/^$(cat /proc/sys/kernel/hostname) //" | sed -E "s/([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}/XX:XX:XX:XX:XX:XX/g" | cut -c1-80 | sed "s/^/log=/"
