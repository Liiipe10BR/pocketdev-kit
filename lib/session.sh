#!/bin/sh
# PocketDev Session v0.6.2 — one tmux session for coding from your phone.
# Language follows ~/.config/pocketdev/language.
# Windows follow the session preset in ~/.config/pocketdev/choices
# (session=full|lean|noai|code; no key = full, the classic five):
#   full  agent | editor | files | dev | git
#   lean  agent | editor | dev
#   noai  editor | files | dev | git
#   code  editor | dev
# Editor/files follow the same file (nvim/vim, ranger/yazi).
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
SESSION="${2:-pocketdev}"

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

if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "$(t "Reattaching to tmux session" "Reconectando na sessão tmux") '$SESSION'..."
else
  # Install choices (defaults: full session, nvim + ranger — the
  # classic five windows, so installs from before presets existed
  # keep exactly the session they had).
  CHOICE_EDITOR="nvim"; CHOICE_FILES="ranger"; CHOICE_SESSION="full"
  if [ -r "$HOME/.config/pocketdev/choices" ]; then
    while IFS='=' read -r _k _v; do
      case "$_k" in
        editor) CHOICE_EDITOR="$_v" ;;
        files) CHOICE_FILES="$_v" ;;
        session) CHOICE_SESSION="$_v" ;;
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

  _first=1; WINDOW_LABEL=""
  for _w in $WINDOWS; do
    if [ "$_first" = "1" ]; then
      tmux new-session -d -s "$SESSION" -n "$_w" -c "$PROJECT_DIR"
      FIRST_WINDOW="$_w"; _first=0
    else
      tmux new-window -t "$SESSION" -n "$_w" -c "$PROJECT_DIR"
    fi
    if [ -n "$WINDOW_LABEL" ]; then WINDOW_LABEL="$WINDOW_LABEL | $_w"
    else WINDOW_LABEL="$_w"; fi
  done

  if [ "$BARE" != "1" ]; then
    case " $WINDOWS " in *" agent "*) _has_agent=1 ;; *) _has_agent=0 ;; esac
    case " $WINDOWS " in *" files "*) _has_files=1 ;; *) _has_files=0 ;; esac
    if [ "$_has_agent" = "1" ] && command -v opencode >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:agent" "opencode" Enter
    elif [ "$_has_agent" = "1" ] && command -v opencode1 >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:agent" "opencode1" Enter
    fi
    if command -v "$CHOICE_EDITOR" >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:editor" "$CHOICE_EDITOR ." Enter
    elif command -v nvim >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:editor" "nvim ." Enter
    elif command -v vim >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:editor" "vim ." Enter
    fi
    if [ "$_has_files" = "1" ] && [ "$CHOICE_FILES" != "none" ]; then
      if command -v "$CHOICE_FILES" >/dev/null 2>&1; then
        tmux send-keys -t "$SESSION:files" "$CHOICE_FILES" Enter
      elif command -v ranger >/dev/null 2>&1; then
        tmux send-keys -t "$SESSION:files" "ranger" Enter
      elif command -v yazi >/dev/null 2>&1; then
        tmux send-keys -t "$SESSION:files" "yazi" Enter
      fi
    fi
  fi

  tmux select-window -t "$SESSION:$FIRST_WINDOW"
  _n=0; for _w in $WINDOWS; do _n=$((_n + 1)); done
  echo "$(t "Created tmux session" "Sessão tmux criada") '$SESSION' ($WINDOW_LABEL)"
  echo "$(t "Switch windows: Ctrl-a then 1-$_n, or tap the status bar." "Troque de janela: Ctrl-a depois 1-$_n, ou toque na barra inferior.")"
fi

if [ -t 1 ]; then
  tmux attach-session -t "$SESSION"
else
  echo "$(t "Session ready. Attach with" "Sessão pronta. Conecte com"): tmux attach -t $SESSION"
fi
