#!/usr/bin/env bash

asus_monitor_help() {
  cat <<'EOF'
Usage:
  asus monitor
  asus monitor --interval 2
  asus monitor --compact
EOF
}

asus_monitor_compact() {
  local battery health mode temp ac threshold
  battery="$(asus_battery_percent_from_capacity_or_current 2>/dev/null || printf 'unknown')"
  health="$(asus_battery_health_percent 2>/dev/null || printf 'unknown')"
  mode="$(asus_platform_profile_current 2>/dev/null || printf 'unknown')"
  temp="$(asus_thermal_temp_c 2>/dev/null || printf 'unknown')"
  ac="$(asus_ac_online 2>/dev/null || printf 'unknown')"
  threshold="unknown"
  if p="$(asus_battery_threshold_path 2>/dev/null)"; then
    threshold="$(read_file "$p" 2>/dev/null || printf 'unknown')"
  fi

  printf 'Battery    : %s%%\n' "$battery"
  printf 'Health     : %s%%\n' "$health"
  printf 'Mode       : %s\n' "$(asus_mode_label "$mode")"
  printf 'Temp       : %s°C\n' "$temp"
  printf 'AC         : %s\n' "$(asus_bool_yesno "$ac")"
  printf 'Threshold  : %s%%\n' "$threshold"
}

asus_monitor_full() {
  clear
  printf '%s\n' "$(c "$C_BOLD" "ASUS Monitor")"
  printf '%s\n' "$(c "$C_DIM" "Press Ctrl+C to stop")"
  printf '\n'
  asus_status_text
}

asus_monitor_cmd() {
  local interval=1 compact=0 arg
  while [[ $# -gt 0 ]]; do
    arg="$1"
    shift || true
    case "$arg" in
      -h|--help|help)
        asus_monitor_help
        return 0
        ;;
      --compact)
        compact=1
        ;;
      --interval)
        interval="${1:-1}"
        shift || true
        ;;
      *)
        die "unknown option for monitor: $arg"
        ;;
    esac
  done

  trap 'printf "\n"; exit 0' INT TERM

  while true; do
    if [[ $compact -eq 1 ]]; then
      clear
      asus_monitor_compact
    else
      asus_monitor_full
    fi
    sleep "$interval"
  done
}