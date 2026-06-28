#!/usr/bin/env bash

asus_capabilities_help() {
  cat <<'EOF'
Usage:
  asus capabilities
EOF
}

asus_capabilities_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_capabilities_help
      return 0
      ;;
  esac

  local battery_ok mode_ok platform_ok ppd_ok health_ok ac_ok cpu_ok
  battery_ok=0
  mode_ok=0
  platform_ok=0
  ppd_ok=0
  health_ok=0
  ac_ok=0
  cpu_ok=0

  asus_battery_threshold_path >/dev/null 2>&1 && battery_ok=1
  asus_platform_profile_path >/dev/null 2>&1 && platform_ok=1
  has_cmd powerprofilesctl && ppd_ok=1
  asus_battery_design_path >/dev/null 2>&1 && asus_battery_full_path >/dev/null 2>&1 && health_ok=1
  asus_find_ac_dir >/dev/null 2>&1 && ac_ok=1
  asus_cpu_scaling_driver >/dev/null 2>&1 && cpu_ok=1

  if [[ $ppd_ok -eq 1 ]]; then
    mode_ok=1
  elif [[ $platform_ok -eq 1 ]]; then
    mode_ok=1
  fi

  printf '%s\n' "$(c "$C_BOLD" "Capabilities")"
  printf '  %-24s %s\n' "Battery threshold:" "$( [[ $battery_ok -eq 1 ]] && echo "Yes" || echo "No" )"
  printf '  %-24s %s\n' "Power modes:" "$( [[ $mode_ok -eq 1 ]] && echo "Yes" || echo "No" )"
  printf '  %-24s %s\n' "Platform profile:" "$( [[ $platform_ok -eq 1 ]] && echo "Yes" || echo "No" )"
  printf '  %-24s %s\n' "PowerProfilesDaemon:" "$( [[ $ppd_ok -eq 1 ]] && echo "Yes" || echo "No" )"
  printf '  %-24s %s\n' "Battery health:" "$( [[ $health_ok -eq 1 ]] && echo "Yes" || echo "No" )"
  printf '  %-24s %s\n' "AC adapter:" "$( [[ $ac_ok -eq 1 ]] && echo "Yes" || echo "No" )"
  printf '  %-24s %s\n' "CPU driver:" "$( [[ $cpu_ok -eq 1 ]] && echo "Yes" || echo "No" )"
}