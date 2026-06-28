#!/usr/bin/env bash

asus_status_help() {
  cat <<'EOF'
Usage:
  asus status
EOF
}

asus_status_text() {
  local battery status threshold health mode ac temp driver governor
  battery="$(asus_battery_percent_from_capacity_or_current 2>/dev/null || printf 'unknown')"
  status="$(read_file "$(asus_find_battery_dir)/status" 2>/dev/null || printf 'unknown')"
  threshold="unknown"
  if p="$(asus_battery_threshold_path 2>/dev/null)"; then
    threshold="$(read_file "$p" 2>/dev/null || printf 'unknown')"
  fi
  health="$(asus_battery_health_percent 2>/dev/null || printf 'unknown')"
  mode="$(asus_platform_profile_current 2>/dev/null || printf 'unknown')"
  ac="$(asus_ac_online 2>/dev/null || printf 'unknown')"
  temp="$(asus_thermal_temp_c 2>/dev/null || printf 'unknown')"
  driver="$(asus_cpu_scaling_driver 2>/dev/null || printf 'unknown')"
  governor="$(asus_cpu_scaling_governor 2>/dev/null || printf 'unknown')"

  printf '%s\n' "$(c "$C_BOLD" "Status")"
  printf '  %-14s %s\n' "Battery:" "${battery}%"
  printf '  %-14s %s\n' "Battery state:" "$status"
  printf '  %-14s %s%%\n' "Threshold:" "$threshold"
  printf '  %-14s %s%%\n' "Health:" "$health"
  printf '  %-14s %s\n' "Mode:" "$(asus_mode_label "$mode")"
  printf '  %-14s %s\n' "AC:" "$(asus_bool_yesno "$ac")"
  printf '  %-14s %s°C\n' "Temp:" "$temp"
  printf '  %-14s %s\n' "CPU driver:" "$driver"
  printf '  %-14s %s\n' "Governor:" "$governor"
}

asus_status_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_status_help
      return 0
      ;;
  esac
  asus_status_text
}