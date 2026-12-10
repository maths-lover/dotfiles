[← Documentation index](README.md)

# 8. Themes

## How it works

Everything — Starship, fzf, bat, eza — is configured with **ANSI palette colors**,
so changing the terminal's 16-color palette re-themes the whole stack at once. The
`theme` command (in `theme.zsh`):

1. Recolors the **current** window instantly via **OSC escape sequences**.
2. Renders the theme as kitty colours into `~/.config/kitty/theme.conf`
   (included by `kitty.conf`, with the tab-bar colours and per-theme opacity)
   and reloads every running kitty with `SIGUSR1`, so **every window and new
   windows match**.
3. Records the current theme in `~/.config/zsh/.active-theme` (neovim and the
   desktop rice read it).

Theme definitions are the files in `~/.config/kitty/themes/` (one per scheme, a
simple `palette = N=#hex` format, see the README there). `theme import "<kitty
theme name>"` converts any of kitty's ~300 bundled themes (`kitten themes`) into
one, so the catalogue is as big as you want.

## Usage

```sh
theme               # list themes + show current
theme dracula       # switch (live, no reload needed)
theme gruvbox-light # a light scheme
theme dark          # default dark   (github-dark)
theme light         # default light  (github-light)
theme toggle        # flip dark ⇄ light
theme "Rose Pine"   # any file name in ~/.config/kitty/themes (quote spaces)
theme browse        # fzf over every theme file, Enter applies
theme import "Catppuccin-Mocha" mocha   # add one of kitty's themes (then alias it)
```

Tab-completion is available for the aliases and sub-commands.

**Reload:** nothing to do. `theme` rewrites `kitty/theme.conf` and signals every
running kitty, which re-reads its config.

## Bundled aliases

| Mode | Aliases |
|------|---------|
| 🌙 dark | `github-dark` `tokyonight` `dracula` `gruvbox` `cyberpunk` `homebrew` `matrix` |
| ☀️ light | `github-light` `gruvbox-light` `latte` `tokyonight-day` |

(`homebrew` and `matrix` are the bright-green hacker looks.)

## Changing defaults

`theme dark` / `theme light` / `theme toggle` use these — override in `local.zsh`:

```sh
export THEME_DEFAULT_DARK=dracula
export THEME_DEFAULT_LIGHT=latte
```

Add your own alias by editing `THEME_ALIASES` in `theme.zsh`.

## Notes

- Every kitty window reloads at once; the OSC recolour of the current window is
  just the instant part.
- zellij renders its own UI, so OSC sequences never reach it directly; instead its custom theme in `config.kdl` maps colors to ANSI palette indices 0-15, so zellij follows the host palette (and this switcher) automatically.
- starship can't follow light/dark with one fixed palette (light themes invert `bright-*` semantics), so it ships four palettes in `starship.toml`: generic `theme-dark`/`theme-light` (ANSI roles) plus `github-dark`/`github-light` (Primer hex tokens for panel/frame, accents stay on the theme's own slots). The `theme` command picks the right one on every switch; applies on the next prompt draw.

---

Next: [Fonts →](09-fonts.md)
