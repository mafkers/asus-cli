#!/usr/bin/env bash

asus_cpu_help() {
  cat <<'EOF'
Usage:
  asus cpu
EOF
}

asus_cpu_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_cpu_help
      return 0
      ;;
  esac

  local driver governor freq boost
  driver="$(asus_cpu_scaling_driver 2>/dev/null || printf 'unknown')"
  governor="$(asus_cpu_scaling_governor 2>/dev/null || printf 'unknown')"
  freq="$(asus_cpu_current_freq 2>/dev/null || printf 'unknown')"
  boost="unknown"

  if p="$(asus_cpu_boost_path 2>/dev/null)"; then
    boost="$(read_file "$p" 2>/dev/null || printf 'unknown')"
  fi

  printf '%s\n' "$(c "$C_BOLD" "CPU information")"
  printf '  %-12s %s\n' "Driver:" "$driver"
  printf '  %-12s %s\n' "Governor:" "$governor"
  printf '  %-12s %s\n' "Current MHz:" "$freq"
  printf '  %-12s %s\n' "Boost:" "$(asus_bool_yesno "$boost")"
}