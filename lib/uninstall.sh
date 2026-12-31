#!/bin/sh
# PocketDev Kit uninstaller v0.6.4 — remove the kit without deleting
# what is yours. Safe by default: without --yes it only shows the
# plan (dry-run). Language follows ~/.config/pocketdev/language
# (or --lang en|pt).
#
# Usage:
#   sh lib/uninstall.sh                    # plano (dry-run)
#   sh lib/uninstall.sh --yes              # remove configs do kit + scripts
#   sh lib/uninstall.sh --yes --restore    # + restaura o backup mais novo
#   sh lib/uninstall.sh --yes --packages   # + desinstala os pacotes do kit
#   sh lib/uninstall.sh --yes --restore --packages
#   sh lib/uninstall.sh --menu             # menu interativo
#   pocketdev uninstall                # pelo menu central
#
# Regras de segurança:
# - Config modificada por você NÃO é apagada (só some se for idêntica
#   à do kit, ou se você pedir --restore).
# - Pacotes só saem com --packages E só os que o kit instalou
#   (manifesto ~/.config/pocketdev/installed-packages). Pacote que
#   você já tinha nunca é removido. Sem manifesto, nada sai.
# - Backups ~/.pocketdev-backup-* nunca são apagados aqui.

set -u
VERSION="0.6.4"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
KIT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)  # este script mora em lib/
YES=0
RESTORE=0
PACKAGES=0
MENU=0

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
    --restore) RESTORE=1 ;;
    --packages) PACKAGES=1 ;;
    --menu) MENU=1 ;;
    --lang|--language) shift; LANG_FLAG="${1:-}" ;;
    --lang=*|--language=*) LANG_FLAG="${1#*=}" ;;
    -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
    *) echo "$(t "Unknown option" "Opção desconhecida"): $1" >&2; exit 2 ;;
  esac
  shift
done

if [ -n "$LANG_FLAG" ]; then
  UI_LANG=$(normalize_lang "$LANG_FLAG") || {
    echo "Unknown language / Idioma desconhecido: $LANG_FLAG (use en or pt)" >&2; exit 2; }
fi
export POCKETDEV_LANG="$UI_LANG"

# Interactive menu: without --yes in a terminal, asks the removal level.
if [ "$YES" != "1" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; }; then
  hdr "PocketDev Kit uninstaller v$VERSION — $(t "what do you want to remove?" "o que você quer remover?")"
  echo ""
  opt 1 "$(t "Kit only            — kit configs + scripts (packages stay)" "Só o kit          — configs do kit + scripts (pacotes ficam)")"
  opt 2 "$(t "Kit + restore       — your configs come back from the newest backup" "Kit + restaurar   — volta suas configs do backup mais novo")"
  opt 3 "$(t "Kit + packages      — removes only the packages the kit installed" "Kit + pacotes     — remove só os pacotes que o kit instalou")"
  printf '  %s4%s) %s%s%s\n' "$C_RED" "$C_OFF" "$C_RED" "$(t "Everything          — restore backup + remove packages" "Tudo              — restaurar backup + remover pacotes")" "$C_OFF"
  printf '  %sq%s) %s\n' "$C_DIM" "$C_OFF" "$(t "Cancel" "Cancelar")"
  echo ""
  printf "%s%s [1/2/3/4/q]%s (Enter = 1): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF"
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    1|"") ;;
    2) RESTORE=1 ;;
    3) PACKAGES=1 ;;
    4) RESTORE=1; PACKAGES=1 ;;
    q|Q) echo "$(t "Cancelled. Nothing was removed." "Cancelado. Nada foi removido.")"; exit 0 ;;
    *) echo "$(t "Invalid option" "Opção inválida"): $CHOICE" >&2; exit 2 ;;
  esac
  printf "%s " "$(t "Confirm the removal? [y/N]:" "Confirmar a remoção? [s/N]:")"
  read -r CONFIRM || CONFIRM=""
  case "$CONFIRM" in
    s|S|sim|SIM|y|Y|yes|YES) YES=1 ;;
    *) echo "$(t "Cancelled. Nothing was removed." "Cancelado. Nada foi removido.")"; exit 0 ;;
  esac
  echo ""
fi

TMUX_DST="${PREFIX:-$HOME/../usr}/etc/tmux.conf"
MOTD_DST="${PREFIX:-$HOME/../usr}/etc/motd"
# Pairs: kit config -> installed destination
CONFIG_PAIRS="
configs/fish/config.fish|$HOME/.config/fish/config.fish
configs/fish/conf.d/dev.fish|$HOME/.config/fish/conf.d/dev.fish
configs/zsh/zshrc|$HOME/.zshrc
configs/vim/vimrc|$HOME/.vimrc
configs/tmux/tmux.conf|$TMUX_DST
configs/nvim/init.lua|$HOME/.config/nvim/init.lua
configs/nvim/lua/config/lazy.lua|$HOME/.config/nvim/lua/config/lazy.lua
configs/nvim/lua/plugins/init.lua|$HOME/.config/nvim/lua/plugins/init.lua
configs/nvim/lua/plugins/termux.lua|$HOME/.config/nvim/lua/plugins/termux.lua
configs/nvim/lua/plugins/ui.lua|$HOME/.config/nvim/lua/plugins/ui.lua
configs/ranger/rc.conf|$HOME/.config/ranger/rc.conf
configs/ranger/rifle.conf|$HOME/.config/ranger/rifle.conf
configs/ranger/scope.sh|$HOME/.config/ranger/scope.sh
configs/yazi/yazi.toml|$HOME/.config/yazi/yazi.toml
configs/yazi/keymap.toml|$HOME/.config/yazi/keymap.toml
configs/fastfetch/config.jsonc|$HOME/.config/fastfetch/config.jsonc
configs/htop/htoprc|$HOME/.config/htop/htoprc
configs/termux/termux.properties|$HOME/.termux/termux.properties
configs/termux/motd|$MOTD_DST
configs/npmrc|$HOME/.npmrc
configs/opencode/cli.json|$HOME/.config/opencode/cli.json
configs/gitea/app.ini.template|$HOME/.config/gitea/app.ini.template
"
GENERATED="
$HOME/.config/fish/conf.d/pocketdev-services.fish
$HOME/.config/pocketdev/services.zsh
$HOME/.config/pocketdev/choices
$HOME/bin/pocketdev
$HOME/bin/pocketdev-doctor
$HOME/bin/pocketdev-session
$HOME/bin/pocketdev-restore
$HOME/bin/pocketdev-uninstall
$HOME/.config/pocketdev/profile
$HOME/.config/pocketdev/kit-dir
$HOME/.config/pocketdev/language
$HOME/.config/pocketdev/update-check
$HOME/.config/pocketdev/installed-packages
$HOME/.cache/pocketdev-greeting
"
MANIFEST="$HOME/.config/pocketdev/installed-packages"
KIT_PKGS=""
[ -f "$MANIFEST" ] && KIT_PKGS=$(tr "\n" " " < "$MANIFEST")

# Newest backup (for --restore)
NEWEST_BACKUP=""
for d in "$HOME"/.pocketdev-backup-*; do
  [ -d "$d" ] && NEWEST_BACKUP="$d"
done

hdr "PocketDev Kit uninstaller v$VERSION"
echo ""
if [ "$RESTORE" = "1" ]; then
  if [ -n "$NEWEST_BACKUP" ]; then
    echo "Restore: $(t "configs come back from backup" "configs voltam do backup") $NEWEST_BACKUP"
  else
    echo "Restore: $(t "no ~/.pocketdev-backup-* backup found — kit configs will be removed" "nenhum backup ~/.pocketdev-backup-* encontrado — configs do kit serão removidas")"
  fi
else
  echo "Configs: $(t "removes only the ones identical to the kit's; the ones you modified stay" "remove só as idênticas às do kit; as que você modificou ficam")"
fi
echo "$(t "Kit scripts and generated files: removed" "Scripts e arquivos gerados do kit: removidos")"
if [ "$PACKAGES" = "1" ]; then
  if [ -n "$KIT_PKGS" ]; then
    echo "$(t "Packages the kit installed, to be removed" "Pacotes que o kit instalou e serão removidos"): $KIT_PKGS"
  else
    echo "$(t "Packages: no kit manifest — no package will be removed" "Pacotes: sem manifesto do kit — nenhum pacote será removido")"
    echo "  $(t "(there is no way to know what was already yours; safety first)" "(não dá pra saber o que já era seu; segurança primeiro)")"
  fi
  echo "  $(t "(a package you already had before the kit is never removed)" "(pacote que você já tinha antes do kit nunca é removido)")"
else
  echo "$(t "Packages: stay installed (use --packages to remove the kit's)" "Pacotes: ficam instalados (use --packages pra remover os do kit)")"
fi
echo "$(t "Backups ~/.pocketdev-backup-*: never deleted here" "Backups ~/.pocketdev-backup-*: nunca apagados aqui")"
echo ""

if [ "$YES" != "1" ]; then
  echo "${C_YELLOW}$(t "Dry-run only. Nothing was removed." "Dry-run: nada foi removido.")${C_OFF}"
  echo "$(t "To uninstall" "Pra desinstalar"): sh lib/uninstall.sh --yes [--restore] [--packages]"
  exit 0
fi

# 1) Restore first, if asked and a backup exists
if [ "$RESTORE" = "1" ] && [ -n "$NEWEST_BACKUP" ]; then
  if [ -f "$SCRIPT_DIR/restore.sh" ]; then
    sh "$SCRIPT_DIR/restore.sh" --yes "$NEWEST_BACKUP" || echo "$(t "Warning: restore failed; continuing with the removal." "Warning: restore falhou; seguindo com a remoção.")"
  elif [ -f "$HOME/bin/pocketdev-restore" ]; then
    sh "$HOME/bin/pocketdev-restore" --yes "$NEWEST_BACKUP" || echo "$(t "Warning: restore failed; continuing with the removal." "Warning: restore falhou; seguindo com a remoção.")"
  fi
fi

# 2) Configs: delete only the ones identical to the kit's (modified stay, with a note)
printf '%s\n' "$CONFIG_PAIRS" | while IFS='|' read -r src dst; do
  [ -n "$src" ] || continue
  [ -e "$dst" ] || continue
  if [ -f "$KIT_ROOT/$src" ] && cmp -s "$KIT_ROOT/$src" "$dst"; then
    rm -f "$dst" && echo "$(t "removed" "removido"): $dst"
  elif [ "$RESTORE" = "1" ] && [ -n "$NEWEST_BACKUP" ]; then
    : # restore already handled it; what is left is yours
  else
    echo "$(t "kept (modified by you)" "mantido (modificado por você)"): $dst"
  fi
done

# 3) Generated files and kit scripts
for f in $GENERATED; do
  if [ -e "$f" ]; then
    rm -f "$f" && echo "$(t "removed" "removido"): $f"
  fi
done
rmdir "$HOME/.config/pocketdev" 2>/dev/null || true

# 4) Packages, only if asked
if [ "$PACKAGES" = "1" ]; then
  if [ -z "$KIT_PKGS" ]; then
    echo "$(t "No manifest: no package removed." "Sem manifesto: nenhum pacote removido.")"
  elif command -v pkg >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    pkg uninstall -y $KIT_PKGS || echo "$(t "Warning: some packages did not go; remove them with" "Warning: alguns pacotes não saíram; remova com"): pkg uninstall $KIT_PKGS"
  else
    echo "$(t "pkg not found; packages not removed." "pkg não encontrado; pacotes não removidos.")"
  fi
fi

echo ""
echo "$(t "Done. PocketDev is gone, your things stayed." "Done. O PocketDev saiu, suas coisas ficaram.")"
echo "$(t "If fish/zsh was your default shell and you removed the packages, run: chsh -s bash" "Se o fish/zsh era seu shell padrão e você removeu os pacotes, rode: chsh -s bash")"
echo "$(t "Old backups are still in ~/.pocketdev-backup-* (delete them by hand if you want)." "Backups antigos continuam em ~/.pocketdev-backup-* (apague na mão se quiser).")"
