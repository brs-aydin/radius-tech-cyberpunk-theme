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
# Power in microwatts, only where it is really measured: the battery's discharge rate while unplugged (= what the
# whole machine draws) or its charge rate while charging. On AC with a full battery there is nothing to measure.
if [ -n "$b" ]; then
  st=$(cat "$b/status"); pw=$(cat "$b/power_now" 2>/dev/null)
  [ -z "$pw" ] && [ -r "$b/current_now" ] && [ -r "$b/voltage_now" ] && pw=$(( $(cat "$b/current_now") * $(cat "$b/voltage_now") / 1000000 ))
  pw=${pw#-}; ac=""
  for o in /sys/class/power_supply/*/online; do
    [ -r "$o" ] && [ "$(cat "${o%/online}/type" 2>/dev/null)" != Battery ] || continue
    ac=$(cat "$o"); [ "$ac" = 1 ] && break
  done
  [ -z "$ac" ] && { [ "$st" = Discharging ] && ac=0 || ac=1; }
  if [ "$st" = Charging ]; then m=chg; elif [ "$ac" = 0 ]; then m=bat; else m=ac; fi
  echo "power=${pw:-0} $m"
  # No meter on mains, so hand the HUD this machine's own on-battery range (10th and 90th percentile of the real
  # discharge rates upower has logged, in microwatts). It scales between the two with CPU load to estimate the draw.
  [ "$m" != bat ] && awk '$3=="discharging" && $2>=2 && $2<300 {print $2}' /var/lib/upower/history-rate-*.dat 2>/dev/null | LC_ALL=C sort -n |
    awk '{a[NR]=$1} END{if (NR>=20) printf "pmodel=%d %d\n", a[int(NR*0.1)+1]*1e6, a[int(NR*0.9)+1]*1e6}'
fi
echo "host=$(cat /proc/sys/kernel/hostname)"; echo "user=${USER:-$(id -un)}"; echo "kernel=$(uname -r)"; echo "cores=$(nproc)"
echo "ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $2" "$4}' | head -1)"
ps -eo pcpu,pmem,comm --sort=-pcpu --no-headers | grep -vE " (ps|sysinfo.sh|bash|sh|awk|head|grep)$" | head -6 | awk '{print "top="$1" "$2" "$3}'
journalctl -n 6 -o short --no-pager -q 2>/dev/null | cut -c17- | sed "s/^$(cat /proc/sys/kernel/hostname) //" | sed -E "s/([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}/XX:XX:XX:XX:XX:XX/g" | cut -c1-80 | sed "s/^/log=/"
