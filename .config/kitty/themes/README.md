# Theme files

One file per colour scheme, in the simple `key = value` format the whole setup
parses (`theme.zsh` recolours the live terminal from it with OSC sequences and
renders `../theme.conf` for kitty; the desktop rice builds its palette from it;
neovim picks a matching colorscheme from the name):

```
palette = 0=#15161e        # the 16 ANSI colours, 0-15
background = #1a1b26
foreground = #c0caf5
cursor-color = #c0caf5
cursor-text = #1a1b26
selection-background = #283457
selection-foreground = #c0caf5
```

The files were copied from the themes Ghostty bundles (generated from
[iTerm2-Color-Schemes](https://github.com/mbadolato/iTerm2-Color-Schemes), MIT
licence); `Green Terminal` is this repo's own. Add more with
`theme import "<kitty theme name>" [alias]`, which converts one of kitty's 300+
bundled themes (`kitten themes`) into this format, or drop a file in here by hand.
