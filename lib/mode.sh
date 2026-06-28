#!/usr/bin/env bash

asus_mode_help() {
  cat <<'EOF'
Usage:
  asus mode
  asus mode quiet
  asus mode balanced
  asus mode performance

Aliases:
  quiet       power-saver
  balanced    balanced
  performance performance
EOF
}

asus_mode_show() {
  local current choices
  current="unknown"
  choices="unknown"

  if has_cmd powerprofilesctl; then
    current="$(asus_powerprofiles_current 2>/dev/null || printf 'unknown')"
    choices="$(powerprofilesctl 2>/dev/null | sed -n 's/^[* ]*//p' | tr '\n' ' ' | sed 's/[[:space:]]\+$//')"
  elif ppath="$(asus_platform_profile_path 2>/dev/null)"; then
    current="$(read_file "$ppath" 2>/dev/null || printf 'unknown')"
    choices="$(asus_platform_profile_choices 2>/dev/null || printf 'unknown')"
  fi

  printf '%s\n' "$(c "$C_BOLD" "Power mode")"
  printf '  %-12s %s\n' "Current:" "$(asus_mode_label "$current")"
  printf '  %-12s %s\n' "Available:" "$choices"
}

asus_mode_set() {
  local requested normalized
  requested="${1:-}"
  [[ -n "$requested" ]] || die "mode value is required"

  normalized="$(asus_norm_mode "$requested")" || die "invalid mode: $requested"

  if has_cmd powerprofilesctl; then
    case "$normalized" in
      quiet) powerprofilesctl set power-saver >/dev/null ;;
      balanced) powerprofilesctl set balanced >/dev/null ;;
      performance) powerprofilesctl set performance >/dev/null ;;
    esac
    ok "mode set to $(asus_mode_label "$normalized")"
    return 0
  fi

  local path
  path="$(asus_platform_profile_path)" || die "platform_profile not supported on this system"

  write_file "$path" "$normalized" || die "failed to write platform_profile (try sudo)"
  ok "mode set to $(asus_mode_label "$normalized")"
}

asus_mode_cmd() {
  case "${1:-}" in
    -h|--help|help)
      asus_mode_help
      ;;
    "")
      asus_mode_show
      ;;
    *)
      asus_mode_set "$1"
      ;;
  esac
}