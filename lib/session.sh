#!/bin/sh
# PocketDev Session v0.5.8 — one tmux session for coding from your phone.
# Language follows ~/.config/pocketdev/language.
# Windows: agent (OpenCode) | editor | files | dev | git
# Editor/files follow ~/.config/pocketdev/choices (nvim/vim, ranger/yazi).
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
  tmux new-session -d -s "$SESSION" -n agent -c "$PROJECT_DIR"
  tmux new-window -t "$SESSION" -n editor -c "$PROJECT_DIR"
  tmux new-window -t "$SESSION" -n files -c "$PROJECT_DIR"
  tmux new-window -t "$SESSION" -n dev -c "$PROJECT_DIR"
  tmux new-window -t "$SESSION" -n git -c "$PROJECT_DIR"

  # Install choices (default: nvim + ranger).
  CHOICE_EDITOR="nvim"; CHOICE_FILES="ranger"
  if [ -r "$HOME/.config/pocketdev/choices" ]; then
    while IFS='=' read -r _k _v; do
      case "$_k" in
        editor) CHOICE_EDITOR="$_v" ;;
        files) CHOICE_FILES="$_v" ;;
      esac
    done < "$HOME/.config/pocketdev/choices"
  fi
  case "$CHOICE_FILES" in both) CHOICE_FILES="ranger" ;; esac

  if [ "$BARE" != "1" ]; then
    if command -v opencode >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:agent" "opencode" Enter
    elif command -v opencode1 >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:agent" "opencode1" Enter
    fi
    if command -v "$CHOICE_EDITOR" >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:editor" "$CHOICE_EDITOR ." Enter
    elif command -v nvim >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:editor" "nvim ." Enter
    elif command -v vim >/dev/null 2>&1; then
      tmux send-keys -t "$SESSION:editor" "vim ." Enter
    fi
    if [ "$CHOICE_FILES" != "none" ]; then
      if command -v "$CHOICE_FILES" >/dev/null 2>&1; then
        tmux send-keys -t "$SESSION:files" "$CHOICE_FILES" Enter
      elif command -v ranger >/dev/null 2>&1; then
        tmux send-keys -t "$SESSION:files" "ranger" Enter
      elif command -v yazi >/dev/null 2>&1; then
        tmux send-keys -t "$SESSION:files" "yazi" Enter
      fi
    fi
  fi

  tmux select-window -t "$SESSION:agent"
  echo "$(t "Created tmux session" "Sessão tmux criada") '$SESSION' (agent | editor | files | dev | git)"
  echo "$(t "Switch windows: Ctrl-a then 1-5, or tap the status bar." "Troque de janela: Ctrl-a depois 1-5, ou toque na barra inferior.")"
fi

if [ -t 1 ]; then
  tmux attach-session -t "$SESSION"
else
  echo "$(t "Session ready. Attach with" "Sessão pronta. Conecte com"): tmux attach -t $SESSION"
fi
