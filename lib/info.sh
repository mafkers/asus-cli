#!/usr/bin/env bash

asus_info_help() {
  cat <<'EOF'
Usage:
  asus info
EOF
}

asus_info_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_info_help
      return 0
      ;;
  esac

  local model vendor version bios kernel cpu profile battery ac
  model="$(read_file /sys/devices/virtual/dmi/id/product_name 2>/dev/null || printf 'unknown')"
  vendor="$(read_file /sys/devices/virtual/dmi/id/sys_vendor 2>/dev/null || printf 'unknown')"
  version="$(read_file /sys/devices/virtual/dmi/id/product_version 2>/dev/null || printf 'unknown')"
  bios="$(read_file /sys/devices/virtual/dmi/id/bios_version 2>/dev/null || printf 'unknown')"
  kernel="$(uname -r)"
  cpu="$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null || printf 'unknown')"
  profile="$(asus_platform_profile_current 2>/dev/null || printf 'unknown')"
  battery="$(asus_find_battery_dir 2>/dev/null | xargs -r basename || printf 'unknown')"
  ac="$(asus_ac_online 2>/dev/null || printf 'unknown')"

  printf '%s\n' "$(c "$C_BOLD" "System information")"
  printf '  %-12s %s\n' "Model:" "$model $version"
  printf '  %-12s %s\n' "Vendor:" "$vendor"
  printf '  %-12s %s\n' "Kernel:" "$kernel"
  printf '  %-12s %s\n' "BIOS:" "$bios"
  printf '  %-12s %s\n' "CPU:" "$cpu"
  printf '  %-12s %s\n' "Profile:" "$(asus_mode_label "$profile")"
  printf '  %-12s %s\n' "Battery:" "$battery"
  printf '  %-12s %s\n' "AC:" "$(asus_bool_yesno "$ac")"
}