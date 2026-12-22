#!/bin/sh
# PocketDev Kit restore — put back configs saved by install.sh.
# Safe by default: without --yes it only prints the plan (dry-run),
# exactly like the installer. Before restoring, your current configs
# are saved to ~/.pocketdev-pre-restore-<timestamp> so a restore can
# itself be undone.
#
# Usage:
#   sh restore.sh                  # dry-run with the newest backup
#   sh restore.sh --yes            # restore the newest backup
#   sh restore.sh --list           # list available backups
#   sh restore.sh ~/.pocketdev-backup-20261221-193330 --yes
#                                  # restore a specific backup
#   sh restore.sh --prune          # show old backups beyond the newest 3
#   sh restore.sh --prune --yes    # delete them (keeps the newest 3)
#   sh restore.sh --prune=5 --yes  # keep the newest 5 instead

set -u
VERSION="0.3.2"
YES=0
LIST=0
PRUNE=0
KEEP=3
BACKUP_DIR=""

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --dry-run) YES=0 ;;
    --list) LIST=1 ;;
    --prune) PRUNE=1 ;;
    --prune=*) PRUNE=1; KEEP="${1#--prune=}" ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; echo "Try: sh restore.sh --help" >&2; exit 2 ;;
    *)
      if [ -n "$BACKUP_DIR" ]; then
        echo "Only one backup folder at a time." >&2; exit 2
      fi
      BACKUP_DIR="$1" ;;
  esac
  shift
done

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
  [ "$YES" != "1" ] && echo "Dry-run only. To delete: sh restore.sh --prune=$KEEP --yes"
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
  echo "Run: sh restore.sh --list" >&2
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

if [ "$YES" != "1" ]; then
  echo "Dry-run only. Nothing was restored or changed."
  echo "To restore: sh restore.sh \"$BACKUP_DIR\" --yes"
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
