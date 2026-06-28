#!/usr/bin/env bash

asus_battery_help() {
  cat <<'EOF'
Usage:
  asus battery
  asus battery <value>

Values:
  60         Set limit to 60%
  80         Set limit to 80%
  100        Set limit to 100%
  desk       Alias for 60%
  balanced   Alias for 80%
  travel     Alias for 100%
  max        Alias for 100%

Examples:
  asus battery
  asus battery 80
EOF
}

asus_battery_show() {
  local bat threshold status capacity ac
  bat="$(asus_find_battery_dir)" || die "battery device not found"
  threshold="unsupported"
  status="$(read_file "$bat/status" 2>/dev/null || printf 'unknown')"
  capacity="$(read_file "$bat/capacity" 2>/dev/null || printf 'unknown')"
  ac="$(asus_ac_online 2>/dev/null || printf 'unknown')"

  if threshold_path="$(asus_battery_threshold_path 2>/dev/null)"; then
    threshold="$(read_file "$threshold_path" 2>/dev/null || printf 'unknown')"
  fi

  printf '%s\n' "$(c "$C_BOLD" "Battery")"
  printf '  %-12s %s\n' "Device:" "${bat##*/}"
  printf '  %-12s %s%%\n' "Capacity:" "$capacity"
  printf '  %-12s %s\n' "Status:" "$status"
  printf '  %-12s %s\n' "AC:" "$(asus_bool_yesno "$ac")"
  printf '  %-12s %s\n' "Threshold:" "$threshold"
}

asus_battery_set() {
  local input="$1"
  local value

  case "${input,,}" in
    60|desk|desktop|office) value=60 ;;
    80|balanced|std|normal) value=80 ;;
    100|max|travel|full) value=100 ;;
    *)
      if asus_percent_valid "$input"; then
        value="$input"
      else
        die "invalid battery value: $input"
      fi
      ;;
  esac

  local path
  path="$(asus_battery_threshold_path)" || die "battery threshold not supported on this system"
  write_file "$path" "$value" || die "failed to write battery threshold (try sudo)"
  ok "battery threshold set to ${value}%"
}

asus_battery_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_battery_help
      ;;
    "")
      asus_battery_show
      ;;
    *)
      asus_battery_set "$1"
      ;;
  esac
}