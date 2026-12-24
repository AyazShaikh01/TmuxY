# TmuxY

**tmux made easy: colorful, categorized menus instead of commands you have to memorize.**

TmuxY is a tmux configuration plus a small shell helper called `tmuxy`. Press **Ctrl+Space**, pick a category, then pick an action with the arrow keys and **Enter**, or press the key shown beside it.

tmux's default key bindings are removed, so only the TmuxY keys are active (optional plugins may add a few). **The prefix is Ctrl-a. Ctrl-b does nothing.**

![TmuxY main menu](assets/main-menu.png)

![TmuxY sessions menu](assets/sessions-menu.png)

## Contents

- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [First five minutes](#first-five-minutes)
- [Quick reference](#quick-reference)
- [Menus](#menus)
- [Copy mode and clipboard](#copy-mode-and-clipboard)
- [Mouse](#mouse)
- [Status bar](#status-bar)
- [Shell helper](#shell-helper)
- [Nested tmux](#nested-tmux)
- [Optional plugins](#optional-plugins)
- [Customization](#customization)
- [Troubleshooting](#troubleshooting)
- [Updating](#updating)
- [Uninstall](#uninstall)

## Features

- Every menu reachable from **Ctrl+Space**, with shortcuts for each category.
- A grouped, readable cheat sheet.
- Vim-style copy mode with 100,000 lines of scrollback.
- System clipboard support, including OSC 52.
- One-command workspaces for projects, SSH, monitoring and logs.
- Confirmation before killing a session, window or pane.
- Optional save/restore, FZF palette and CPU/RAM display.
- Personal settings kept in a separate file.

## Requirements

| Requirement | Needed for |
|---|---|
| tmux 3.2 or newer | Everything. Colored menu styles need 3.4. |
| Bash | The `tmuxy` helper |
| `less` (recommended) | Scrolling the cheat sheet |
| True color terminal (recommended) | The color scheme |
| `git` (optional) | Branch name in the status bar, installing plugins |
| `ssh` (optional) | `tmuxy ssh` and `tmuxy ssh-tmux` |
| `pbcopy`, `wl-copy`, `xclip` or `xsel` (optional) | Direct system clipboard access |
| `fzf` (optional) | The FZF palette |

Check your tmux version with `tmux -V`. TmuxY has been tested on tmux 3.4.

Install the basics if you are missing them:

```bash
# Debian / Ubuntu
sudo apt update && sudo apt install tmux git less

# Fedora
sudo dnf install tmux git less

# Arch
sudo pacman -S tmux git less

# macOS (Homebrew)
brew install tmux git
```

## Installation

Download or clone this project, open a terminal, and `cd` into the folder that contains `tmuxy.conf` and `tmuxy.sh`.

### 1. Back up your existing config

```bash
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.backup
```

Run this once. Running it again after installing would overwrite your backup with the TmuxY config.

### 2. Install the config and the helper

```bash
cp tmuxy.conf ~/.tmux.conf
mkdir -p ~/.local/bin
cp tmuxy.sh ~/.local/bin/tmuxy
chmod +x ~/.local/bin/tmuxy
```

The config goes to `~/.tmux.conf` because that is where tmux looks. The helper is installed as `tmuxy`, without the `.sh`.

### 3. Add the helper to your PATH

For Bash:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

For Zsh:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

Run the `echo` line only once.

### 4. Check the installation

```bash
command -v tmuxy    # should end in /.local/bin/tmuxy
tmuxy doctor
```

`tmuxy doctor` shows your tmux version, whether the config is installed, which plugins are present and which clipboard tool was found. "Not installed (optional)" is fine.

### 5. Start tmux

```bash
tmux
```

If tmux is already running, reload the config:

```bash
tmux source-file ~/.tmux.conf
```

For a completely clean start, use `tmux kill-server`. **This ends every tmux session and the programs inside them**, so save your work first.

## First five minutes

A session holds windows (like tabs), and each window holds panes (split views).

1. Run `tmux`.
2. Press **Ctrl+Space**, then `p`, then `|` to split the screen left and right.
3. Click a pane to select it.
4. Press **Ctrl+Space**, then `w`, then `n` for a new window.
5. Press **Ctrl+Space**, then `s`, then `d` to detach. Your programs keep running.
6. Run `tmux attach` to come back.

Forgot something? Press **Ctrl-a**, then `?`.

"**Ctrl-a**, then `s`" means: hold Ctrl, press a, release both, then press s.

## Quick reference

| Keys | What it does |
|---|---|
| **Ctrl+Space** | Main menu |
| **Ctrl-a**, then `s` | Sessions menu |
| **Ctrl-a**, then `w` | Windows menu |
| **Ctrl-a**, then `p` | Panes menu |
| **Ctrl-a**, then `a` | Arrange menu |
| **Ctrl-a**, then `y` | Copy menu |
| **Ctrl-a**, then `t` | Tools menu |
| **Ctrl-a**, then `Space` | Quick actions |
| **Ctrl-a**, then `?` | Cheat sheet |
| **Ctrl-a**, then **Ctrl-a** | Send a real Ctrl-a to the program |
| **F12** | Pause or resume TmuxY keys (nested tmux) |

## Menus

The keys below work inside an open menu.

### Sessions (`Ctrl-a s`)

| Key | Action |
|---|---|
| `n` | New session with a name |
| `a` | New session, automatic name |
| `s` | Session tree |
| `(` / `)` | Previous / next session |
| `r` | Rename session |
| `g` | Group with another session (they share windows) |
| `d` | Detach, keeping everything running |
| `x` | Kill session (asks first) |

### Windows (`Ctrl-a w`)

| Key | Action |
|---|---|
| `n` | New window in the current folder |
| `w` | Window tree |
| `Left` / `Right` | Previous / next window |
| `Tab` | Last used window |
| `r` | Rename window |
| `<` / `>` | Move window left / right |
| `m` | Move window to another session |
| `l` | Link a window from another session |
| `u` | Unlink a linked window |
| `x` | Kill window (asks first) |

### Panes (`Ctrl-a p`)

| Key | Action |
|---|---|
| `\|` | Split left and right |
| `-` | Split top and bottom |
| `w` | New window with a three-pane layout |
| `h` `j` `k` `l` | Focus left, down, up, right |
| `z` | Zoom or unzoom the pane |
| `s` | Type into all panes at once, on or off |
| `R` | Restart the pane (asks first) |
| `x` | Kill pane (asks first) |

### Arrange (`Ctrl-a a`)

| Key | Action |
|---|---|
| `H` `J` `K` `L` | Resize left, down, up, right |
| `>` / `<` | Swap with next / previous pane |
| `r` | Rotate panes |
| `=` | Next preset layout |
| `t` | Tiled layout |
| `e` | Even out pane sizes |
| `b` | Break pane into its own window |
| `m` | Join pane to another window |

### Copy (`Ctrl-a y`)

| Key | Action |
|---|---|
| `c` | Enter copy / scroll mode |
| `/` | Search the terminal output |
| `p` | Paste the latest copy |
| `b` | Choose from earlier copies |
| `s` | Save the latest copy to a file |

### Tools (`Ctrl-a t`)

| Key | Action |
|---|---|
| `Ctrl-s` | Save workspace (needs plugins) |
| `Ctrl-r` | Restore workspace (needs plugins) |
| `f` | FZF palette (needs plugins and `fzf`) |
| `p` | Start or stop logging the pane |
| `?` | Cheat sheet |
| `r` | Reload the config |

Pane logs are saved as `~/tmuxy-<session>-<window>-<pane>.log`. They record everything printed in the pane, which may include sensitive output.

### Quick actions (`Ctrl-a Space`)

| Key | Action |
|---|---|
| `c` | New window |
| `\|` / `-` | Split left and right / top and bottom |
| `z` | Zoom or unzoom |
| `w` | Session and window tree |
| `v` | Copy / scroll mode |
| `p` | Paste |
| `d` | Detach |

## Copy mode and clipboard

Enter copy mode from the Copy menu, or scroll up with the mouse wheel.

| Key | Action |
|---|---|
| `h` `j` `k` `l` or arrows | Move |
| `w` `b` `e` | Move by word |
| `0` `^` `$` | Start of line, first character, end of line |
| `g` / `G` | Top / bottom of history |
| `Ctrl-u` / `Ctrl-d` | Half page up / down |
| `Ctrl-b` / `Ctrl-f` or PageUp / PageDown | Page up / down |
| `/` / `?` | Search down / up |
| `n` / `N` | Next / previous match |
| `v` or `Space` | Start selection |
| `Ctrl-v` | Block selection |
| `y` or `Enter` | Copy and exit |
| `q` or `Escape` | Exit |

To copy: enter copy mode, move to the start, press `v`, move to the end, press `y`. You can also drag with the mouse.

TmuxY uses `pbcopy`, `wl-copy` (Wayland), `xclip` or `xsel` (X11) when available. Without one, it relies on OSC 52, which your terminal must support. This is often the case over SSH.

## Mouse

| Action | Result |
|---|---|
| Click a pane or window name | Select it |
| Drag a pane border | Resize |
| Drag across text | Copy it |
| Wheel over a pane | Scroll |
| Wheel over the status bar | Switch windows |

Many terminals let you hold **Shift** while dragging to use their own text selection instead.

## Status bar

From left to right: **TmuxY** badge, session name, menu hint and window list. On the right: active states, Git branch, host name, date and time.

| Indicator | Meaning |
|---|---|
| `PREFIX` | Ctrl-a was pressed and tmux is waiting for the next key |
| `SYNC` | Your typing goes to every pane in this window |
| `ZOOM` | A pane is zoomed |
| `•` beside a window | New activity in that window |

CPU and RAM appear after installing the plugins.

## Shell helper

| Command | What it does |
|---|---|
| `tmuxy dev [directory]` | Project workspace named after the folder |
| `tmuxy dev <name> [directory]` | Project workspace with your own name |
| `tmuxy ssh host1 host2 ...` | One SSH pane per host |
| `tmuxy ssh-tmux host1 host2 ...` | SSH and open a persistent remote tmux session |
| `tmuxy monitor 'cmd1' 'cmd2' ...` | One pane per command |
| `tmuxy logs file1 file2 ...` | Follow log files |
| `tmuxy broadcast on\|off` | Type into all panes (inside tmux) |
| `tmuxy save` / `tmuxy restore` | Save or restore (inside tmux, needs plugins) |
| `tmuxy keys` | Print the cheat sheet |
| `tmuxy doctor` | Check the installation |
| `tmuxy help` | Show all commands |

### Project workspace

```bash
tmuxy dev ~/src/api
tmuxy dev myapp ~/src/api
```

This creates three windows: **editor** (opens `$EDITOR`, or `vi`), **run** (two panes) and **shell**. If a session with that name exists, TmuxY switches to it instead of creating another.

To choose your editor, add a line such as `export EDITOR=nvim` to your shell config.

### SSH

```bash
tmuxy ssh web1 web2 db1
tmuxy ssh-tmux ubuntu@10.0.0.12 ec2-user@10.0.0.20
```

Hosts can be names from `~/.ssh/config` or `user@address`. `ssh-tmux` creates or attaches to a session called `main` on each host, so your remote work survives a dropped connection. It needs tmux on the remote host.

### Monitoring and logs

```bash
tmuxy monitor 'htop' 'docker stats' 'kubectl get pods -w'
tmuxy logs /var/log/syslog /var/log/nginx/error.log
```

The tools you name must be installed, and some log files need extra permissions to read.

### Broadcast

```bash
tmuxy broadcast on
tmuxy broadcast off
```

Broadcast is off by default. While it is on, **every keystroke goes to every pane**, including `rm` commands and passwords. Watch for the `SYNC` indicator.

## Nested tmux

If you run tmux locally and then SSH into a machine that also runs tmux, your keys go to the outer one. Press **F12** to pause the outer TmuxY keys and control the inner tmux. Press **F12** again to return.

## Optional plugins

TmuxY works without plugins and downloads nothing on its own. To add save/restore, the FZF palette and CPU/RAM display, install the tmux plugin manager (TPM):

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source-file ~/.tmux.conf    # if tmux is already running
```

Start tmux, press **Ctrl-a**, then `I` (capital i), and wait for the installation to finish.

| Plugin | Adds |
|---|---|
| tmux-resurrect | Save and restore |
| tmux-continuum | Automatic save every 15 minutes, restore when tmux starts |
| tmux-cpu | CPU and RAM in the status bar |
| tmux-fzf | Searchable command palette (also needs `fzf`) |

| Keys | Action |
|---|---|
| **Ctrl-a** `I` | Install plugins |
| **Ctrl-a** `U` | Update plugins |
| **Ctrl-a** `Alt-u` | Remove plugins no longer listed |

Restoring brings back sessions, layouts, folders and pane text. It does **not** restore the state of running programs.

Saved pane text is stored on disk. If that is a concern, add `set -g @resurrect-capture-pane-contents 'off'` to your personal settings.

## Customization

Put your own settings in `~/.tmuxy.local.conf`. The main config loads it automatically, so your changes survive updates. Example:

```tmux
# Status bar at the top
set -g status-position top

# Longer scrollback
set -g history-limit 200000

# Split with Ctrl-a then |
bind '|' split-window -h -c '#{pane_current_path}'
```

Apply changes with **Ctrl-a**, `t`, `r`.

## Troubleshooting

### Installation

| Problem | Fix |
|---|---|
| `tmuxy: command not found` | Repeat the PATH step, open a new terminal, then run `command -v tmuxy`. |
| `Permission denied` | `chmod +x ~/.local/bin/tmuxy` |
| `No such file or directory` while copying | `cd` into the folder containing `tmuxy.conf` and `tmuxy.sh`. |
| The helper does not run | Run `~/.local/bin/tmuxy doctor` and read the error. |
| `doctor` says the config is not TmuxY | Repeat steps 1 and 2 of the installation. |

### Keys and menus

| Problem | Fix |
|---|---|
| Ctrl+Space does nothing | Your system may be using it for input switching. Disable that shortcut, or use the **Ctrl-a** keys. |
| Ctrl-b does nothing | This is intended. Use **Ctrl-a**. |
| Ctrl-a no longer goes to the start of the line | Press **Ctrl-a** twice. |
| A menu does not appear | Enlarge the terminal. Use at least 80 x 20. |
| No keys work | Press **F12**. TmuxY keys may be paused. |
| Cheat sheet does not open | The helper must be at `~/.local/bin/tmuxy` and be executable. |

### Display and clipboard

| Problem | Fix |
|---|---|
| Colors look flat or wrong | Use a true color terminal, then restart tmux. |
| Menus are not colored | Menu styles need tmux 3.4. Everything else still works. |
| Copy does not reach other apps | Run `tmuxy doctor`. Install a clipboard tool or enable OSC 52 in your terminal. |
| `missing or unsuitable terminal` over SSH | The remote machine lacks your terminal type. Try `TERM=xterm-256color ssh host`. |

### Config and plugins

| Problem | Fix |
|---|---|
| Changes do not apply | Reload with **Ctrl-a** `t` `r`, or restart tmux. |
| Old settings keep coming back | Check for a second config at `~/.config/tmux/tmux.conf`. tmux 3.2+ loads it too, so move it aside. |
| `sessions should be nested with care` | You are already inside tmux. Switch sessions from the Sessions menu. |
| Save or restore says plugins are needed | Follow [Optional plugins](#optional-plugins). |
| Plugins do not install | Check that `git` is installed and you have network access. |

## Updating

From the folder with the new files:

```bash
cp tmuxy.conf ~/.tmux.conf
cp tmuxy.sh ~/.local/bin/tmuxy
tmux source-file ~/.tmux.conf    # if tmux is running
```

`~/.tmuxy.local.conf` is not touched.

## Uninstall

```bash
rm ~/.local/bin/tmuxy ~/.tmux.conf
[ -f ~/.tmux.conf.backup ] && mv ~/.tmux.conf.backup ~/.tmux.conf
```

Restart tmux afterwards. Your personal settings (`~/.tmuxy.local.conf`) and plugins (`~/.tmux/plugins`) stay until you delete them.
