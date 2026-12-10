# ~/.config/zsh/font.zsh - quick font switcher for kitty (try fonts fast).
#
# Swaps the font lines in kitty/kitty.conf in place, remembers the choice and
# reloads every running kitty (SIGUSR1). Mirrors the `theme` switcher: resolves
# the Stow symlink so it edits the real repo file. All fonts below are Nerd
# Fonts (needed for the starship prompt glyphs).

typeset -gA FONT_FAMILIES=(
  # -- Monaspace cuts (font-monaspice-nerd-font) --
  neon      "MonaspiceNe Nerd Font Mono"
  argon     "MonaspiceAr Nerd Font Mono"
  xenon     "MonaspiceXe Nerd Font Mono"
  radon     "MonaspiceRn Nerd Font Mono"
  krypton   "MonaspiceKr Nerd Font Mono"
  # -- other crisp Nerd Fonts --
  jetbrains "JetBrainsMono Nerd Font Mono"
  maple     "Maple Mono NF"
  iosevka   "Iosevka Nerd Font Mono"
  geist     "GeistMono Nerd Font Mono"
  commit    "CommitMono Nerd Font Mono"
)
typeset -ga FONT_ORDER=(neon argon xenon radon krypton jetbrains maple iosevka geist commit)

_FONT_KCFG="$HOME/.config/kitty/kitty.conf"
_FONT_STATE="$HOME/.config/zsh/.active-font"

font() {
  local name=$1
  case $name in
    ''|list|-l|--list)
      local cur=neon; [[ -f $_FONT_STATE ]] && cur=$(<$_FONT_STATE)
      print -P "%B Font:%b %F{green}$cur%f  %F{8}(${FONT_FAMILIES[$cur]})%f"
      print -P "%BMonaspace%b  neon argon xenon radon krypton"
      print -P "%BOthers%b     jetbrains maple iosevka geist commit"
      print -P "%BUsage%b  font <name> | font next   (kitty reloads by itself)"
      return 0 ;;
    next)
      local cur=neon; [[ -f $_FONT_STATE ]] && cur=$(<$_FONT_STATE)
      local i=${FONT_ORDER[(Ie)$cur]}; (( i = i % ${#FONT_ORDER} + 1 ))
      name=${FONT_ORDER[i]} ;;
  esac

  local fam=${FONT_FAMILIES[$name]}
  [[ -n $fam ]] || { print -P "%F{red}font:%f '$name' - run %Bfont list%b"; return 1 }

  # Italic/bold faces: Monaspace uses its flourish cuts (Radon italic, Xenon
  # bold); every other font uses its own faces.
  local ital bold
  case $name in
    neon|argon|xenon|radon|krypton)
      ital="MonaspiceRn Nerd Font Mono"; bold="MonaspiceXe Nerd Font Mono" ;;
    *) ital=$fam; bold=$fam ;;
  esac

  # Resolve symlinks (${:A}) so we edit the real repo file, not the Stow symlink.
  # Family names only: kitty picks the faces (Maple's font_features lines stay).
  local kcfg=${_FONT_KCFG:A}
  [[ -f $kcfg ]] || { print -P "%F{red}font:%f $kcfg missing"; return 1 }
  sed -i '' \
    -e "s|^font_family .*|font_family      $fam|" \
    -e "s|^bold_font .*|bold_font        $bold|" \
    -e "s|^italic_font .*|italic_font      $ital|" \
    -e "s|^bold_italic_font .*|bold_italic_font $ital|" \
    "$kcfg"
  pkill -USR1 -x kitty 2>/dev/null
  print -r -- "$name" > "$_FONT_STATE"
  print -P "%F{green}+%f font -> %B$name%b  %F{8}($fam, kitty reloaded)%f"
}

# Tab-completion: friendly names + sub-commands.
_font() { compadd -- ${(k)FONT_FAMILIES} next list }
compdef _font font 2>/dev/null
