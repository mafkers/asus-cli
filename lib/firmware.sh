#!/usr/bin/env bash

asus_firmware_help() {
  cat <<'EOF'
Usage:
  asus firmware
EOF
}

asus_firmware_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_firmware_help
      return 0
      ;;
  esac

  local bios bios_date board vendor product
  bios="$(read_file /sys/devices/virtual/dmi/id/bios_version 2>/dev/null || printf 'unknown')"
  bios_date="$(read_file /sys/devices/virtual/dmi/id/bios_date 2>/dev/null || printf 'unknown')"
  board="$(read_file /sys/devices/virtual/dmi/id/board_name 2>/dev/null || printf 'unknown')"
  vendor="$(read_file /sys/devices/virtual/dmi/id/sys_vendor 2>/dev/null || printf 'unknown')"
  product="$(read_file /sys/devices/virtual/dmi/id/product_name 2>/dev/null || printf 'unknown')"

  printf '%s\n' "$(c "$C_BOLD" "Firmware")"
  printf '  %-12s %s\n' "Vendor:" "$vendor"
  printf '  %-12s %s\n' "Product:" "$product"
  printf '  %-12s %s\n' "Board:" "$board"
  printf '  %-12s %s\n' "BIOS:" "$bios"
  printf '  %-12s %s\n' "Date:" "$bios_date"
}