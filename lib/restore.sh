#!/bin/sh
# PocketDev Kit restore — put back configs saved by install.sh.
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
VERSION="0.5.0"
YES=0
LIST=0
MENU=0
MENU_PICK=0
PRUNE=0
KEEP=3
BACKUP_DIR=""

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --dry-run) YES=0 ;;
    --list) LIST=1 ;;
    --menu) MENU=1 ;;
    --prune) PRUNE=1 ;;
    --prune=*) PRUNE=1; KEEP="${1#--prune=}" ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; echo "Try: sh lib/restore.sh --help" >&2; exit 2 ;;
    *)
      if [ -n "$BACKUP_DIR" ]; then
        echo "Only one backup folder at a time." >&2; exit 2
      fi
      BACKUP_DIR="$1" ;;
  esac
  shift
done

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
    echo "No PocketDev backup found in $HOME" >&2
    echo "Backups are created by install.sh as ~/.pocketdev-backup-<timestamp>" >&2
    exit 1
  fi
  echo "PocketDev restore v$VERSION — escolha um backup / choose a backup:"
  echo ""
  i=0
  printf '%s' "$BACKUPS" | while IFS= read -r d; do
    [ -n "$d" ] || continue
    i=$((i + 1))
    count=$(find "$d" -type f | wc -l | tr -d ' ')
    size=$(du -sh "$d" 2>/dev/null | cut -f1)
    echo "  $i) $(basename "$d")  ($count files, ${size:-?})"
  done
  echo ""
  echo "  p) Limpar backups antigos / prune old backups (keep newest 3)"
  echo "  q) Sair / quit"
  echo ""
  printf "Escolha / Choose [1] (Enter = mais novo/newest): "
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    ""|1) CHOICE=1 ;;
    q|Q) echo "Nada feito / nothing done."; exit 0 ;;
    p|P)
      PRUNE=1
      printf "Apagar os antigos mantendo os 3 mais novos? [s/N]: "
      read -r CONFIRM || CONFIRM=""
      case "$CONFIRM" in s|S|sim|SIM|y|Y|yes|YES) YES=1 ;; esac
      ;;
    *[!0-9]*)
      echo "Opção inválida / invalid option: $CHOICE" >&2; exit 2 ;;
  esac
  if [ "$PRUNE" != "1" ]; then
    BACKUP_DIR=$(printf '%s' "$BACKUPS" | sed -n "${CHOICE}p")
    if [ -z "$BACKUP_DIR" ] || [ ! -d "$BACKUP_DIR" ]; then
      echo "Opção inválida / invalid option: $CHOICE" >&2; exit 2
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
    echo "$d  ($count files, ${size:-?})"
  done
  [ "$found" = "0" ] && echo "No PocketDev backups found in $HOME"
  exit 0
fi

# --- prune mode -----------------------------------------------------------------
if [ "$PRUNE" = "1" ]; then
  case "$KEEP" in
    ''|*[!0-9]*) echo "--prune needs a number, e.g. --prune=3" >&2; exit 2 ;;
  esac
  total=0
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] && total=$((total + 1))
  done
  if [ "$total" -le "$KEEP" ]; then
    echo "$total backup(s) found, keeping the newest $KEEP: nothing to prune."
    exit 0
  fi
  remove=$((total - KEEP))
  echo "Found $total backups, keeping the newest $KEEP."
  i=0
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] || continue
    i=$((i + 1))
    [ "$i" -gt "$remove" ] && break
    if [ "$YES" = "1" ]; then
      rm -rf "$d" && echo "deleted: $d"
    else
      echo "would delete: $d"
    fi
  done
  [ "$YES" != "1" ] && echo "Dry-run only. To delete: sh lib/restore.sh --prune=$KEEP --yes"
  exit 0
fi

# --- pick the backup ----------------------------------------------------------
if [ -z "$BACKUP_DIR" ]; then
  # Timestamped names sort chronologically; the last one is the newest.
  for d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$d" ] && BACKUP_DIR="$d"
  done
  if [ -z "$BACKUP_DIR" ]; then
    echo "No PocketDev backup found in $HOME" >&2
    echo "Backups are created by install.sh as ~/.pocketdev-backup-<timestamp>" >&2
    exit 1
  fi
fi

if [ ! -d "$BACKUP_DIR" ]; then
  echo "Backup folder not found: $BACKUP_DIR" >&2
  echo "Run: sh lib/restore.sh --list" >&2
  exit 1
fi

# Map a path inside the backup back to where it belongs.
# install.sh stores HOME-relative paths as-is; the one config outside
# HOME (tmux.conf in $PREFIX/etc) is flattened with underscores.
dest_for() {
  rel="$1"
  case "$rel" in
    *_usr_etc_tmux.conf|usr_etc_tmux.conf)
      echo "${PREFIX:-$HOME/../usr}/etc/tmux.conf" ;;
    *)
      echo "$HOME/$rel" ;;
  esac
}

FILES=$(cd "$BACKUP_DIR" && find . -type f | sed 's|^\./||' | sort)
if [ -z "$FILES" ]; then
  echo "Backup is empty, nothing to restore: $BACKUP_DIR" >&2
  exit 1
fi

echo "PocketDev restore v$VERSION"
echo "Backup: $BACKUP_DIR"
echo ""
echo "Plan:"
printf '%s\n' "$FILES" | while IFS= read -r rel; do
  echo "  $rel  ->  $(dest_for "$rel")"
done
echo ""

if [ "$YES" != "1" ] && [ "$MENU_PICK" = "1" ]; then
  printf "Restaurar agora? / Restore now? [s/N]: "
  read -r CONFIRM || CONFIRM=""
  case "$CONFIRM" in s|S|sim|SIM|y|Y|yes|YES) YES=1 ;; esac
  echo ""
fi

if [ "$YES" != "1" ]; then
  echo "Dry-run only. Nothing was restored or changed."
  echo "To restore: sh lib/restore.sh \"$BACKUP_DIR\" --yes"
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
[ -d "$PRE_DIR" ] && echo "Current configs saved to: $PRE_DIR"

# --- restore --------------------------------------------------------------------
printf '%s\n' "$FILES" | while IFS= read -r rel; do
  dst=$(dest_for "$rel")
  mkdir -p "$(dirname "$dst")"
  cp "$BACKUP_DIR/$rel" "$dst"
  echo "restored: $dst"
done

# ranger preview script must stay executable
[ -e "$HOME/.config/ranger/scope.sh" ] && chmod +x "$HOME/.config/ranger/scope.sh"

echo ""
echo "Done. Open a new Termux session to pick up the restored configs."
echo "If termux.properties was restored, run: termux-reload-settings"
[ -d "$PRE_DIR" ] && echo "Changed your mind? Your pre-restore configs are in: $PRE_DIR"
