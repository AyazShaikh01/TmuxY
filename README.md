# TmuxY

**tmux made easy: colorful menus instead of commands you have to memorize.**

Press **Ctrl+Space**, pick a category, pick an action. That's it.

![TmuxY main menu](images/main-menu.png)

![TmuxY sessions menu](images/sessions-menu.png)

## Features

- Every action in a categorized menu.
- A clean, one-page cheat sheet.
- Vim-style copy mode, 100,000 lines of scrollback, system clipboard support.
- One-command workspaces for projects, SSH, monitoring and logs.
- Optional save/restore, FZF palette and CPU/RAM display.
- tmux's default key bindings are removed. The prefix is **Ctrl-a**, not Ctrl-b.

## Install

Requires **tmux 3.2 or newer** (3.4 for colored menus). Run these from the TmuxY folder:

```bash
# Back up any config you already have
[ -f ~/.tmux.conf ] && cp ~/.tmux.conf ~/.tmux.conf.backup

cp tmuxy.conf ~/.tmux.conf
mkdir -p ~/.local/bin
cp tmuxy.sh ~/.local/bin/tmuxy
chmod +x ~/.local/bin/tmuxy
```

Add the helper to your `PATH` (Zsh users: use `~/.zshrc`):

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Check it, then start tmux:

```bash
tmuxy doctor
tmux
```

Already running tmux? Restart it with `tmux kill-server` (this ends all sessions) for a clean start, or run `tmux source-file ~/.tmux.conf`.

## Keys

| Keys | Opens |
|---|---|
| **Ctrl+Space** | Main menu |
| **Ctrl-a** `s` | Sessions |
| **Ctrl-a** `w` | Windows |
| **Ctrl-a** `p` | Panes: split, focus, zoom, sync |
| **Ctrl-a** `a` | Arrange: resize, swap, layouts |
| **Ctrl-a** `y` | Copy and paste |
| **Ctrl-a** `t` | Tools: save, restore, log, reload |
| **Ctrl-a** `Space` | Quick actions |
| **Ctrl-a** `?` | Cheat sheet |
| **F12** | Pause TmuxY keys for a nested tmux |

In a menu, use the arrow keys and **Enter**, or press the letter shown. If your system grabs **Ctrl+Space**, use the **Ctrl-a** keys.

### Copy mode

| Key | Action |
|---|---|
| `h` `j` `k` `l` or arrows | Move |
| `Ctrl-u` / `Ctrl-d` | Half page up / down |
| `g` / `G` | Top / bottom |
| `/` / `?` | Search down / up |
| `n` / `N` | Next / previous match |
| `v` or `Space` | Start selection |
| `Ctrl-v` | Block selection |
| `y` or `Enter` | Copy and exit |
| `q` or `Escape` | Exit |

## Workspaces

```bash
tmuxy dev ~/src/api                   # editor, run and shell windows
tmuxy dev myapp ~/src/api             # same, custom session name
tmuxy ssh web1 web2 db1               # one SSH pane per host
tmuxy ssh-tmux web1 web2              # SSH into persistent remote tmux sessions
tmuxy monitor 'htop' 'docker stats'   # one pane per command
tmuxy logs app.log error.log          # follow log files
tmuxy broadcast on                    # type into all panes (inside tmux)
tmuxy help                            # everything else
```

`ssh-tmux` needs tmux on the remote hosts. Broadcast sends every keystroke to every pane, so turn it off when you are done.

## Optional plugins

TmuxY works without them and downloads nothing on its own.

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Start tmux and press **Ctrl-a** `I` (capital i). This adds save/restore, automatic saving every 15 minutes, the FZF palette (also needs `fzf`) and CPU/RAM in the status bar. Plugins may add a few shortcuts of their own.

Restoring brings back layouts and folders, not the state of running programs.

## Customize

Put your own settings in `~/.tmuxy.local.conf`. It is loaded automatically.

## Troubleshooting

| Problem | Fix |
|---|---|
| `tmuxy: command not found` | Check the `PATH` step, then open a new terminal. |
| Cheat sheet does not open | The helper must be at `~/.local/bin/tmuxy` and executable. |
| Colors look flat | Use a terminal with true color support. |
| Something else | Run `tmuxy doctor`. |

## Uninstall

```bash
rm ~/.local/bin/tmuxy ~/.tmux.conf
[ -f ~/.tmux.conf.backup ] && mv ~/.tmux.conf.backup ~/.tmux.conf
```
