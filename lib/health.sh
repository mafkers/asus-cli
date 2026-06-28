#!/usr/bin/env bash

asus_health_help() {
  cat <<'EOF'
Usage:
  asus health
EOF
}

asus_health_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_health_help
      return 0
      ;;
  esac

  local health wear full design
  full="$(read_file "$(asus_battery_full_path)" 2>/dev/null || printf '')"
  design="$(read_file "$(asus_battery_design_path)" 2>/dev/null || printf '')"

  if [[ -z "$full" || -z "$design" ]]; then
    die "battery health data not available on this system"
  fi

  health="$(asus_battery_health_percent)"
  wear="$(asus_battery_wear_percent)"

  printf '%s\n' "$(c "$C_BOLD" "Battery health")"
  printf '  %-12s %s%%\n' "Health:" "$health"
  printf '  %-12s %s%%\n' "Wear:" "$wear"
  printf '  %-12s %s\n' "Full:" "$full"
  printf '  %-12s %s\n' "Design:" "$design"
}