[← Documentation index](README.md)

# 13. kitty (the terminal)

kitty is the terminal: fast, scriptable, and it has its own **sessions**, so no
multiplexer sits between you and the shell. Config lives in
`~/.config/kitty/kitty.conf`; colours in the generated `theme.conf` (see
[Themes](08-themes.md)); fonts in the same file (see [Fonts](09-fonts.md)).
Reload the config with `Cmd+Shift+,` or `pkill -USR1 -x kitty` (every window).

Vocabulary: a kitty **window** is a pane inside a **tab**; a macOS window is an
**OS window**. A **session** is a text file that says which tabs, panes and
programs to open where.

## Mental model

```
project  ->  session file  ->  one macOS window  ->  tabs  ->  panes
```

One macOS window per project. `ks` turns a project directory into a session file
(`~/.local/share/kitty/sessions/<name>.kitty-session`, rendered from
`~/.config/kitty/session.template`) and jumps to it; kitty opens the window on
the first visit and focuses it on later ones. Add tabs and panes as you work,
then **save** the session so the layout comes back next time. On quit, restart or
logout kitty also snapshots every window (scrollback included) and restores it on
the next start (`restore_session_after_logout`).

## `ks` — the session command

| Command | Action |
|---------|--------|
| `ks` (or **Alt-s**) | fuzzy-pick a project: existing sessions (marked 󰆍) and zoxide dirs; jump to it, creating the session file on first use |
| `ks <name>` / `ks <dir>` | jump straight to that session / project (a zoxide query also works: `ks dotf`) |
| `ks save` | save the active session's windows back to its file |
| `ks ls` | list session files, newest first, the active one marked |
| `ks edit [name]` | open a session file in `$EDITOR` (default: the active one) |
| `ks rm <name>` | delete a session file |
| `ks last` | back to the previously active session |
| `ks close` | close every window of the active session |
| `ks help` | this table plus the keys |

Session names are the project directory's basename with `.`, `_`, `:` and spaces
turned into `-`. Outside kitty (Raycast, another terminal) `ks <project>` starts
kitty on the session instead.

## Keys

### Sessions: `Cmd+S`, then a key

| Key | Action |
|-----|--------|
| `Cmd+S` `s` | save the active session to its file |
| `Cmd+S` `S` | save as a **new** session file (asks for a name, opens it in the editor) |
| `Cmd+S` `/` | pick one of the sessions kitty knows |
| `Cmd+S` `p` | pick a session file from `~/.local/share/kitty/sessions` |
| `Cmd+S` `-` | back to the previous session |
| `Cmd+S` `x` | close every window of the active session |
| `Cmd+S` `e` | edit the active session file (overlay) |

`Cmd+Enter`, `Cmd+T` and `Cmd+N` open a pane, tab or macOS window **in the
active session** with the current directory, so a save picks them up. Windows
opened from the menu or the tab bar's `+` do not belong to a session.

### Panes (splits)

| Key | Action |
|-----|--------|
| `Cmd+D` / `Cmd+Shift+D` | split: new pane to the right / below |
| `Cmd+Enter` | new pane, kitty picks the side with more room |
| `Cmd+W` | close the pane (the last one closes the tab) |
| `Cmd+Alt+Arrows` | move focus between panes |
| `Ctrl+Shift+]` / `[` | next / previous pane |
| `Cmd+Shift+Z` | zoom the pane (stack layout), again to go back |
| `Ctrl+Shift+R` | resize mode: arrows or `hjkl`, `Esc` to leave |
| `Ctrl+Shift+F7` / `F8` | pick a pane by letter / swap panes |

### Tabs and windows

| Key | Action |
|-----|--------|
| `Cmd+T` | new tab (in the session) |
| `Cmd+Shift+W` | close the tab |
| `Cmd+1` … `Cmd+9` | go to tab N |
| `Ctrl+Tab` / `Ctrl+Shift+Tab`, `Cmd+Shift+]` / `[` | next / previous tab |
| `Cmd+Shift+I` | rename the tab |
| `Cmd+N` | new macOS window (in the session) |
| `Cmd+Shift+Enter` | fullscreen |

### Text, scrollback, pickers

| Key | Action |
|-----|--------|
| `Cmd+K` | clear screen and scrollback |
| `Cmd+Shift+H` | open the scrollback in the pager |
| `Cmd+Shift+G` | show the last command's output (shell integration) |
| `Cmd+Shift+E` | pick a URL from the screen and open it |
| `Cmd+Shift+P` `f` / `l` | pick a path / a line from the screen and paste it |
| `Cmd+Shift+U` | unicode / emoji input |
| `Cmd+Shift+,` | reload the config |

A desktop notification fires when a command that ran longer than ten seconds
finishes in a window that is not focused.

## Session files

```
# ~/.local/share/kitty/sessions/dotfiles.kitty-session (as `ks` creates it)
os_window_title dotfiles
cd /Users/you/dotfiles
enabled_layouts splits,stack
layout splits
launch --title dotfiles
focus
```

Edit by hand (`ks edit`) or let `Cmd+S s` rewrite it from the live layout. A
saved file lists every tab (`new_tab`), its layout state, and one `launch` per
pane with the program that was running (`--use-foreground-process`: an editor
comes back as the editor; a shell that was running `rm` would come back running
`rm`, so glance at what is open before saving). Full keyword reference:
<https://sw.kovidgoyal.net/kitty/sessions/>.

## Remote hosts: `kitten ssh`

`kitten ssh host` is a drop-in `ssh` that copies kitty's terminfo over, enables
shell integration on the remote, and reuses connections. On the work box keep
the existing remote tmux (`tmux new -A -s main`): the pane is just a viewer, a
network blip loses nothing. A saved session remembers the ssh command and the
remote directory. tmux copy reaches the Mac clipboard through OSC 52
(`set -g set-clipboard on` in the remote `~/.tmux.conf`).

## Scripting: `kitten @`

Remote control is on over a socket (`KITTY_LISTEN_ON` is set in every kitty
shell), so scripts can drive the terminal: `kitten @ ls` (JSON of every window),
`kitten @ launch --type=tab --cwd=current`, `kitten @ send-text --match
title:build 'make\n'`, `kitten @ action goto_session <file>` (any mappable
action). `ks` and `scratch -t` are built on this.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `ks` says "run it inside kitty" / `kitten @` cannot connect | the shell has no `KITTY_LISTEN_ON`: this kitty started before remote control was enabled, restart kitty |
| `Cmd+S s` does nothing | the window belongs to no session (opened from the menu or `+`); `Cmd+S S` saves a new file, or `ks <project>` and work there |
| Session file lost its tabs | `Cmd+S s` saves exactly what is open; re-open the tabs and save again, or `ks edit` |
| Windows did not come back after a restart | kitty restores only when the login keychain is unlocked; check `/usr/bin/log show --last 1d --predicate 'processImagePath contains "kitty" and messageType == error'` |
| Colours wrong in a new window | `theme <name>` again (rewrites `theme.conf`, reloads every kitty) |

---

Previous: [zellij (legacy)](12-zellij.md)
