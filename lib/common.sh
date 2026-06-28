#!/usr/bin/env bash

ASUS_APP_NAME="${ASUS_APP_NAME:-asus}"
ASUS_APP_VERSION="${ASUS_APP_VERSION:-1.0.0}"

die() {
  printf '%s\n' "$(c "$C_RED" "asus: $*")" >&2
  exit 1
}

warn() {
  printf '%s\n' "$(c "$C_YELLOW" "warning: $*")" >&2
}

ok() {
  printf '%s\n' "$(c "$C_GREEN" "✓ $*")"
}

info() {
  printf '%s\n' "$(c "$C_CYAN" "$*")"
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

read_file() {
  local file="$1"
  [[ -r "$file" ]] || return 1
  tr -d '\n' < "$file"
}

write_file() {
  local file="$1"
  local value="$2"
  [[ -e "$file" ]] || return 1

  if [[ -w "$file" ]]; then
    printf '%s\n' "$value" > "$file"
  elif has_cmd sudo; then
    printf '%s\n' "$value" | sudo tee "$file" >/dev/null
  else
    return 1
  fi
}

first_existing() {
  local item
  for item in "$@"; do
    [[ -e "$item" ]] && { printf '%s\n' "$item"; return 0; }
  done
  return 1
}

asus_find_battery_dir() {
  local d
  for d in /sys/class/power_supply/BAT* /sys/class/power_supply/BATT* /sys/class/power_supply/BATTERY*; do
    [[ -d "$d" ]] || continue
    if [[ -f "$d/status" ]] || [[ -f "$d/capacity" ]]; then
      printf '%s\n' "$d"
      return 0
    fi
  done
  return 1
}

asus_find_ac_dir() {
  local d
  for d in /sys/class/power_supply/AC* /sys/class/power_supply/ADP* /sys/class/power_supply/MAINS*; do
    [[ -d "$d" ]] || continue
    if [[ -f "$d/online" ]]; then
      printf '%s\n' "$d"
      return 0
    fi
  done
  return 1
}

asus_battery_threshold_path() {
  local bat
  bat="$(asus_find_battery_dir)" || return 1
  first_existing "$bat/charge_control_end_threshold" "$bat/charge_stop_threshold"
}

asus_platform_profile_path() {
  first_existing /sys/firmware/acpi/platform_profile
}

asus_platform_profile_choices_path() {
  first_existing /sys/firmware/acpi/platform_profile_choices
}

asus_cpu_scaling_driver() {
  local p
  p="/sys/devices/system/cpu/cpu0/cpufreq/scaling_driver"
  [[ -r "$p" ]] && read_file "$p" && return 0
  p="/sys/devices/system/cpu/cpufreq/policy0/scaling_driver"
  [[ -r "$p" ]] && read_file "$p" && return 0
  return 1
}

asus_cpu_scaling_governor() {
  local p
  p="/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"
  [[ -r "$p" ]] && read_file "$p" && return 0
  p="/sys/devices/system/cpu/cpufreq/policy0/scaling_governor"
  [[ -r "$p" ]] && read_file "$p" && return 0
  return 1
}

asus_cpu_current_freq() {
  local p
  p="/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq"
  [[ -r "$p" ]] && read_file "$p" && return 0
  p="/sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq"
  [[ -r "$p" ]] && read_file "$p" && return 0
  return 1
}

asus_cpu_boost_path() {
  first_existing /sys/devices/system/cpu/cpufreq/boost /sys/devices/system/cpu/cpu0/cpufreq/boost
}

asus_percent_valid() {
  [[ "${1:-}" =~ ^[0-9]+$ ]] && (( 1 <= 10#$1 && 10#$1 <= 100 ))
}

asus_norm_mode() {
  case "${1,,}" in
    quiet|power-saver|powersaver|silent) printf 'quiet' ;;
    balanced|normal|std) printf 'balanced' ;;
    performance|perf|turbo) printf 'performance' ;;
    *) return 1 ;;
  esac
}

asus_mode_label() {
  case "${1,,}" in
    quiet|power-saver|powersaver|silent) printf 'Quiet' ;;
    balanced|normal|std) printf 'Balanced' ;;
    performance|perf|turbo) printf 'Performance' ;;
    *) printf '%s' "$1" ;;
  esac
}

asus_threshold_label() {
  case "$1" in
    60) printf 'Desk' ;;
    80) printf 'Balanced' ;;
    100) printf 'Travel / Full' ;;
    *) printf '%s%%' "$1" ;;
  esac
}

asus_json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

asus_json_kv_string() {
  printf '"%s":"%s"' "$1" "$(asus_json_escape "$2")"
}

asus_json_kv_bool() {
  if [[ "$2" == "true" ]]; then
    printf '"%s":true' "$1"
  else
    printf '"%s":false' "$1"
  fi
}

asus_json_kv_num() {
  printf '"%s":%s' "$1" "${2:-0}"
}

asus_battery_metric_kind() {
  local bat
  bat="$(asus_find_battery_dir)" || return 1
  if [[ -r "$bat/energy_full" ]] && [[ -r "$bat/energy_full_design" ]]; then
    printf 'energy'
  elif [[ -r "$bat/charge_full" ]] && [[ -r "$bat/charge_full_design" ]]; then
    printf 'charge'
  else
    return 1
  fi
}

asus_battery_full_path() {
  local bat kind
  bat="$(asus_find_battery_dir)" || return 1
  kind="$(asus_battery_metric_kind)" || return 1
  case "$kind" in
    energy) printf '%s\n' "$bat/energy_full" ;;
    charge) printf '%s\n' "$bat/charge_full" ;;
  esac
}

asus_battery_design_path() {
  local bat kind
  bat="$(asus_find_battery_dir)" || return 1
  kind="$(asus_battery_metric_kind)" || return 1
  case "$kind" in
    energy) printf '%s\n' "$bat/energy_full_design" ;;
    charge) printf '%s\n' "$bat/charge_full_design" ;;
  esac
}

asus_battery_percent_from_capacity_or_current() {
  local bat
  bat="$(asus_find_battery_dir)" || return 1
  if [[ -r "$bat/capacity" ]]; then
    read_file "$bat/capacity"
    return 0
  fi
  return 1
}

asus_battery_health_percent() {
  local full design
  full="$(read_file "$(asus_battery_full_path)")" || return 1
  design="$(read_file "$(asus_battery_design_path)")" || return 1
  awk -v f="$full" -v d="$design" 'BEGIN {
    if (d <= 0) { print "0"; exit }
    printf("%.0f", (f/d)*100)
  }'
}

asus_battery_wear_percent() {
  local health
  health="$(asus_battery_health_percent)" || return 1
  awk -v h="$health" 'BEGIN { printf("%.0f", 100-h) }'
}

asus_thermal_temp_c() {
  local t
  for t in /sys/class/thermal/thermal_zone*/temp; do
    [[ -r "$t" ]] || continue
    local name
    name="${t%/temp}/type"
    if [[ -r "$name" ]]; then
      local ty
      ty="$(tr '[:upper:]' '[:lower:]' < "$name")"
      case "$ty" in
        *cpu*|*x86_pkg*|*package*|*amdgpu*|*gpu*|*k10temp*)
          awk '{printf("%.1f", $1/1000)}' "$t"
          return 0
          ;;
      esac
    fi
  done
  return 1
}

asus_ac_online() {
  local ac
  ac="$(asus_find_ac_dir)" || return 1
  read_file "$ac/online"
}

asus_platform_profile_current() {
  local p
  p="$(asus_platform_profile_path)" || return 1
  read_file "$p"
}

asus_platform_profile_choices() {
  local p
  p="$(asus_platform_profile_choices_path)" || return 1
  read_file "$p"
}

asus_powerprofiles_current() {
  has_cmd powerprofilesctl || return 1
  powerprofilesctl get 2>/dev/null
}

asus_powerprofiles_available() {
  has_cmd powerprofilesctl || return 1
  powerprofilesctl 2>/dev/null | sed -n '/^\*/p'
}

asus_bool_yesno() {
  case "$1" in
    1|true|yes|on) printf 'Yes' ;;
    0|false|no|off) printf 'No' ;;
    *) printf '%s' "$1" ;;
  esac
}