#!/bin/bash

set -euo pipefail

json_escape() {
  local s=$1
  s=${s//\\/\\\\}
  s=${s//"/\\"}
  s=${s//$'\n'/\\n}
  printf '%s' "$s"
}

fmt_gib_from_kb() {
  awk -v kb="$1" 'BEGIN { printf "%.1f", kb/1024/1024 }'
}

read_update_count() {
  local cache_dir cache_file now cached_at cached_count

  cache_dir="$HOME/.cache/waybar"
  cache_file="$cache_dir/update-count"
  now=$(date +%s)

  mkdir -p "$cache_dir"

  if [[ -f $cache_file ]]; then
    IFS='|' read -r cached_at cached_count < "$cache_file" || true
    if [[ ${cached_at:-0} =~ ^[0-9]+$ ]] && [[ ${cached_count:-0} =~ ^[0-9]+$ ]] && (( now - cached_at < 1800 )); then
      printf '%s' "$cached_count"
      return
    fi
  fi

  cached_count=$(checkupdates 2>/dev/null | wc -l | tr -d ' ')
  printf '%s|%s\n' "$now" "${cached_count:-0}" > "$cache_file"
  printf '%s' "${cached_count:-0}"
}

read_omarchy_update_status() {
  if omarchy-update-available >/dev/null 2>&1; then
    printf 'available'
  else
    printf 'up to date'
  fi
}

read_cpu_usage_pct() {
  local a b
  read -r a < /proc/stat
  sleep 0.10
  read -r b < /proc/stat

  awk -v a="$a" -v b="$b" '
    BEGIN {
      split(a, A, " ");
      split(b, B, " ");

      idle1 = A[5] + A[6];
      idle2 = B[5] + B[6];

      total1 = 0;
      total2 = 0;
      for (i = 2; i <= 11; i++) {
        total1 += A[i];
        total2 += B[i];
      }

      dt = total2 - total1;
      di = idle2 - idle1;
      if (dt <= 0) {
        print 0;
        exit;
      }
      usage = int((dt - di) * 100 / dt);
      if (usage < 0) usage = 0;
      if (usage > 100) usage = 100;
      print usage;
    }
  '
}

cpu_pct=$(read_cpu_usage_pct)
loadavg=$(awk '{print $1" "$2" "$3}' /proc/loadavg)
update_count=$(read_update_count)
omarchy_update=$(read_omarchy_update_status)

mem_total_kb=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
mem_avail_kb=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
mem_used_kb=$((mem_total_kb - mem_avail_kb))
mem_pct=$((mem_used_kb * 100 / mem_total_kb))

swap_total_kb=$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)
swap_free_kb=$(awk '/^SwapFree:/ {print $2}' /proc/meminfo)
swap_used_kb=$((swap_total_kb - swap_free_kb))

disk_line=$(df -kP / | awk 'NR==2 {print $2" "$3" "$5}')
disk_total_kb=$(awk '{print $1}' <<<"$disk_line")
disk_used_kb=$(awk '{print $2}' <<<"$disk_line")
disk_pct=$(awk '{gsub(/%/,"",$3); print $3}' <<<"$disk_line")

gpu_line="GPU: n/a"
if command -v nvidia-smi >/dev/null 2>&1; then
  # name, util%, tempC, memUsedMiB, memTotalMiB
  nvsmi=$(nvidia-smi --query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1 || true)
  if [[ -n $nvsmi ]]; then
    gpu_name=$(awk -F', ' '{print $1}' <<<"$nvsmi")
    gpu_util=$(awk -F', ' '{print $2}' <<<"$nvsmi")
    gpu_temp=$(awk -F', ' '{print $3}' <<<"$nvsmi")
    gpu_mem_used=$(awk -F', ' '{print $4}' <<<"$nvsmi")
    gpu_mem_total=$(awk -F', ' '{print $5}' <<<"$nvsmi")
    gpu_line="GPU: ${gpu_name} ${gpu_util}% ${gpu_temp}C ${gpu_mem_used}/${gpu_mem_total} MiB"
  fi
fi

tooltip=$(
  printf 'Updates: %s package(s)\n' "$update_count"
  printf 'Omarchy: %s\n' "$omarchy_update"
  printf 'CPU: %s%% (load %s)\n' "$cpu_pct" "$loadavg"
  printf 'RAM: %s / %s GiB (%s%%)\n' "$(fmt_gib_from_kb "$mem_used_kb")" "$(fmt_gib_from_kb "$mem_total_kb")" "$mem_pct"
  if (( swap_total_kb > 0 )); then
    printf 'Swap: %s / %s GiB\n' "$(fmt_gib_from_kb "$swap_used_kb")" "$(fmt_gib_from_kb "$swap_total_kb")"
  fi
  printf 'Disk /: %s / %s GiB (%s%%)\n' "$(fmt_gib_from_kb "$disk_used_kb")" "$(fmt_gib_from_kb "$disk_total_kb")" "$disk_pct"
  printf '%s' "$gpu_line"
)

class="ok"
if (( mem_pct >= 85 )) || (( disk_pct >= 90 )) || (( cpu_pct >= 95 )); then
  class="warn"
fi

text='SYS'

printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' \
  "$(json_escape "$text")" \
  "$(json_escape "$tooltip")" \
  "$(json_escape "$class")"
