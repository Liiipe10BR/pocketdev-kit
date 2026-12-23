#!/bin/sh
# PocketDev Kit uninstaller — remove o kit sem apagar o que é seu.
# Seguro por padrão: sem --yes só mostra o plano (dry-run).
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
VERSION="0.5.0"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
KIT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)  # este script mora em lib/
YES=0
RESTORE=0
PACKAGES=0
MENU=0

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --dry-run) YES=0 ;;
    --restore) RESTORE=1 ;;
    --packages) PACKAGES=1 ;;
    --menu) MENU=1 ;;
    -h|--help) sed -n '2,21p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

# Menu interativo: sem --yes num terminal, pergunta o nível da remoção.
if [ "$YES" != "1" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; }; then
  echo "PocketDev Kit uninstaller v$VERSION — o que você quer remover?"
  echo ""
  echo "  1) Só o kit          — configs do kit + scripts (pacotes ficam)"
  echo "  2) Kit + restaurar   — volta suas configs do backup mais novo"
  echo "  3) Kit + pacotes     — remove só os pacotes que o kit instalou"
  echo "  4) Tudo              — restaurar backup + remover pacotes"
  echo "  q) Cancelar"
  echo ""
  printf "Escolha [1/2/3/4/q] (Enter = 1): "
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    1|"") ;;
    2) RESTORE=1 ;;
    3) PACKAGES=1 ;;
    4) RESTORE=1; PACKAGES=1 ;;
    q|Q) echo "Cancelado. Nada foi removido."; exit 0 ;;
    *) echo "Opção inválida: $CHOICE" >&2; exit 2 ;;
  esac
  printf "Confirmar a remoção? [s/N]: "
  read -r CONFIRM || CONFIRM=""
  case "$CONFIRM" in
    s|S|sim|SIM|y|Y|yes|YES) YES=1 ;;
    *) echo "Cancelado. Nada foi removido."; exit 0 ;;
  esac
  echo ""
fi

TMUX_DST="${PREFIX:-$HOME/../usr}/etc/tmux.conf"
# Pares: config do kit -> destino instalado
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
configs/fastfetch/config.jsonc|$HOME/.config/fastfetch/config.jsonc
configs/htop/htoprc|$HOME/.config/htop/htoprc
configs/termux/termux.properties|$HOME/.termux/termux.properties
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
$HOME/.config/pocketdev/installed-packages
$HOME/.cache/pocketdev-greeting
"
MANIFEST="$HOME/.config/pocketdev/installed-packages"
KIT_PKGS=""
[ -f "$MANIFEST" ] && KIT_PKGS=$(tr "\n" " " < "$MANIFEST")

# Backup mais novo (para --restore)
NEWEST_BACKUP=""
for d in "$HOME"/.pocketdev-backup-*; do
  [ -d "$d" ] && NEWEST_BACKUP="$d"
done

echo "PocketDev Kit uninstaller v$VERSION"
echo ""
if [ "$RESTORE" = "1" ]; then
  if [ -n "$NEWEST_BACKUP" ]; then
    echo "Restore: configs voltam do backup $NEWEST_BACKUP"
  else
    echo "Restore: nenhum backup ~/.pocketdev-backup-* encontrado — configs do kit serão removidas"
  fi
else
  echo "Configs: remove só as idênticas às do kit; as que você modificou ficam"
fi
echo "Scripts e arquivos gerados do kit: removidos"
if [ "$PACKAGES" = "1" ]; then
  if [ -n "$KIT_PKGS" ]; then
    echo "Pacotes que o kit instalou e serão removidos: $KIT_PKGS"
  else
    echo "Pacotes: sem manifesto do kit — nenhum pacote será removido"
    echo "  (não dá pra saber o que já era seu; segurança primeiro)"
  fi
  echo "  (pacote que você já tinha antes do kit nunca é removido)"
else
  echo "Pacotes: ficam instalados (use --packages pra remover os do kit)"
fi
echo "Backups ~/.pocketdev-backup-*: nunca apagados aqui"
echo ""

if [ "$YES" != "1" ]; then
  echo "Dry-run only. Nothing was removed."
  echo "To uninstall: sh lib/uninstall.sh --yes [--restore] [--packages]"
  exit 0
fi

# 1) Restore primeiro, se pedido e houver backup
if [ "$RESTORE" = "1" ] && [ -n "$NEWEST_BACKUP" ]; then
  if [ -f "$SCRIPT_DIR/restore.sh" ]; then
    sh "$SCRIPT_DIR/restore.sh" --yes "$NEWEST_BACKUP" || echo "Warning: restore falhou; seguindo com a remoção."
  elif [ -f "$HOME/bin/pocketdev-restore" ]; then
    sh "$HOME/bin/pocketdev-restore" --yes "$NEWEST_BACKUP" || echo "Warning: restore falhou; seguindo com a remoção."
  fi
fi

# 2) Configs: apaga só idênticas às do kit (modificadas ficam, com aviso)
printf '%s\n' "$CONFIG_PAIRS" | while IFS='|' read -r src dst; do
  [ -n "$src" ] || continue
  [ -e "$dst" ] || continue
  if [ -f "$KIT_ROOT/$src" ] && cmp -s "$KIT_ROOT/$src" "$dst"; then
    rm -f "$dst" && echo "removed: $dst"
  elif [ "$RESTORE" = "1" ] && [ -n "$NEWEST_BACKUP" ]; then
    : # restore já cuidou; o que sobrou é seu
  else
    echo "kept (modified by you): $dst"
  fi
done

# 3) Arquivos gerados e scripts do kit
for f in $GENERATED; do
  if [ -e "$f" ]; then
    rm -f "$f" && echo "removed: $f"
  fi
done
rmdir "$HOME/.config/pocketdev" 2>/dev/null || true

# 4) Pacotes, só se pedido
if [ "$PACKAGES" = "1" ]; then
  if [ -z "$KIT_PKGS" ]; then
    echo "Sem manifesto: nenhum pacote removido."
  elif command -v pkg >/dev/null 2>&1; then
    # shellcheck disable=SC2086
    pkg uninstall -y $KIT_PKGS || echo "Warning: alguns pacotes não saíram; remova com: pkg uninstall $KIT_PKGS"
  else
    echo "pkg não encontrado; pacotes não removidos."
  fi
fi

echo ""
echo "Done. O PocketDev saiu, suas coisas ficaram."
echo "Se o fish/zsh era seu shell padrão e você removeu os pacotes, rode: chsh -s bash"
echo "Backups antigos continuam em ~/.pocketdev-backup-* (apague na mão se quiser)."
