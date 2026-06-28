#!/usr/bin/env bash

asus_doctor_help() {
  cat <<'EOF'
Usage:
  asus doctor
  asus doctor --json
  asus doctor --fix

Options:
  --json    Print JSON output
  --fix     Try a limited set of safe fixes
EOF
}

asus_doctor_run_fix() {
  if has_cmd systemctl; then
    if ! systemctl is-active --quiet power-profiles-daemon 2>/dev/null; then
      if has_cmd sudo; then
        sudo systemctl enable --now power-profiles-daemon >/dev/null 2>&1 || true
      fi
    fi
  fi
}

asus_doctor_cmd() {
  local want_json=0 want_fix=0 arg
  for arg in "$@"; do
    case "$arg" in
      -h|--help|help)
        asus_doctor_help
        return 0
        ;;
      --json) want_json=1 ;;
      --fix) want_fix=1 ;;
      *) die "unknown option for doctor: $arg" ;;
    esac
  done

  (( want_fix )) && asus_doctor_run_fix

  local asus_wmi_loaded platform_ok battery_ok mode_ok ppd_ok ac_ok health_ok cpu_ok
  local battery_path platform_path
  asus_wmi_loaded=0
  platform_ok=0
  battery_ok=0
  mode_ok=0
  ppd_ok=0
  ac_ok=0
  health_ok=0
  cpu_ok=0

  if lsmod 2>/dev/null | awk '{print $1}' | grep -qx 'asus_wmi'; then
    asus_wmi_loaded=1
  fi

  if battery_path="$(asus_battery_threshold_path 2>/dev/null)"; then
    battery_ok=1
  fi

  if platform_path="$(asus_platform_profile_path 2>/dev/null)"; then
    platform_ok=1
  fi

  if has_cmd powerprofilesctl; then
    ppd_ok=1
    if powerprofilesctl get >/dev/null 2>&1; then
      mode_ok=1
    fi
  fi

  if asus_find_ac_dir >/dev/null 2>&1; then
    ac_ok=1
  fi

  if asus_battery_design_path >/dev/null 2>&1 && asus_battery_full_path >/dev/null 2>&1; then
    health_ok=1
  fi

  if asus_cpu_scaling_driver >/dev/null 2>&1; then
    cpu_ok=1
  fi

  if [[ "$want_json" -eq 1 ]]; then
    printf '{'
    printf '%s,' "$(asus_json_kv_bool "asus_wmi" "$([[ $asus_wmi_loaded -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "battery_threshold" "$([[ $battery_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "platform_profile" "$([[ $platform_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "power_profiles_daemon" "$([[ $ppd_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "mode_accessible" "$([[ $mode_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "ac_adapter" "$([[ $ac_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "battery_health" "$([[ $health_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s,' "$(asus_json_kv_bool "cpu_driver" "$([[ $cpu_ok -eq 1 ]] && echo true || echo false)")"
    printf '%s' "$(asus_json_kv_string "summary" "$(
      if [[ $asus_wmi_loaded -eq 1 && $battery_ok -eq 1 && $platform_ok -eq 1 ]]; then
        printf 'ok'
      else
        printf 'check-needed'
      fi
    )")"
    printf '}\n'
    return 0
  fi

  printf '%s\n' "$(c "$C_BOLD" "Doctor")"
  printf '  %-28s %s\n' "ASUS WMI:" "$( [[ $asus_wmi_loaded -eq 1 ]] && echo "OK" || echo "Missing" )"
  printf '  %-28s %s\n' "Battery threshold:" "$( [[ $battery_ok -eq 1 ]] && echo "OK" || echo "Missing" )"
  printf '  %-28s %s\n' "Platform profile:" "$( [[ $platform_ok -eq 1 ]] && echo "OK" || echo "Missing" )"
  printf '  %-28s %s\n' "Power profiles daemon:" "$( [[ $ppd_ok -eq 1 ]] && echo "Installed" || echo "Missing" )"
  printf '  %-28s %s\n' "Mode access:" "$( [[ $mode_ok -eq 1 ]] && echo "OK" || echo "Unavailable" )"
  printf '  %-28s %s\n' "AC adapter:" "$( [[ $ac_ok -eq 1 ]] && echo "OK" || echo "Missing" )"
  printf '  %-28s %s\n' "Battery health data:" "$( [[ $health_ok -eq 1 ]] && echo "OK" || echo "Missing" )"
  printf '  %-28s %s\n' "CPU scaling driver:" "$( [[ $cpu_ok -eq 1 ]] && echo "OK" || echo "Missing" )"

  if [[ $asus_wmi_loaded -eq 1 && $battery_ok -eq 1 && $platform_ok -eq 1 ]]; then
    ok "Everything looks usable"
  else
    warn "Some features are not available on this system"
  fi
}