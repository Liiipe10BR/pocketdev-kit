#!/bin/sh
# PocketDev Kit restore v0.5.8 — put back configs saved by install.sh.
# Language follows ~/.config/pocketdev/language (or --lang en|pt).
# Safe by default: without --yes it only prints the plan (dry-run),
# exactly like the installer. Before restoring, your current configs
# are saved to ~/.pocketdev-pre-restore-<timestamp> so a restore can
# itself be undone.
#
# Usage:
#   sh lib/restore.sh                  # interactive menu (terminal) / dry-run (script)
#   sh lib/restore.sh --menu           # force the interactive menu
#   sh lib/restore.sh --yes            # restore the newest backup
#   sh lib/restore.sh --list           # list available backups
#   sh lib/restore.sh ~/.pocketdev-backup-20261221-193330 --yes
#                                  # restore a specific backup
#   sh lib/restore.sh --prune          # show old backups beyond the newest 3
#   sh lib/restore.sh --prune --yes    # delete them (keeps the newest 3)
#   sh lib/restore.sh --prune=5 --yes  # keep the newest 5 instead

set -u
VERSION="0.5.8"
YES=0
LIST=0
MENU=0
MENU_PICK=0
PRUNE=0
KEEP=3
BACKUP_DIR=""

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
LANG_FLAG=""

# Colors only on a real terminal and without NO_COLOR (weak phones
# and log files say thanks). Same palette as the central menu.
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  C_CYAN=$(printf '\033[36m'); C_GREEN=$(printf '\033[32m')
  C_RED=$(printf '\033[31m');  C_YELLOW=$(printf '\033[33m')
  C_DIM=$(printf '\033[2m');   C_BOLD=$(printf '\033[1m')
  C_OFF=$(printf '\033[0m')
else
  C_CYAN=""; C_GREEN=""; C_RED=""; C_YELLOW=""; C_DIM=""; C_BOLD=""; C_OFF=""
fi
# opt NUMBER "text" -> a menu option with a green number, so the eye
# finds the choices first.
opt() { printf '  %s%s%s) %s\n' "$C_GREEN" "$1" "$C_OFF" "$2"; }
# hdr "text" -> a section title in cyan bold.
hdr() { printf '%s%s%s\n' "$C_CYAN$C_BOLD" "$1" "$C_OFF"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --dry-run) YES=0 ;;
    --list) LIST=1 ;;
    --menu) MENU=1 ;;
    --prune) PRUNE=1 ;;
    --prune=*) PRUNE=1; KEEP="${1#--prune=}" ;;
    --lang|--language) shift; LANG_FLAG="${1:-}" ;;
    --lang=*|--language=*) LANG_FLAG="${1#*=}" ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    -*) echo "$(t "Unknown option" "Opção desconhecida"): $1" >&2; echo "$(t "Try" "Tente"): sh lib/restore.sh --help" >&2; exit 2 ;;
    *)
      if [ -n "$BACKUP_DIR" ]; then
        echo "$(t "Only one backup folder at a time." "Só uma pasta de backup por vez.")" >&2; exit 2
      fi
      BACKUP_DIR="$1" ;;
  esac
  shift
done

if [ -n "$LANG_FLAG" ]; then
  UI_LANG=$(normalize_lang "$LANG_FLAG") || {
    echo "Unknown language / Idioma desconhecido: $LANG_FLAG (use en or pt)" >&2; exit 2; }
fi
export POCKETDEV_LANG="$UI_LANG"

# --- interactive menu -----------------------------------------------------------
# In a real terminal with no explicit backup/flags, show numbered backups
# (newest first) instead of making anyone remember folder names.
if [ "$LIST" != "1" ] && [ "$PRUNE" != "1" ] && [ -z "$BACKUP_DIR" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; }; then
  BACKUPS=""
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] && BACKUPS="$d
$BACKUPS"
  done
  if [ -z "$BACKUPS" ]; then
    echo "$(t "No PocketDev backup found in" "Nenhum backup do PocketDev em") $HOME" >&2
    echo "$(t "Backups are created by install.sh as" "Backups são criados pelo install.sh como") ~/.pocketdev-backup-<timestamp>" >&2
    exit 1
  fi
  hdr "PocketDev restore v$VERSION — $(t "choose a backup" "escolha um backup"):"
  echo ""
  i=0
  printf '%s' "$BACKUPS" | while IFS= read -r d; do
    [ -n "$d" ] || continue
    i=$((i + 1))
    count=$(find "$d" -type f | wc -l | tr -d ' ')
    size=$(du -sh "$d" 2>/dev/null | cut -f1)
    opt "$i" "$(basename "$d")  ($count $(t "files" "arquivos"), ${size:-?})"
  done
  echo ""
  opt p "$(t "Prune old backups (keep newest 3)" "Limpar backups antigos (manter os 3 mais novos)")"
  printf '  %sq%s) %s\n' "$C_DIM" "$C_OFF" "$(t "Quit" "Sair")"
  echo ""
  printf "%s%s [1]%s (Enter = %s): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF" "$(t "newest" "mais novo")"
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    ""|1) CHOICE=1 ;;
    q|Q) echo "$(t "Nothing done." "Nada feito.")"; exit 0 ;;
    p|P)
      PRUNE=1
      printf "%s " "$(t "Delete the old ones, keeping the newest 3? [y/N]:" "Apagar os antigos mantendo os 3 mais novos? [s/N]:")"
      read -r CONFIRM || CONFIRM=""
      case "$CONFIRM" in s|S|sim|SIM|y|Y|yes|YES) YES=1 ;; esac
      ;;
    *[!0-9]*)
      echo "$(t "Invalid option" "Opção inválida"): $CHOICE" >&2; exit 2 ;;
  esac
  if [ "$PRUNE" != "1" ]; then
    BACKUP_DIR=$(printf '%s' "$BACKUPS" | sed -n "${CHOICE}p")
    if [ -z "$BACKUP_DIR" ] || [ ! -d "$BACKUP_DIR" ]; then
      echo "$(t "Invalid option" "Opção inválida"): $CHOICE" >&2; exit 2
    fi
    MENU_PICK=1
  fi
  echo ""
fi

# --- list mode --------------------------------------------------------------
if [ "$LIST" = "1" ]; then
  found=0
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] || continue
    found=1
    count=$(find "$d" -type f | wc -l | tr -d ' ')
    size=$(du -sh "$d" 2>/dev/null | cut -f1)
    echo "$d  ($count $(t "files" "arquivos"), ${size:-?})"
  done
  [ "$found" = "0" ] && echo "$(t "No PocketDev backups found in" "Nenhum backup do PocketDev em") $HOME"
  exit 0
fi

# --- prune mode -----------------------------------------------------------------
if [ "$PRUNE" = "1" ]; then
  case "$KEEP" in
    ''|*[!0-9]*) echo "$(t "--prune needs a number, e.g." "--prune precisa de um número, ex.") --prune=3" >&2; exit 2 ;;
  esac
  total=0
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] && total=$((total + 1))
  done
  if [ "$total" -le "$KEEP" ]; then
    echo "$total $(t "backup(s) found, keeping the newest" "backup(s) encontrado(s), mantendo os mais novos") $KEEP: $(t "nothing to prune." "nada pra limpar.")"
    exit 0
  fi
  remove=$((total - KEEP))
  echo "$(t "Found" "Encontrados") $total backups, $(t "keeping the newest" "mantendo os mais novos") $KEEP."
  i=0
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] || continue
    i=$((i + 1))
    [ "$i" -gt "$remove" ] && break
    if [ "$YES" = "1" ]; then
      rm -rf "$d" && echo "$(t "deleted" "apagado"): $d"
    else
      echo "$(t "would delete" "apagaria"): $d"
    fi
  done
  [ "$YES" != "1" ] && echo "$(t "Dry-run only. To delete" "Dry-run: nada apagado. Pra apagar"): sh lib/restore.sh --prune=$KEEP --yes"
  exit 0
fi

# --- pick the backup ----------------------------------------------------------
if [ -z "$BACKUP_DIR" ]; then
  # Timestamped names sort chronologically; the last one is the newest.
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] && BACKUP_DIR="$d"
  done
  if [ -z "$BACKUP_DIR" ]; then
    echo "$(t "No PocketDev backup found in" "Nenhum backup do PocketDev em") $HOME" >&2
    echo "$(t "Backups are created by install.sh as" "Backups são criados pelo install.sh como") ~/.pocketdev-backup-<timestamp>" >&2
    exit 1
  fi
fi

if [ ! -d "$BACKUP_DIR" ]; then
  echo "$(t "Backup folder not found" "Pasta de backup não encontrada"): $BACKUP_DIR" >&2
  echo "$(t "Run" "Rode"): sh lib/restore.sh --list" >&2
  exit 1
fi

# Map a path inside the backup back to where it belongs.
# install.sh stores HOME-relative paths as-is; the configs outside
# HOME (tmux.conf and motd in $PREFIX/etc) are flattened with
# underscores.
dest_for() {
  rel="$1"
  case "$rel" in
    *_usr_etc_tmux.conf|usr_etc_tmux.conf)
      echo "${PREFIX:-$HOME/../usr}/etc/tmux.conf" ;;
    *_usr_etc_motd|usr_etc_motd)
      echo "${PREFIX:-$HOME/../usr}/etc/motd" ;;
    *)
      echo "$HOME/$rel" ;;
  esac
}

FILES=$(cd "$BACKUP_DIR" && find . -type f | sed 's|^\./||' | sort)
if [ -z "$FILES" ]; then
  echo "$(t "Backup is empty, nothing to restore" "Backup vazio, nada pra restaurar"): $BACKUP_DIR" >&2
  exit 1
fi

echo "PocketDev restore v$VERSION"
echo "Backup: $BACKUP_DIR"
echo ""
hdr "$(t "Plan:" "Plano:")"
printf '%s\n' "$FILES" | while IFS= read -r rel; do
  echo "  $rel  ->  $(dest_for "$rel")"
done
echo ""

if [ "$YES" != "1" ] && [ "$MENU_PICK" = "1" ]; then
  printf "%s " "$(t "Restore now? [y/N]:" "Restaurar agora? [s/N]:")"
  read -r CONFIRM || CONFIRM=""
  case "$CONFIRM" in s|S|sim|SIM|y|Y|yes|YES) YES=1 ;; esac
  echo ""
fi

if [ "$YES" != "1" ]; then
  echo "${C_YELLOW}$(t "Dry-run only. Nothing was restored or changed." "Dry-run: nada foi restaurado nem alterado.")${C_OFF}"
  echo "$(t "To restore" "Pra restaurar"): sh lib/restore.sh \"$BACKUP_DIR\" --yes"
  exit 0
fi

# --- save current configs first, so the restore is undoable -------------------
STAMP=$(date +%Y%m%d-%H%M%S)
PRE_DIR="$HOME/.pocketdev-pre-restore-$STAMP"
printf '%s\n' "$FILES" | while IFS= read -r rel; do
  dst=$(dest_for "$rel")
  if [ -e "$dst" ]; then
    mkdir -p "$PRE_DIR/$(dirname "$rel")"
    cp "$dst" "$PRE_DIR/$rel"
  fi
done
[ -d "$PRE_DIR" ] && echo "$(t "Current configs saved to" "Configs atuais salvas em"): $PRE_DIR"

# --- restore --------------------------------------------------------------------
printf '%s\n' "$FILES" | while IFS= read -r rel; do
  dst=$(dest_for "$rel")
  mkdir -p "$(dirname "$dst")"
  cp "$BACKUP_DIR/$rel" "$dst"
  echo "$(t "restored" "restaurado"): $dst"
done

# ranger preview script must stay executable
[ -e "$HOME/.config/ranger/scope.sh" ] && chmod +x "$HOME/.config/ranger/scope.sh"

echo ""
echo "$(t "Done. Open a new Termux session to pick up the restored configs." "Pronto. Abra uma sessão nova do Termux pra usar as configs restauradas.")"
echo "$(t "If termux.properties was restored, run: termux-reload-settings" "Se o termux.properties foi restaurado, rode: termux-reload-settings")"
[ -d "$PRE_DIR" ] && echo "$(t "Changed your mind? Your pre-restore configs are in" "Mudou de ideia? Suas configs de antes do restore estão em"): $PRE_DIR"
