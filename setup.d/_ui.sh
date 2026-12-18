# shellcheck shell=bash disable=SC2034 # colors are used by the scripts that source this
# Shared output helpers for setup.sh, setup.d/ steps and doctor.sh. Sourced, not run
# (the leading _ keeps it out of the step list).
#   ✓ ok    ! todo (needs you, nothing is broken)    ✗ fail    - skip

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  B=$'\e[1m' D=$'\e[2m' RED=$'\e[31m' GRN=$'\e[32m' YEL=$'\e[33m' CYN=$'\e[36m' N=$'\e[0m'
else
  B="" D="" RED="" GRN="" YEL="" CYN="" N=""
fi
UI_LABEL=16 # width of the label column

ui_icon() {
  case "$1" in
    ok) printf '%s✓%s' "$GRN" "$N" ;;
    todo) printf '%s!%s' "$YEL" "$N" ;;
    fail) printf '%s✗%s' "$RED" "$N" ;;
    *) printf '%s-%s' "$D" "$N" ;;
  esac
}

ui_section() { printf '\n %s%s%s  %s%s%s\n' "$B" "$1" "$N" "$D" "${2:-}" "$N"; }

# ui_row status label text   (text may hold newlines; they line up under the first)
ui_row() {
  local first=1 line pad
  pad="$(printf '%*s' $((UI_LABEL + 5)) '')"
  while IFS= read -r line; do
    if [[ "$first" == 1 ]]; then
      printf '  %s %-*s %s\n' "$(ui_icon "$1")" "$UI_LABEL" "$2" "$line"
      first=0
    else
      printf '%s%s\n' "$pad" "$line"
    fi
  done <<<"$3"
}

# ui_wrap item... -> items joined by two spaces, wrapped to the terminal.
# An item "name<TAB>version" prints the version dimmed.
ui_wrap() {
  local cols width=0 item name ver len out=""
  cols="$(tput cols 2>/dev/null || echo 100)"
  [[ "$cols" -gt 100 ]] && cols=100
  cols=$((cols - UI_LABEL - 6))
  for item in "$@"; do
    name="${item%%$'\t'*}" ver=""
    [[ "$item" == *$'\t'* ]] && ver="${item#*$'\t'}"
    len=$((${#name} + (${#ver} ? ${#ver} + 1 : 0)))
    if [[ "$width" -gt 0 && $((width + 2 + len)) -gt "$cols" ]]; then
      out+=$'\n' width=0
    elif [[ "$width" -gt 0 ]]; then
      out+="  " width=$((width + 2))
    fi
    out+="$name${ver:+ $D$ver$N}" width=$((width + len))
  done
  printf '%s' "$out"
}

# Steps call this to leave a line for setup.sh's summary:
#   setup_note "what to do" ["command"]
setup_note() {
  [[ -n "${SETUP_NOTES:-}" && -n "${SETUP_STEP:-}" ]] || return 0
  printf '%s\t%s\n' "$1" "${2:-}" >>"$SETUP_NOTES/$SETUP_STEP"
}
