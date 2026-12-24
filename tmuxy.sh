#!/usr/bin/env bash
# tmux-easy — friendly workspaces for the accompanying tmux.conf.
set -euo pipefail

PROG=${0##*/}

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
  cat <<'EOF'
tmux-easy — friendly tmux workspaces

Inside tmux, press Ctrl+Space for the categorized visual menu. With the
Ctrl-a prefix, s/w/p/y/t open Sessions, Windows, Panes, Copy and Tools.
You do not need to memorize these commands; run `tmux-easy` to see them.

Workspaces:
  tmux-easy dev [name] [directory]   Editor + run + shell workspace
  tmux-easy dev [directory]          Name it after the directory
  tmux-easy ssh host1 host2 ...      One SSH pane per host
  tmux-easy ssh-tmux host1 host2 ... SSH and attach/create remote tmux "main"
  tmux-easy monitor 'cmd1' 'cmd2'    One tiled pane per command
  tmux-easy logs file1 file2 ...     Follow logs in tiled panes

Control:
  tmux-easy broadcast on|off         Type into every pane in this window
  tmux-easy save                     Save tmux workspace (needs TPM/resurrect)
  tmux-easy restore                  Restore tmux workspace
  tmux-easy keys                     Show all active custom tmux key bindings
  tmux-easy doctor                   Check tmux and optional integrations
  tmux-easy help                     Show this help

Examples:
  tmux-easy dev ~/src/api
  tmux-easy ssh web1 web2 db1
  tmux-easy ssh-tmux ubuntu@10.0.0.12 ec2-user@10.0.0.20
  tmux-easy monitor 'htop' 'docker stats' 'kubectl get pods -w'
  tmux-easy logs /var/log/syslog /var/log/nginx/error.log

Safety: broadcast is OFF by default. Turn it on only when every pane should
receive the same keystrokes. ssh-tmux requires tmux to be installed remotely.
EOF
}

cmd_dev() {
  need_tmux
  local name dir editor
  if (($# == 0)); then
    dir=$PWD
    name=${PWD##*/}
  elif (($# == 1)) && [[ -d $1 ]]; then
    dir=$(cd "$1" && pwd)
    name=${dir##*/}
  else
    name=${1:-${PWD##*/}}
    dir=${2:-$PWD}
  fi
  [[ -d $dir ]] || die "directory does not exist: $dir"
  dir=$(cd "$dir" && pwd)
  [[ -n $name ]] || name=root
  name=${name//[:.]/-}
  name=${name// /-}

  if tmux has-session -t "=$name" 2>/dev/null; then
    attach_session "$name"
    return
  fi

  editor=${EDITOR:-vi}
  tmux new-session -d -s "$name" -c "$dir" -n editor
  tmux send-keys -t "$name:editor" "$editor ." C-m

  tmux new-window -t "$name:" -n run -c "$dir"
  tmux split-window -t "$name:run" -v -p 35 -c "$dir"

  tmux new-window -t "$name:" -n shell -c "$dir"
  tmux select-window -t "$name:editor"
  attach_session "$name"
}

ssh_grid() {
  need_tmux
  local mode=$1
  shift
  (($#)) || die "usage: $PROG ssh host1 [host2 ...]"

  local name='' target host cmd
  if in_tmux; then
    tmux new-window -n ssh-grid
    target=$(tmux display-message -p '#{session_name}:#{window_index}')
  else
    name="ssh-$(date +%H%M%S)"
    tmux new-session -d -s "$name" -n ssh-grid
    target="$name:ssh-grid"
  fi

  tmux setw -t "$target" remain-on-exit on
  local first=1
  for host in "$@"; do
    if ((first)); then
      first=0
    else
      tmux split-window -t "$target"
      tmux select-layout -t "$target" tiled
    fi

    if [[ $mode == remote ]]; then
      printf -v cmd 'ssh -t -- %q %s' "$host" "'tmux new-session -A -s main'"
    else
      printf -v cmd 'ssh -- %q' "$host"
    fi
    tmux send-keys -t "$target" "$cmd" C-m
  done

  tmux select-layout -t "$target" tiled
  tmux setw -t "$target" synchronize-panes off
  if ! in_tmux; then tmux attach-session -t "$name"; fi
}

cmd_monitor() {
  need_tmux
  (($#)) || die "usage: $PROG monitor 'command 1' ['command 2' ...]"
  local name='' target cmd
  if in_tmux; then
    tmux new-window -n monitor
    target=$(tmux display-message -p '#{session_name}:#{window_index}')
  else
    name="monitor-$(date +%H%M%S)"
    tmux new-session -d -s "$name" -n monitor
    target="$name:monitor"
  fi

  tmux setw -t "$target" remain-on-exit on
  local first=1
  for cmd in "$@"; do
    if ((first)); then
      first=0
    else
      tmux split-window -t "$target"
      tmux select-layout -t "$target" tiled
    fi
    tmux send-keys -t "$target" "$cmd" C-m
  done

  tmux select-layout -t "$target" tiled
  if ! in_tmux; then tmux attach-session -t "$name"; fi
}

cmd_logs() {
  (($#)) || die "usage: $PROG logs file1 [file2 ...]"
  local file cmd
  local cmds=()
  for file in "$@"; do
    # %q keeps paths containing spaces or shell characters safe.
    printf -v cmd 'tail -F -- %q' "$file"
    cmds+=("$cmd")
  done
  cmd_monitor "${cmds[@]}"
}

cmd_broadcast() {
  need_tmux
  in_tmux || die 'broadcast must be run inside tmux'
  case ${1:-} in
    on|off)
      tmux setw synchronize-panes "$1"
      tmux display-message "Pane broadcast $1"
      ;;
    *)
      die "usage: $PROG broadcast on|off"
      ;;
  esac
}

cmd_save() {
  need_tmux
  local script="$HOME/.tmux/plugins/tmux-resurrect/scripts/save.sh"
  [[ -f $script ]] || die 'save needs TPM + tmux-resurrect; see the tmux.conf header'
  bash "$script"
}

cmd_restore() {
  need_tmux
  local script="$HOME/.tmux/plugins/tmux-resurrect/scripts/restore.sh"
  [[ -f $script ]] || die 'restore needs TPM + tmux-resurrect; see the tmux.conf header'
  bash "$script"
}

cmd_doctor() {
  printf 'tmux:           '
  if have tmux; then tmux -V; else echo 'NOT FOUND'; fi
  printf 'tmux.conf:      '
  if [[ -f $HOME/.tmux.conf ]]; then echo "$HOME/.tmux.conf"; else echo 'not installed'; fi
  printf 'TPM:            '
  if [[ -f $HOME/.tmux/plugins/tpm/tpm ]]; then echo 'installed'; else echo 'not installed (optional)'; fi
  printf 'tmux-resurrect: '
  if [[ -f $HOME/.tmux/plugins/tmux-resurrect/scripts/save.sh ]]; then echo 'installed'; else echo 'not installed (optional)'; fi
  printf 'tmux-fzf:       '
  if [[ -f $HOME/.tmux/plugins/tmux-fzf/main.sh ]]; then echo 'installed'; else echo 'not installed (optional)'; fi
  printf 'fzf:            '
  if have fzf; then command -v fzf; else echo 'not installed (needed by tmux-fzf)'; fi
  printf 'clipboard:      '
  local found=''
  local tool
  for tool in pbcopy wl-copy xclip xsel; do
    if have "$tool"; then found="$found $tool"; fi
  done
  if [[ -n $found ]]; then echo "${found# }"; else echo 'no native tool; OSC 52 may still work'; fi
  printf 'helper:         %s\n' "$0"
}

command=${1:-help}
case $command in
  dev) shift; cmd_dev "$@" ;;
  ssh) shift; ssh_grid plain "$@" ;;
  ssh-tmux) shift; ssh_grid remote "$@" ;;
  monitor) shift; cmd_monitor "$@" ;;
  logs) shift; cmd_logs "$@" ;;
  broadcast) shift; cmd_broadcast "$@" ;;
  save) cmd_save ;;
  restore) cmd_restore ;;
  keys) need_tmux; tmux list-keys ;;
  doctor) cmd_doctor ;;
  help|-h|--help) usage ;;
  *) die "unknown command: $command (run '$PROG help')" ;;
esac