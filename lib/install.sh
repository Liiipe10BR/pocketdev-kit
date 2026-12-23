#!/bin/sh
# PocketDev Kit installer v0.4.0 — dev environment for Android/Termux.
# Safe by default: without --yes it only prints the plan (dry-run).
# Existing configs are backed up before anything is overwritten.
#
# Usage:
#   sh pocketdev.sh                            # menu central (sessão, doctor, install, restore, uninstall)
#   sh lib/install.sh                              # menu interativo (dev raiz / vibe code / ambos)
#   sh lib/install.sh --profile raiz|vibe|ambos    # atalhos do menu
#   sh lib/install.sh --yes                        # install essential (inclui GitHub CLI)
#   sh lib/install.sh --yes --profile full         # + node, python, lazygit...
#   sh lib/install.sh --yes --profile ai           # full + OpenCode (Hope2333 build)
#   sh lib/install.sh --yes --set-fish-shell       # also make fish the login shell
#   sh lib/install.sh --yes --configs-only         # only copy configs (no pkg)
#   sh lib/install.sh --yes --profile full --with-gitea  # + local Gitea (127.0.0.1:3000)
#   sh lib/install.sh --yes --with-yazi    # + yazi file manager (optional, ranger stays)
#   sh lib/install.sh --yes --with-services # + sshd + wake-lock on every fish start

set -u
VERSION="0.4.0"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
KIT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)  # este script mora em lib/
PROFILE=""
MENU=0
YES=0
CONFIGS_ONLY=0
SET_FISH=0
WITH_OPENCODE=0
WITH_GITEA=0
WITH_YAZI=0
WITH_SERVICES=0

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --dry-run) YES=0 ;;
    --configs-only) CONFIGS_ONLY=1 ;;
    --set-fish-shell) SET_FISH=1 ;;
    --with-opencode) WITH_OPENCODE=1 ;;
    --with-gitea) WITH_GITEA=1 ;;
    --with-yazi) WITH_YAZI=1 ;;
    --with-services) WITH_SERVICES=1 ;;
    --menu) MENU=1 ;;
    --profile)
      shift
      PROFILE="${1:-essential}"
      ;;
    --profile=*) PROFILE="${1#--profile=}" ;;
    -h|--help)
      sed -n '2,16p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Try: sh lib/install.sh --help" >&2
      exit 2
      ;;
  esac
  shift
done

# Menu interativo: sem --profile num terminal de verdade, pergunta o estilo.
if [ -z "$PROFILE" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; }; then
  echo "PocketDev Kit v$VERSION — como você programa?"
  echo ""
  echo "  1) Dev + AI   — tudo: dev raiz + vibe code. (full + IA)"
  echo "  2) Dev raiz   — editor, terminal e ferramentas. Sem IA. (full)"
  echo "  3) Vibe code  — OpenCode como agente, kit enxuto. (essential + IA)"
  echo ""
  printf "Escolha [1/2/3] (Enter = 1): "
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    1|"") PROFILE="ambos" ;;
    2) PROFILE="raiz" ;;
    3) PROFILE="vibe" ;;
    *) echo "Opção inválida: $CHOICE" >&2; exit 2 ;;
  esac
  # Extras opcionais: pergunta em vez de exigir flag escondida.
  if [ "$WITH_YAZI" != "1" ]; then
    printf "Adicionar o yazi (gerenciador de arquivos opcional)? [s/N]: "
    read -r EXTRA || EXTRA=""
    case "$EXTRA" in s|S|sim|SIM|y|Y|yes|YES) WITH_YAZI=1 ;; esac
  fi
  if [ "$WITH_GITEA" != "1" ]; then
    printf "Adicionar Gitea local (seu servidor Git em 127.0.0.1)? [s/N]: "
    read -r EXTRA || EXTRA=""
    case "$EXTRA" in s|S|sim|SIM|y|Y|yes|YES) WITH_GITEA=1 ;; esac
  fi
  if [ "$WITH_SERVICES" != "1" ]; then
    printf "Ligar sshd + wake-lock ao abrir o fish? (gasta bateria; use chave SSH) [s/N]: "
    read -r EXTRA || EXTRA=""
    case "$EXTRA" in s|S|sim|SIM|y|Y|yes|YES) WITH_SERVICES=1 ;; esac
  fi
  if [ "$SET_FISH" != "1" ]; then
    printf "Definir o fish como shell padrão do Termux? [s/N]: "
    read -r EXTRA || EXTRA=""
    case "$EXTRA" in s|S|sim|SIM|y|Y|yes|YES) SET_FISH=1 ;; esac
  fi
  if [ "$YES" != "1" ]; then
    printf "Instalar agora? [s/N] (N = só mostra o plano): "
    read -r CONFIRM || CONFIRM=""
    case "$CONFIRM" in s|S|sim|SIM|y|Y|yes|YES) YES=1 ;; esac
  fi
  echo ""
fi
[ -z "$PROFILE" ] && PROFILE="essential"

case "$PROFILE" in
  essential|full|ai) ;;
  raiz)  PROFILE="full" ;;
  vibe)  PROFILE="essential"; WITH_OPENCODE=1 ;;
  ambos) PROFILE="ai" ;;
  *)
    echo "Invalid profile: $PROFILE (use raiz, vibe, ambos, essential, full or ai)" >&2
    exit 2
    ;;
esac
[ "$PROFILE" = "ai" ] && WITH_OPENCODE=1

ESSENTIAL_PKGS="fish tmux neovim ranger fastfetch htop git gh ripgrep fzf fd bat eza curl unzip zip jq tree"
FULL_PKGS="nodejs-lts python openssh lazygit zoxide ncdu rsync wget"
PKGS="$ESSENTIAL_PKGS"
if [ "$PROFILE" = "full" ] || [ "$PROFILE" = "ai" ]; then
  PKGS="$PKGS $FULL_PKGS"
fi
[ "$WITH_GITEA" = "1" ] && PKGS="$PKGS gitea"
[ "$WITH_YAZI" = "1" ] && PKGS="$PKGS yazi"
[ "$WITH_SERVICES" = "1" ] && case " $PKGS " in *" openssh "*) ;; *) PKGS="$PKGS openssh" ;; esac

echo "PocketDev Kit v$VERSION — profile: $PROFILE"
echo ""
echo "Packages: $PKGS"
[ "$WITH_OPENCODE" = "1" ] && echo "Plus: OpenCode via Hope2333/opencode-termux installer"
echo "Configs: fish, tmux (usr/etc), neovim, ranger, fastfetch, htop, termux.properties (with backup)"
[ "$WITH_GITEA" = "1" ] && echo "Plus: Gitea local-only (127.0.0.1:3000, registration off)"
[ "$WITH_YAZI" = "1" ] && echo "Plus: yazi file manager (optional; ranger stays installed)"
[ "$WITH_SERVICES" = "1" ] && echo "Plus: services on fish start — sshd (key auth recommended) + termux-wake-lock (battery)"
echo ""

if [ "$YES" != "1" ]; then
  echo "Dry-run only. Nothing was installed or changed."
  echo "To install: sh lib/install.sh --yes --profile $PROFILE"
  exit 0
fi

# --- packages ---------------------------------------------------------------
FAILED=""
if [ "$CONFIGS_ONLY" != "1" ]; then
  if ! command -v pkg >/dev/null 2>&1; then
    echo "pkg not found — this installer targets Termux on Android." >&2
    echo "Use --configs-only to copy just the config files." >&2
    exit 1
  fi
  echo "Updating package lists..."
  pkg update -y || echo "Warning: pkg update failed, continuing anyway."
  # Manifesto: anota quais pacotes o kit instalou (os que já existiam
  # NÃO entram — o desinstalador só remove o que o kit trouxe).
  MANIFEST_DIR="$HOME/.config/pocketdev"
  MANIFEST="$MANIFEST_DIR/installed-packages"
  mkdir -p "$MANIFEST_DIR"
  touch "$MANIFEST"
  for p in $PKGS; do
    if dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed"; then
      echo "Already installed, keeping yours: $p"
      continue
    fi
    echo "Installing $p..."
    if pkg install -y "$p"; then
      grep -qx "$p" "$MANIFEST" || echo "$p" >> "$MANIFEST"
    else
      FAILED="$FAILED $p"
      echo "  skipped (failed): $p"
    fi
  done
fi

# --- OpenCode (explicit opt-in only) ---------------------------------------
if [ "$WITH_OPENCODE" = "1" ] && [ "$CONFIGS_ONLY" != "1" ]; then
  if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
    echo "OpenCode already present, skipping."
  else
    echo ""
    echo "Installing OpenCode from Hope2333/opencode-termux:"
    echo "  https://github.com/Hope2333/opencode-termux"
    echo "This runs their official install script."
    if curl -fsSL https://hope2333.github.io/repo/install.sh | sh -s -- --install opencode; then
      echo "OpenCode installed."
    else
      FAILED="$FAILED opencode"
      echo "OpenCode install failed — see the repo above for manual options."
    fi
  fi
fi

# --- configs with backup ----------------------------------------------------
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="$HOME/.pocketdev-backup-$STAMP"
BACKED_UP=0

install_config() {
  src="$1"; dst="$2"
  # Already identical to the kit version: no copy, no backup.
  # Re-running the installer must not pile up duplicate backups.
  if [ -e "$dst" ] && cmp -s "$src" "$dst"; then
    echo "unchanged: $dst"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ]; then
    mkdir -p "$BACKUP_DIR"
    rel="${dst#$HOME/}"
    [ "$rel" = "$dst" ] && rel=$(printf '%s' "$dst" | sed 's|^/||; s|/|_|g')
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp "$dst" "$BACKUP_DIR/$rel"
    BACKED_UP=1
  fi
  cp "$src" "$dst"
  echo "config: $dst"
}

TMUX_DST="${PREFIX:-$HOME/../usr}/etc/tmux.conf"
install_config "$KIT_ROOT/configs/fish/config.fish"      "$HOME/.config/fish/config.fish"
install_config "$KIT_ROOT/configs/fish/conf.d/dev.fish"  "$HOME/.config/fish/conf.d/dev.fish"
install_config "$KIT_ROOT/configs/tmux/tmux.conf"        "$TMUX_DST"
install_config "$KIT_ROOT/configs/nvim/init.lua"         "$HOME/.config/nvim/init.lua"
install_config "$KIT_ROOT/configs/nvim/lua/config/lazy.lua"   "$HOME/.config/nvim/lua/config/lazy.lua"
install_config "$KIT_ROOT/configs/nvim/lua/plugins/init.lua"  "$HOME/.config/nvim/lua/plugins/init.lua"
install_config "$KIT_ROOT/configs/nvim/lua/plugins/termux.lua" "$HOME/.config/nvim/lua/plugins/termux.lua"
install_config "$KIT_ROOT/configs/nvim/lua/plugins/ui.lua"    "$HOME/.config/nvim/lua/plugins/ui.lua"
install_config "$KIT_ROOT/configs/ranger/rc.conf"        "$HOME/.config/ranger/rc.conf"
install_config "$KIT_ROOT/configs/ranger/rifle.conf"     "$HOME/.config/ranger/rifle.conf"
install_config "$KIT_ROOT/configs/ranger/scope.sh"       "$HOME/.config/ranger/scope.sh"
install_config "$KIT_ROOT/configs/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
install_config "$KIT_ROOT/configs/htop/htoprc"           "$HOME/.config/htop/htoprc"
install_config "$KIT_ROOT/configs/termux/termux.properties" "$HOME/.termux/termux.properties"
install_config "$KIT_ROOT/configs/npmrc"                 "$HOME/.npmrc"
if [ "$WITH_OPENCODE" = "1" ]; then
  install_config "$KIT_ROOT/configs/opencode/cli.json"   "$HOME/.config/opencode/cli.json"
  install_config "$KIT_ROOT/configs/opencode/plugins/sidebar-extras/tui.tsx" "$HOME/.config/opencode/plugins/sidebar-extras/tui.tsx"
  for k in "$HOME"/.config/opencode/*.key; do
    [ -e "$k" ] && chmod 600 "$k"
  done
fi
# Serviços opcionais: arquivo gerado, fácil de desligar apagando ele.
SERVICES_FILE="$HOME/.config/fish/conf.d/pocketdev-services.fish"
if [ "$WITH_SERVICES" = "1" ]; then
  mkdir -p "$(dirname "$SERVICES_FILE")"
  cat > "$SERVICES_FILE" <<'EOF'
# PocketDev services — gerado pelo install.sh (--with-services).
# Desligar: apague este arquivo e rode termux-wake-unlock.
if status is-interactive
    # sshd: só sobe se não estiver rodando (evita erro de bind).
    # Segurança: prefira chave SSH, sem senha
    # (PasswordAuthentication no em $PREFIX/etc/ssh/sshd_config).
    if type -q sshd
        pgrep -x sshd >/dev/null; or sshd
    end
    # wake-lock: impede o Android de matar o Termux; drena bateria.
    if type -q termux-wake-lock
        termux-wake-lock
    end
end
EOF
  echo "services: sshd + wake-lock on fish start ($SERVICES_FILE)"
elif [ -f "$SERVICES_FILE" ] && grep -q "PocketDev services" "$SERVICES_FILE"; then
  rm -f "$SERVICES_FILE"
  echo "services: desligados (arquivo removido; rode termux-wake-unlock se preciso)"
fi

chmod +x "$HOME/.config/ranger/scope.sh"
echo "Run termux-reload-settings to apply termux.properties (extra keys)."

# PocketDev scripts in ~/bin
mkdir -p "$HOME/bin"
cp "$KIT_ROOT/pocketdev.sh" "$HOME/bin/pocketdev"
cp "$SCRIPT_DIR/doctor.sh"  "$HOME/bin/pocketdev-doctor"
cp "$SCRIPT_DIR/session.sh" "$HOME/bin/pocketdev-session"
cp "$SCRIPT_DIR/restore.sh" "$HOME/bin/pocketdev-restore"
cp "$SCRIPT_DIR/uninstall.sh" "$HOME/bin/pocketdev-uninstall"
chmod +x "$HOME/bin/pocketdev" "$HOME/bin/pocketdev-doctor" "$HOME/bin/pocketdev-session" "$HOME/bin/pocketdev-restore" "$HOME/bin/pocketdev-uninstall"
echo "scripts: ~/bin/pocketdev (menu central), ~/bin/pocketdev-doctor, ~/bin/pocketdev-session, ~/bin/pocketdev-restore, ~/bin/pocketdev-uninstall"
mkdir -p "$HOME/.config/pocketdev"
printf '%s\n' "$PROFILE" > "$HOME/.config/pocketdev/profile"
# Onde o kit mora: o menu central usa pra achar o install.sh
# (atualizar/mudar perfil) mesmo rodando de fora da pasta do repo.
printf '%s\n' "$KIT_ROOT" > "$HOME/.config/pocketdev/kit-dir"

if [ "$PROFILE" = "full" ] || [ "$PROFILE" = "ai" ]; then
  if command -v git >/dev/null 2>&1; then
    # Behavior only: existing name/e-mail are preserved.
    git config --global init.defaultBranch main
    git config --global pull.rebase true
    git config --global fetch.prune true
    git config --global push.autoSetupRemote true
    git config --global core.editor nvim
    git config --global alias.st 'status -sb'
    git config --global alias.lg 'log --oneline --graph --decorate -15'
  fi
fi

if [ "$WITH_GITEA" = "1" ]; then
  install_config "$KIT_ROOT/configs/gitea/app.ini.template" "$HOME/.config/gitea/app.ini.template"
  for f in gitea-setup gitea-start gitea-stop gitea-backup; do
    cp "$KIT_ROOT/scripts/$f" "$HOME/bin/$f"
  done
  chmod +x "$HOME"/bin/gitea-*
  if command -v gitea >/dev/null 2>&1; then
    "$HOME/bin/gitea-setup" || echo "Warning: gitea-setup failed; run ~/bin/gitea-setup manually."
  else
    echo "Gitea scripts installed; run ~/bin/gitea-setup after: pkg install gitea"
  fi
fi

if [ "$SET_FISH" = "1" ]; then
  if command -v chsh >/dev/null 2>&1 && command -v fish >/dev/null 2>&1; then
    chsh -s fish && echo "Login shell set to fish (open a new Termux session)."
  else
    echo "Could not set fish as login shell (chsh or fish missing)."
  fi
fi

echo ""
[ "$BACKED_UP" = "1" ] && echo "Old configs backed up to: $BACKUP_DIR"
[ "$BACKED_UP" = "1" ] && echo "Restore them anytime with: ~/bin/pocketdev-restore --yes"
if [ -n "$FAILED" ]; then
  echo "Some packages failed:$FAILED"
  echo "The kit still works without them; retry later with: pkg install$FAILED"
fi
echo ""
echo "Done. Next steps:"
echo "  1. Open a new Termux session (fastfetch should greet you if fish is your shell)"
echo "  2. Run: pocketdev   (menu central — sessão, doctor, restore, tudo num lugar)"
echo "  3. Start coding: ~/bin/pocketdev-session \"\$HOME\""
echo "  4. Optional: gh auth login (GitHub CLI, pra criar/clonar repos do celular)"
echo "  5. First Neovim launch downloads plugins (needs internet, one time)"
