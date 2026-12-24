# TmuxY

**Categorized shortcuts, sensible menus, and tmux's default key bindings turned off.**

TmuxY is designed so you do not have to memorize tmux commands. Open the full categorized menu with **Ctrl+Space**, choose an action with the arrow keys and **Enter**, or press the key shown beside it.

This version removes tmux's built-in key bindings instead of making you work around them. **Ctrl-b is no longer a prefix, and the only prefix is Ctrl-a.**

## Highlights

- A full categorized action menu on **Ctrl+Space**.
- Optional category shortcuts for sessions, windows, panes, copy mode, and tools.
- No tmux default key bindings and no **Ctrl-b** prefix.
- Vim-style copy mode with 100,000 lines of scrollback.
- OSC 52 clipboard support and detection of common system clipboard tools.
- Shell helpers for development workspaces, SSH, monitoring, logs, and pane broadcasting.
- Optional persistence and integrations through TPM; nothing is downloaded automatically.
- Machine-specific settings kept separate in `~/.tmux.local.conf`.

## Quick reference
c

| Keys | What opens or happens |
|---|---|
| **Ctrl+Space** | Full categorized menu |
| **Ctrl-a**, then **s** | Sessions |
| **Ctrl-a**, then **w** | Windows |
| **Ctrl-a**, then **p** | Panes and layouts |
| **Ctrl-a**, then **y** | Copy, paste, and scrollback |
| **Ctrl-a**, then **t** | Tools and persistence |
| **Ctrl-a**, then **Space** | Quick actions |
| **Ctrl-a**, then **?** | Searchable list of custom bindings |
| **F12** | Switch keys between outer and nested tmux |

You can select menu entries with the arrow keys and **Enter**, or press the key displayed beside an action. Every action is also available through **Ctrl+Space**, so the prefix categories are optional shortcuts rather than additional commands to memorize.

> **Note:** If your terminal or desktop intercepts **Ctrl+Space**, use **Ctrl-a**, then **Space**, for quick actions, or **Ctrl-a** followed by **s**, **w**, **p**, **y**, or **t** for a category.

## Menus and categories

### Sessions — `Ctrl-a`, then `s`

- Create named or automatically named sessions.
- Switch through a session tree, or go to the previous or next session.
- Rename, group, detach, or kill a session.
- Detach without stopping the processes running inside the session.

### Windows — `Ctrl-a`, then `w`

- Create and switch windows.
- Rename windows and control automatic renaming.
- Reorder windows within a session.
- Move windows between sessions.
- Link or unlink windows across sessions.
- Close windows with confirmation.

### Panes and layouts — `Ctrl-a`, then `p`

- Split left/right or top/bottom.
- Focus panes with `h/j/k/l` or the next-pane action.
- Resize panes with the menu's `H/J/K/L` actions.
- Swap, rotate, zoom, and synchronize panes.
- Rotate through preset layouts, tiled layout, or an even layout.
- Break panes into windows or join panes to another window.
- Create a reusable three-pane workspace.
- Restart or kill a pane with confirmation.

### Copy, paste, and scrollback — `Ctrl-a`, then `y`

Enter copy mode from this menu or with the mouse wheel.

| Copy-mode key | Action |
|---|---|
| `h/j/k/l` or arrow keys | Move |
| `Ctrl-u` / `Ctrl-d` | Half-page up/down |
| `g` / `G` | Top/bottom of history |
| `/` / `?` | Search down/up |
| `n` / `N` | Repeat search forward/backward |
| `v` or `Space` | Start selection |
| `Ctrl-v` | Rectangle selection |
| `y` or `Enter` | Copy and leave copy mode |
| `q` or `Escape` | Leave without copying |

The configuration keeps **100,000 lines of scrollback**, enables **OSC 52 clipboard support**, and detects `pbcopy`, `wl-copy`, `xclip`, or `xsel`.

### Tools and persistence — `Ctrl-a`, then `t`

- Save and restore workspaces with tmux-resurrect.
- Open the optional FZF command palette.
- Toggle logging of the current pane to a file in your home directory.
- Search all custom shortcuts.
- Reload the configuration.
- Show the nested-tmux reminder for **F12**.

## Installation

Run these steps from the directory that contains `tmux.conf` and `tmux-easy.sh`.

### 1. Copy the configuration and helper

```bash
cp tmux.conf ~/.tmux.conf
mkdir -p ~/.local/bin
cp tmux-easy.sh ~/.local/bin/tmuxy
chmod +x ~/.local/bin/tmuxy
```

The installed command is **`tmuxy`**. You do not need to keep the `.sh` extension.

### 2. Add `~/.local/bin` to your PATH

For the current terminal, run:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

To make `tmuxy` available whenever you open a new Bash terminal, add that setting to `~/.bashrc` and reload the file:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
sudo ln -s "$HOME/.local/bin/tmuxy.sh" /usr/local/bin/tmuxy
source ~/.bashrc
```

Run the `echo` command once so that the same line is not added repeatedly. If you use Zsh, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc` instead, then run `source ~/.zshrc`.

Check that the shell can find the command:

```bash
command -v tmuxy
```

It should print a path ending in `/.local/bin/tmuxy`. If it prints nothing, the helper is not installed or `~/.local/bin` is not on your `PATH`.

### 3. Verify the `tmuxy` command

```bash
command -v tmuxy
tmuxy help
```

`command -v tmuxy` should print a path ending in `/.local/bin/tmuxy`. If `tmuxy help` prints the usage information, the command is working.

You can also run the built-in installation check:

```bash
tmuxy doctor
```

If `command -v tmuxy` prints nothing, you can still test the helper directly:

```bash
~/.local/bin/tmuxy doctor
~/.local/bin/tmuxy help
```

Start tmux to use the new configuration. To reload it in an already running tmux server:

```bash
tmux source-file ~/.tmux.conf
```

### Installation troubleshooting

| Problem | What to do |
|---|---|
| `tmuxy: command not found` | Run the `export PATH=...` command above, check `command -v tmuxy`, and restart the terminal after updating your shell file. |
| `Permission denied` | Run `chmod +x ~/.local/bin/tmuxy`. |
| `No such file or directory` while copying | Make sure you are in the directory containing `tmux-easy.sh`, then repeat the copy command. |
| The helper exists but does not run | Run `~/.local/bin/tmuxy doctor` directly and check the error. Use `ls -l ~/.local/bin/tmuxy` to confirm that it exists and is executable. |

## Development, SSH, and monitoring

The `tmuxy` shell helper builds workspaces without requiring additional tmux shortcuts.

### Project workspace

Create editor, run, and shell windows for a project:

```bash
tmuxy dev ~/src/api
tmuxy dev myapp ~/src/api
```

### SSH workspaces

Open one SSH pane per server:

```bash
tmuxy ssh web1 web2 db1
```

Create or attach to a persistent remote tmux session named `main`:

```bash
tmuxy ssh-tmux web1 web2 db1
```

`ssh-tmux` requires tmux on each remote host.

### Monitoring and logs

Monitor commands or logs in tiled panes:

```bash
tmuxy monitor 'htop' 'docker stats' 'kubectl get pods -w'
tmuxy logs /var/log/syslog /var/log/nginx/error.log
```

Monitoring and SSH panes keep their output visible after a command exits or disconnects.

### Broadcast input

Send the same keystrokes to every pane in the current window:

```bash
tmuxy broadcast on
tmuxy broadcast off
```

Broadcast is **off by default** because it sends every keystroke to every pane. Enable it only when all targeted panes should receive identical input.

## Optional persistence and integrations

The configuration works without plugins and downloads nothing automatically. To enable automatic save/restore, the FZF palette, and CPU/RAM display, install TPM:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Start tmux and press **Ctrl-a**, then **I** (capital i), to install the configured plugins.

| Action | Keys |
|---|---|
| Install plugins | **Ctrl-a**, then `I` |
| Update plugins | **Ctrl-a**, then `U` |
| Remove unused plugins | **Ctrl-a**, then `Alt-u` |
| Save workspace | **Ctrl-a**, then `t`, then `Ctrl-s` |
| Restore workspace | **Ctrl-a**, then `t`, then `Ctrl-r` |
| FZF palette | **Ctrl-a**, then `t`, then `f` |

With tmux-continuum enabled, workspaces are saved approximately every **15 minutes** and restored when a new tmux server starts.

A host reboot stops running processes. Restoration recreates saved layouts, directories, and configured programs; it does **not** restore arbitrary process state.

## Personal overrides

Put machine-specific settings in:

```text
~/.tmux.local.conf
```

The main configuration loads this file automatically before TPM, so personal changes remain separate when you upgrade the main configuration.

## Upgrading from the previous version

- The project is now called **TmuxY**, and the shell helper is installed as **`tmuxy`** instead of `tmux-easy`.
- The full menu now uses **Ctrl+Space**.
- tmux's built-in key bindings are removed, **Ctrl-b** is no longer a prefix, and **Ctrl-a** is the only prefix.
- Sessions, windows, panes, copy mode, and tools each have a categorized prefix menu.
- Workspace save/restore and the FZF palette are grouped under **Ctrl-a**, then **t**.
- Every action remains discoverable through the full menu or the searchable custom-binding list.