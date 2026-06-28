_asus()
{
  local cur prev words cword
  _init_completion -n : || return

  local commands="help version info doctor status monitor battery mode health cpu firmware capabilities"
  local battery_values="60 80 100 desk balanced travel max"
  local mode_values="quiet balanced performance power-saver"

  if [[ $cword -eq 1 ]]; then
    COMPREPLY=( $(compgen -W "$commands" -- "$cur") )
    return 0
  fi

  case "${words[1]}" in
    battery)
      COMPREPLY=( $(compgen -W "$battery_values" -- "$cur") )
      ;;
    mode)
      COMPREPLY=( $(compgen -W "$mode_values" -- "$cur") )
      ;;
    doctor|monitor)
      COMPREPLY=( $(compgen -W "--help -h --json --fix --compact --interval" -- "$cur") )
      ;;
    *)
      COMPREPLY=()
      ;;
  esac
}

complete -F _asus asus