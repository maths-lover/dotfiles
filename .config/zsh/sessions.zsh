# ~/.config/zsh/sessions.zsh - `ks`: kitty sessions, one macOS window per project.
#
# A kitty session is a text file (~/.local/share/kitty/sessions/<name>.kitty-session)
# that says which tabs, panes and programs to open where. `ks` turns a project
# directory into such a file (from ~/.config/kitty/session.template) and jumps
# to it; kitty creates the window on first use and focuses it afterwards.
# Saving the session back (after adding tabs/panes) is Cmd+S s in kitty or
# `ks save`. Keys live in kitty.conf (Cmd+S chords); docs: zsh/docs/13-kitty.md.
#
#   ks                 pick a project (zoxide dirs + existing sessions) and jump to it
#   ks <name|dir>      jump to that session / project directly
#   ks save            save the active session's windows back to its file
#   ks ls              list session files (the active one marked)
#   ks edit [name]     open a session file in $EDITOR (default: the active one)
#   ks rm <name>       delete a session file
#   ks last            back to the previously active session
#   ks close           close every window of the active session
#   ks help            this list + the kitty keys
# Alt-s in the shell runs `ks`.

: ${KS_DIR:="$HOME/.local/share/kitty/sessions"}
_KS_TEMPLATE="$HOME/.config/kitty/session.template"

# Session name from a directory: basename, with . _ : and spaces as dashes.
_ks_name() { local n=${1:t}; print -r -- "${n//[._: ]/-}" }
_ks_file() { print -r -- "$KS_DIR/$1.kitty-session" }

# Inside a kitty window `kitten @` reaches this kitty through KITTY_LISTEN_ON.
_ks_in_kitty() { [[ -n ${KITTY_LISTEN_ON:-} ]] && command -v kitten >/dev/null }

# Render the template for a project directory into a new session file.
_ks_create() {   # <name> <dir>
  local name=$1 dir=$2 file; file=$(_ks_file "$name")
  [[ -f $_KS_TEMPLATE ]] || { print -u2 "ks: template missing: $_KS_TEMPLATE"; return 1 }
  mkdir -p "$KS_DIR"
  sed -e "s|\$NAME|$name|g" -e "s|\$DIR|$dir|g" "$_KS_TEMPLATE" > "$file"
  print -P "%F{green}+%f new session %B$name%b  %F{8}($file)%f"
}

# The session file kitty considers active for this window, if any.
_ks_active() {
  _ks_in_kitty || return 1
  kitten @ ls --match "id:${KITTY_WINDOW_ID:-0}" 2>/dev/null \
    | jq -r 'first(.[] | .tabs[] | .windows[] | .session_name // empty)' 2>/dev/null
}

# Switch to a session file: in kitty via goto_session, otherwise start kitty on it.
_ks_goto() {   # <file>
  local file=$1
  if _ks_in_kitty; then kitten @ action goto_session "$file"
  else open -na kitty --args --session "$file"; fi
}

# Pick a target with fzf: existing sessions first (marked), then zoxide dirs.
_ks_pick() {
  local sessions dirs pick
  sessions=$(print -rl -- "$KS_DIR"/*.kitty-session(N:t:r) | sed 's/^/󰆍 /')
  dirs=$(zoxide query -l 2>/dev/null)
  pick=$(print -rl -- ${(f)sessions} ${(f)dirs} | fzf --reverse --height=60% --border \
          --header='ks: jump to a project session (󰆍 = has a session file)' \
          --preview '[[ {} == 󰆍\ * ]] && cat "'"$KS_DIR"'/{2..}.kitty-session" || eza --tree --level=2 --icons --color=always {} 2>/dev/null') || return 1
  print -r -- "${pick#󰆍 }"
}

ks() {
  local cmd=$1 name dir file
  case $cmd in
    help|-h|--help)
      sed -n '/^#   ks /,/^# Alt-s/p' "${(%):-%x}" | sed 's/^# \{0,1\}//'
      print -- "\nkitty keys (Cmd+S, then):  s save   S save as new   / pick known   p pick file   - previous   x close   e edit"
      print -- "windows: Cmd+Enter pane, Cmd+T tab, Cmd+N macOS window - all join the active session"
      return ;;
    ls|list)
      local active; active=$(_ks_active)
      for file in "$KS_DIR"/*.kitty-session(Nom); do
        name=${file:t:r}
        if [[ $file == $active || $name == ${active:t:r} ]]; then print -P "%F{green}* $name%f  %F{8}$file%f"
        else print -P "  $name  %F{8}$file%f"; fi
      done
      return ;;
    save)
      _ks_in_kitty || { print -u2 "ks save: run it inside kitty"; return 1 }
      kitten @ action save_as_session --save-only --use-foreground-process --match=session:. . \
        && print -P "%F{green}+%f session saved" ;;
    edit)
      if [[ -n $2 ]]; then file=$(_ks_file "$2")
      else file=$(_ks_active); [[ -n $file ]] || file=$(_ks_pick) || return
           [[ $file == *.kitty-session ]] || file=$(_ks_file "$(_ks_name "$file")"); fi
      [[ -f $file ]] || { print -u2 "ks edit: no session file $file"; return 1 }
      ${EDITOR:-nvim} "$file" ;;
    rm|delete)
      [[ -n $2 ]] || { print -u2 "ks rm <name>"; return 1 }
      file=$(_ks_file "$2"); [[ -f $file ]] || { print -u2 "ks rm: no session $2"; return 1 }
      rm -i -- "$file" ;;
    last|prev|-)
      _ks_in_kitty || { print -u2 "ks last: run it inside kitty"; return 1 }
      kitten @ action goto_session -1 ;;
    close)
      _ks_in_kitty || { print -u2 "ks close: run it inside kitty"; return 1 }
      kitten @ action close_session . ;;
    *)
      # Resolve the target: an argument (session name or directory) or the picker.
      local target=$cmd
      [[ -n $target ]] || { target=$(_ks_pick) || return; }
      [[ -n $target ]] || return
      if [[ -f $(_ks_file "$target") ]]; then
        file=$(_ks_file "$target")
      elif [[ -d $target ]]; then
        dir=${target:A}; name=$(_ks_name "$dir"); file=$(_ks_file "$name")
        [[ -f $file ]] || _ks_create "$name" "$dir" || return
      elif dir=$(zoxide query "$target" 2>/dev/null) && [[ -d $dir ]]; then
        name=$(_ks_name "$dir"); file=$(_ks_file "$name")
        [[ -f $file ]] || _ks_create "$name" "$dir" || return
      else
        print -u2 "ks: '$target' is neither a session nor a directory"; return 1
      fi
      _ks_goto "$file" ;;
  esac
}

# Alt-s -> `ks` (typed and run, so the full-screen picker behaves normally).
_ks_widget() { BUFFER="ks"; zle accept-line }
zle -N _ks_widget
bindkey -M viins '^[s' _ks_widget

# Tab completion: sub-commands and existing session names.
_ks() {
  local -a names; names=("$KS_DIR"/*.kitty-session(N:t:r))
  compadd -- save ls edit rm last close help $names
}
compdef _ks ks 2>/dev/null
