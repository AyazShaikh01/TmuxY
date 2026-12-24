#!/usr/bin/env bash
# TmuxY helper — ready-made workspaces for tmux.
set -euo pipefail

PROG=tmuxy

die() { printf '%s: %s\n' "$PROG" "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
need_tmux() { have tmux || die 'tmux is not installed or not on PATH'; }
in_tmux() { [[ -n ${TMUX:-} ]]; }

attach_session() {
  if in_tmux; then
    tmux switch-client -t "=$1"
  else
    tmux attach-session -t "=$1"
  fi
}

usage() {
  cat <<'HELP'
TmuxY — tmux made easy

Workspaces:
  tmuxy dev [directory]           Editor + run + shell windows
  tmuxy dev <name> [directory]    Same, with your own session name
  tmuxy ssh host1 host2 ...       One SSH pane per host
  tmuxy ssh-tmux host1 ...        SSH, then attach/create remote tmux "main"
  tmuxy monitor 'cmd1' 'cmd2'     One tiled pane per command
  tmuxy logs file1 file2 ...      Follow log files in tiled panes

Control:
  tmuxy broadcast on|off          Type into every pane in this window
  tmuxy save | restore            Needs TPM + tmux-resurrect
  tmuxy keys                      Cheat sheet
  tmuxy doctor                    Check the installation
  tmuxy help                      This help

Broadcast is OFF by default. Turn it on only when every pane should
receive the same keystrokes.
HELP
}

cheatsheet() {
  local P='' C='' L='' A='' V='' D='' B='' N=''
  if [[ -t 1 || ${1:-} == --pager ]] && [[ -z ${NO_COLOR:-} ]]; then
    P=$'\e[1;38;2;255;46;136m' C=$'\e[1;38;2;0;229;255m' L=$'\e[1;38;2;182;255;59m'
    A=$'\e[1;38;2;255;176;0m' V=$'\e[1;38;2;199;125;255m' D=$'\e[38;2;122;122;153m'
    B=$'\e[1m' N=$'\e[0m'
  fi
  head_() { printf '\n  %s%s%s\n' "$1" "$2" "$N"; }
  row() { printf '    %s%-18s%s %s\n' "$B" "$1" "$N" "$2"; }

  printf '\n  %sTmuxY cheat sheet%s   %sarrows scroll, q closes%s\n' "$P" "$N" "$D" "$N"
  head_ "$P" 'START HERE'
  row 'Ctrl+Space' 'Main menu'
  row 'Ctrl-a  Space' 'Quick actions'
  row 'Ctrl-a  ?' 'This cheat sheet'
  head_ "$C" 'MENUS'
  row 'Ctrl-a  s' 'Sessions'
  row 'Ctrl-a  w' 'Windows'
  row 'Ctrl-a  p' 'Panes'
  row 'Ctrl-a  a' 'Arrange: resize, swap, layouts'
  row 'Ctrl-a  y' 'Copy and paste'
  row 'Ctrl-a  t' 'Tools: save, restore, log, reload'
  head_ "$L" 'COPY MODE'
  row 'h j k l / arrows' 'Move'
  row 'w b e' 'Move by word'
  row 'g / G' 'Top / bottom'
  row 'Ctrl-u / Ctrl-d' 'Half page up / down'
  row '/ and ?' 'Search down / up'
  row 'n / N' 'Next / previous match'
  row 'v or Space' 'Start selection'
  row 'Ctrl-v' 'Block selection'
  row 'y or Enter' 'Copy and exit'
  row 'q or Escape' 'Exit'
  head_ "$A" 'MOUSE AND SPECIAL KEYS'
  row 'Click' 'Select pane or window'
  row 'Drag border' 'Resize pane'
  row 'Drag text' 'Copy'
  row 'Wheel' 'Scroll'
  row 'F12' 'Pause / resume keys (nested tmux)'
  row 'Ctrl-a  Ctrl-a' 'Send a real Ctrl-a'
  head_ "$V" 'SHELL'
  row 'tmuxy dev' 'Project workspace'
  row 'tmuxy ssh' 'One pane per host'
  row 'tmuxy monitor' 'One pane per command'
  row 'tmuxy logs' 'Follow log files'
  row 'tmuxy help' 'All commands'
  printf '\n'
}

cmd_keys() {
  if [[ ${1:-} == --pager ]] && have less; then
    cheatsheet --pager | less -R
  else
    cheatsheet "$@"
    if [[ ${1:-} == --pager ]]; then read -rsn1 -p 'Press any key to close'; fi
  fi
}

cmd_dev() {
  need_tmux
  local name='' dir=$PWD editor pane run
  if (($# > 2)); then
    die "usage: $PROG dev [name] [directory]"
  elif (($# == 2)); then
    name=$1 dir=$2
  elif (($# == 1)); then
    if [[ -d $1 ]]; then
      dir=$1
    else
      [[ $1 != */* ]] || die "directory does not exist: $1"
      name=$1
    fi
  fi
  [[ -d $dir ]] || die "directory does not exist: $dir"
  dir=$(cd "$dir" && pwd)
  [[ -n $name ]] || name=${dir##*/}
  name=${name:-root}
  name=${name//[:. ]/-}

  if tmux has-session -t "=$name" 2>/dev/null; then
    attach_session "$name"
    return
  fi

  editor=${EDITOR:-vi}
  pane=$(tmux new-session -d -x 200 -y 50 -P -F '#{pane_id}' -s "$name" -c "$dir" -n editor)
  tmux send-keys -t "$pane" -l "$editor ."
  tmux send-keys -t "$pane" Enter

  run=$(tmux new-window -d -P -F '#{pane_id}' -t "=$name:" -n run -c "$dir")
  tmux split-window -d -t "$run" -v -l 35% -c "$dir"
  tmux new-window -d -t "=$name:" -n shell -c "$dir"
  attach_session "$name"
}

# grid <window-name> <command>...  : one tiled pane per command
grid() {
  need_tmux
  local title=$1 pane first cmd session=''
  shift
  if in_tmux; then
    first=$(tmux new-window -P -F '#{pane_id}' -n "$title" -c "$PWD")
  else
    session="$title-$(date +%H%M%S)-$$"
    first=$(tmux new-session -d -x 200 -y 50 -P -F '#{pane_id}' -s "$session" -n "$title" -c "$PWD")
  fi

  pane=$first
  for cmd in "$@"; do
    if [[ -z $pane ]]; then
      pane=$(tmux split-window -P -F '#{pane_id}' -t "$first" -c "$PWD") ||
        die 'no room for more panes; use fewer items or a bigger terminal'
      tmux select-layout -t "$first" tiled >/dev/null
    fi
    tmux send-keys -t "$pane" -l "$cmd"
    tmux send-keys -t "$pane" Enter
    pane=''
  done

  tmux set-window-option -t "$first" synchronize-panes off
  if [[ -n $session ]]; then tmux attach-session -t "=$session"; fi
}

cmd_ssh() {
  local mode=$1 host cmd
  local cmds=()
  shift
  (($#)) || die "usage: $PROG ssh|ssh-tmux host1 [host2 ...]"
  for host in "$@"; do
    if [[ $mode == remote ]]; then
      printf -v cmd "ssh -t -- %q 'tmux new-session -A -s main'" "$host"
    else
      printf -v cmd 'ssh -- %q' "$host"
    fi
    cmds+=("$cmd")
  done
  grid ssh "${cmds[@]}"
}

cmd_monitor() {
  (($#)) || die "usage: $PROG monitor 'command 1' ['command 2' ...]"
  grid monitor "$@"
}

cmd_logs() {
  (($#)) || die "usage: $PROG logs file1 [file2 ...]"
  local file cmd
  local cmds=()
  for file in "$@"; do
    printf -v cmd 'tail -F -- %q' "$file"
    cmds+=("$cmd")
  done
  grid logs "${cmds[@]}"
}

cmd_broadcast() {
  need_tmux
  in_tmux || die 'broadcast must be run inside tmux'
  case ${1:-} in
    on | off)
      tmux set-window-option synchronize-panes "$1"
      tmux display-message "Pane broadcast $1"
      ;;
    *) die "usage: $PROG broadcast on|off" ;;
  esac
}

cmd_resurrect() {
  need_tmux
  in_tmux || die "$1 must be run inside tmux"
  local script="$HOME/.tmux/plugins/tmux-resurrect/scripts/$1.sh"
  [[ -f $script ]] || die "$1 needs TPM + tmux-resurrect (see README)"
  tmux run-shell "$(printf '%q' "$script")"
}

cmd_doctor() {
  check() {
    if [[ -f $2 ]]; then printf '%-16s %s\n' "$1" 'installed'
    else printf '%-16s %s\n' "$1" "${3:-not installed (optional)}"; fi
  }
  printf '%-16s ' 'tmux'
  if have tmux; then tmux -V; else echo 'NOT FOUND'; fi
  check 'config' "$HOME/.tmux.conf" 'not installed'
  if [[ -f $HOME/.tmux.conf ]] && ! grep -q '^# TmuxY' "$HOME/.tmux.conf"; then
    echo '                 warning: ~/.tmux.conf is not the TmuxY config'
  fi
  check 'TPM' "$HOME/.tmux/plugins/tpm/tpm"
  check 'tmux-resurrect' "$HOME/.tmux/plugins/tmux-resurrect/scripts/save.sh"
  check 'tmux-continuum' "$HOME/.tmux/plugins/tmux-continuum/continuum.tmux"
  check 'tmux-cpu' "$HOME/.tmux/plugins/tmux-cpu/cpu.tmux"
  check 'tmux-fzf' "$HOME/.tmux/plugins/tmux-fzf/main.sh"
  printf '%-16s ' 'fzf'
  if have fzf; then command -v fzf; else echo 'not installed (needed by tmux-fzf)'; fi
  local tool found=''
  for tool in pbcopy wl-copy xclip xsel; do
    if have "$tool"; then found+="$tool "; fi
  done
  printf '%-16s %s\n' 'clipboard' "${found:-no native tool; OSC 52 may still work}"
}

command=${1:-help}
if (($#)); then shift; fi
case $command in
  dev) cmd_dev "$@" ;;
  ssh) cmd_ssh plain "$@" ;;
  ssh-tmux) cmd_ssh remote "$@" ;;
  monitor) cmd_monitor "$@" ;;
  logs) cmd_logs "$@" ;;
  broadcast) cmd_broadcast "$@" ;;
  save | restore) cmd_resurrect "$command" ;;
  keys) cmd_keys "$@" ;;
  doctor) cmd_doctor ;;
  help | -h | --help) usage ;;
  *) die "unknown command: $command (run '$PROG help')" ;;
esac
