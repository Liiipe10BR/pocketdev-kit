#!/bin/sh
# PocketDev Session v0.6.5 — one tmux session for coding from your phone.
# Language follows ~/.config/pocketdev/language.
# Windows follow the session preset in ~/.config/pocketdev/choices
# (session=full|lean|noai|code; no key = full, the classic five):
#   full  agent | editor | files | dev | git
#   lean  agent | editor | dev
#   noai  editor | files | dev | git
#   code  editor | dev
# Editor/files follow the same file (nvim/vim, ranger/yazi).
# An optional extra window joins every preset when choices carry
# extra_window=<name> and extra_command=<command> (set from the
# menu's session submenu).
# One session per project: the home folder is "pocketdev", any
# other folder is "pocketdev-<folder>" (a second folder with the
# same name gets -2, -3, ...). The folder is recorded in the
# session's @pocketdev_dir option so the menu can list sessions.
# Changing the preset applies to the next new session; a running
# session is never rebuilt or killed.
# Usage:
#   pocketdev-session [project-dir] [session-name]
#   pocketdev-session --bare [project-dir]   # empty windows, start nothing
set -eu

# --- language / idioma ---------------------------------------------------------
# t "English text" "Texto em português" -> prints the chosen one.
# Detection: --lang > POCKETDEV_LANG > ~/.config/pocketdev/language
# (saved by the menu) > $LANG > English.
t() { if [ "$UI_LANG" = "pt-BR" ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
normalize_lang() {
  case "$1" in
    en|EN|en-*|EN-*|english|English) printf '%s\n' "en" ;;
    pt|PT|pt-*|PT-*|portugues|português|Português) printf '%s\n' "pt-BR" ;;
    *) return 1 ;;
  esac
}
UI_LANG=""
if [ -n "${POCKETDEV_LANG:-}" ]; then
  UI_LANG=$(normalize_lang "$POCKETDEV_LANG") || UI_LANG=""
fi
if [ -z "$UI_LANG" ] && [ -r "$HOME/.config/pocketdev/language" ]; then
  UI_LANG=$(normalize_lang "$(head -n 1 "$HOME/.config/pocketdev/language")") || UI_LANG=""
fi
if [ -z "$UI_LANG" ]; then
  case "${LANG:-}" in pt*|PT*) UI_LANG="pt-BR" ;; *) UI_LANG="en" ;; esac
fi

BARE=0
if [ "${1:-}" = "--bare" ]; then BARE=1; shift; fi
PROJECT_DIR="${1:-$HOME}"
SESSION="${2:-}"

if ! command -v tmux >/dev/null 2>&1; then
  echo "$(t "tmux not found. Install it with: pkg install tmux" "tmux não encontrado. Instale com: pkg install tmux")" >&2
  exit 1
fi
if [ ! -d "$PROJECT_DIR" ]; then
  echo "$(t "Project dir not found" "Pasta do projeto não encontrada"): $PROJECT_DIR" >&2
  exit 1
fi

if command -v termux-wake-lock >/dev/null 2>&1; then
  termux-wake-lock || true
fi

# Absolute project path, so the same folder always maps to the
# same session however it was typed (dev ., dev ~/proj, ...).
PROJECT_DIR=$(cd "$PROJECT_DIR" 2>/dev/null && pwd) || PROJECT_DIR="$HOME"

# Session name: explicit second argument wins; home is the
# classic "pocketdev"; other folders get their own session.
if [ -z "$SESSION" ]; then
  if [ "$PROJECT_DIR" = "$HOME" ]; then
    SESSION="pocketdev"
  else
    _base=$(basename "$PROJECT_DIR" | tr '[:upper:]' '[:lower:]' \
      | sed 's/[^a-z0-9_-]/-/g; s/--*/-/g; s/^-//; s/-$//')
    [ -n "$_base" ] || _base="project"
    SESSION="pocketdev-$_base"
    # Same folder name elsewhere: keep both, suffix the newcomer.
    _n=1
    while tmux has-session -t "=$SESSION" 2>/dev/null; do
      _dir=$(tmux show-options -t "=$SESSION" -v @pocketdev_dir 2>/dev/null) || _dir=""
      [ "$_dir" = "$PROJECT_DIR" ] && break
      [ -z "$_dir" ] && break
      _n=$((_n + 1)); SESSION="pocketdev-$_base-$_n"
      [ "$_n" -gt 9 ] && break
    done
  fi
fi

if tmux has-session -t "=$SESSION" 2>/dev/null; then
  tmux set-option -t "=$SESSION" @pocketdev_dir "$PROJECT_DIR" 2>/dev/null || true
  echo "$(t "Reattaching to tmux session" "Reconectando na sessão tmux") '$SESSION'..."
else
  # Install choices (defaults: full session, nvim + ranger — the
  # classic five windows, so installs from before presets existed
  # keep exactly the session they had).
  CHOICE_EDITOR="nvim"; CHOICE_FILES="ranger"; CHOICE_SESSION="full"
  EXTRA_WINDOW=""; EXTRA_COMMAND=""
  if [ -r "$HOME/.config/pocketdev/choices" ]; then
    while IFS='=' read -r _k _v; do
      case "$_k" in
        editor) CHOICE_EDITOR="$_v" ;;
        files) CHOICE_FILES="$_v" ;;
        session) CHOICE_SESSION="$_v" ;;
        extra_window) EXTRA_WINDOW="$_v" ;;
        extra_command) EXTRA_COMMAND="$_v" ;;
      esac
    done < "$HOME/.config/pocketdev/choices"
  fi
  case "$CHOICE_FILES" in both) CHOICE_FILES="ranger" ;; esac
  case "$CHOICE_SESSION" in
    lean) WINDOWS="agent editor dev" ;;
    noai) WINDOWS="editor files dev git" ;;
    code) WINDOWS="editor dev" ;;
    *) CHOICE_SESSION="full"; WINDOWS="agent editor files dev git" ;;
  esac
  # Extra window: sane name, not shadowing a preset window.
  case "$EXTRA_WINDOW" in
    ''|*[!a-z0-9_-]*) EXTRA_WINDOW="" ;;
    *) case " $WINDOWS " in
         *" $EXTRA_WINDOW "*) EXTRA_WINDOW="" ;;
         *) WINDOWS="$WINDOWS $EXTRA_WINDOW" ;;
       esac ;;
  esac

  _first=1; WINDOW_LABEL=""
  for _w in $WINDOWS; do
    if [ "$_first" = "1" ]; then
      tmux new-session -d -s "$SESSION" -n "$_w" -c "$PROJECT_DIR"
      FIRST_WINDOW="$_w"; _first=0
    else
      tmux new-window -t "=$SESSION" -n "$_w" -c "$PROJECT_DIR"
    fi
    if [ -n "$WINDOW_LABEL" ]; then WINDOW_LABEL="$WINDOW_LABEL | $_w"
    else WINDOW_LABEL="$_w"; fi
  done

  if [ "$BARE" != "1" ]; then
    case " $WINDOWS " in *" agent "*) _has_agent=1 ;; *) _has_agent=0 ;; esac
    case " $WINDOWS " in *" files "*) _has_files=1 ;; *) _has_files=0 ;; esac
    if [ "$_has_agent" = "1" ] && command -v opencode >/dev/null 2>&1; then
      tmux send-keys -t "=$SESSION:agent" "opencode" Enter
    elif [ "$_has_agent" = "1" ] && command -v opencode1 >/dev/null 2>&1; then
      tmux send-keys -t "=$SESSION:agent" "opencode1" Enter
    fi
    if command -v "$CHOICE_EDITOR" >/dev/null 2>&1; then
      tmux send-keys -t "=$SESSION:editor" "$CHOICE_EDITOR ." Enter
    elif command -v nvim >/dev/null 2>&1; then
      tmux send-keys -t "=$SESSION:editor" "nvim ." Enter
    elif command -v vim >/dev/null 2>&1; then
      tmux send-keys -t "=$SESSION:editor" "vim ." Enter
    fi
    if [ -n "$EXTRA_WINDOW" ] && [ -n "$EXTRA_COMMAND" ]; then
      tmux send-keys -t "=$SESSION:$EXTRA_WINDOW" "$EXTRA_COMMAND" Enter
    fi
    if [ "$_has_files" = "1" ] && [ "$CHOICE_FILES" != "none" ]; then
      if command -v "$CHOICE_FILES" >/dev/null 2>&1; then
        tmux send-keys -t "=$SESSION:files" "$CHOICE_FILES" Enter
      elif command -v ranger >/dev/null 2>&1; then
        tmux send-keys -t "=$SESSION:files" "ranger" Enter
      elif command -v yazi >/dev/null 2>&1; then
        tmux send-keys -t "=$SESSION:files" "yazi" Enter
      fi
    fi
  fi

  tmux set-option -t "=$SESSION" @pocketdev_dir "$PROJECT_DIR" 2>/dev/null || true
  tmux select-window -t "=$SESSION:$FIRST_WINDOW"
  _n=0; for _w in $WINDOWS; do _n=$((_n + 1)); done
  echo "$(t "Created tmux session" "Sessão tmux criada") '$SESSION' ($WINDOW_LABEL)"
  echo "$(t "Switch windows: Ctrl-a then 1-$_n, or tap the status bar." "Troque de janela: Ctrl-a depois 1-$_n, ou toque na barra inferior.")"
fi

if [ -t 1 ]; then
  tmux attach-session -t "=$SESSION"
else
  echo "$(t "Session ready. Attach with" "Sessão pronta. Conecte com"): tmux attach -t $SESSION"
fi
