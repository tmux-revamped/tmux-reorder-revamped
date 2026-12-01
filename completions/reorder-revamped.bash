# shellcheck shell=bash

_reorder_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_reorder_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _reorder_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  --mode)
    _reorder_revamped_reply -W "insert swap" -- "${cur}" || :
    return
    ;;
  --live)
    _reorder_revamped_reply -W "on off" -- "${cur}" || :
    return
    ;;
  --edges)
    _reorder_revamped_reply -W "on off" -- "${cur}" || :
    return
    ;;
  --timeout)
    return
    ;;
  --swipe)
    _reorder_revamped_reply -W "on off" -- "${cur}" || :
    return
    ;;
  edge)
    _reorder_revamped_reply -W "first last trailing" -- "${cur}" || :
    return
    ;;
  *) ;;
  esac

  _reorder_revamped_reply -W "apply list grab slide drop edge swipe doctor version help --json --theme --mode --live --edges --timeout --swipe" -- "${cur}" || :
}

complete -F _reorder_revamped reorder-revamped
