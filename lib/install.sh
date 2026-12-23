#!/bin/sh
# PocketDev Kit installer v0.5.1 — dev environment for Android/Termux.
# Seguro por padrão: sem --yes só mostra o plano (dry-run).
# Configs existentes ganham backup antes de qualquer alteração.
#
# Uso:
#   sh pocketdev.sh                 # menu central (recomendado)
#   sh lib/install.sh               # menu: perfil -> recomendado ou personalizar
#   sh lib/install.sh --yes --profile raiz|vibe|ambos
#   sh lib/install.sh --yes --profile full|ai|essential   # perfis técnicos
#   Personalizar por flag (sem menu):
#     --shell fish|zsh  --files ranger|yazi|both|none
#     --editor nvim|vim --langs both|python|node|none
#     --set-shell       # define o shell escolhido como padrão do Termux
#   Extras: --with-gitea (Gitea local) --with-services (sshd + wake-lock)
#           --with-yazi (legado: soma yazi ao ranger)
#           --configs-only (só configs, sem pkg) --with-opencode
#
# As escolhas ficam em ~/.config/pocketdev/choices e o Doctor e a
# sessão tmux respeitam: quem escolheu zsh/yazi/vim não é cobrado
# por fish/ranger/Neovim.

set -u
VERSION="0.5.1"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
KIT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)  # este script mora em lib/
PROFILE=""
MENU=0
INTERACTIVE=0
YES=0
DRY_RUN=0
CONFIGS_ONLY=0
SET_SHELL=0
WITH_OPENCODE=0
WITH_GITEA=""
WITH_YAZI=0
WITH_SERVICES=""
SHELL_CHOICE=""
FILES_CHOICE=""
EDITOR_CHOICE=""
LANGS_CHOICE=""

while [ $# -gt 0 ]; do
  case "$1" in
    --yes) YES=1 ;;
    --dry-run) YES=0; DRY_RUN=1 ;;
    --configs-only) CONFIGS_ONLY=1 ;;
    --set-shell) SET_SHELL=1 ;;
    --set-fish-shell) SET_SHELL=1; SHELL_CHOICE="fish" ;;
    --with-opencode) WITH_OPENCODE=1 ;;
    --with-gitea) WITH_GITEA=1 ;;
    --with-yazi) WITH_YAZI=1 ;;
    --with-services) WITH_SERVICES=1 ;;
    --menu) MENU=1 ;;
    --profile) shift; PROFILE="${1:-essential}" ;;
    --profile=*) PROFILE="${1#--profile=}" ;;
    --shell) shift; SHELL_CHOICE="${1:-}" ;;
    --shell=*) SHELL_CHOICE="${1#--shell=}" ;;
    --files) shift; FILES_CHOICE="${1:-}" ;;
    --files=*) FILES_CHOICE="${1#--files=}" ;;
    --editor) shift; EDITOR_CHOICE="${1:-}" ;;
    --editor=*) EDITOR_CHOICE="${1#--editor=}" ;;
    --langs) shift; LANGS_CHOICE="${1:-}" ;;
    --langs=*) LANGS_CHOICE="${1#--langs=}" ;;
    -h|--help) sed -n '2,23p' "$0"; exit 0 ;;
    *)
      echo "Opção desconhecida: $1" >&2
      echo "Tente: sh lib/install.sh --help" >&2
      exit 2
      ;;
  esac
  shift
done

# Escolhas da instalação anterior (atualizar mantém o que a pessoa
# já escolheu; recomendado numa atualização não desfaz nada).
CUR_SHELL=""; CUR_FILES=""; CUR_EDITOR=""; CUR_LANGS=""
if [ -r "$HOME/.config/pocketdev/choices" ]; then
  while IFS='=' read -r _k _v; do
    case "$_k" in
      shell) CUR_SHELL="$_v" ;;
      files) CUR_FILES="$_v" ;;
      editor) CUR_EDITOR="$_v" ;;
      langs) CUR_LANGS="$_v" ;;
    esac
  done < "$HOME/.config/pocketdev/choices"
fi
[ -z "$WITH_GITEA" ] && { [ -e "$HOME/bin/gitea-start" ] && WITH_GITEA=1 || WITH_GITEA=0; }
[ -z "$WITH_SERVICES" ] && { { [ -f "$HOME/.config/fish/conf.d/pocketdev-services.fish" ] || [ -f "$HOME/.config/pocketdev/services.zsh" ]; } && WITH_SERVICES=1 || WITH_SERVICES=0; }

# Padrões (recomendado): o setup testado no celular fraco.
apply_defaults() {
  [ -z "$SHELL_CHOICE" ] && SHELL_CHOICE="${CUR_SHELL:-fish}"
  [ -z "$FILES_CHOICE" ] && FILES_CHOICE="${CUR_FILES:-ranger}"
  [ -z "$EDITOR_CHOICE" ] && EDITOR_CHOICE="${CUR_EDITOR:-nvim}"
  if [ -z "$LANGS_CHOICE" ]; then
    if [ -n "$CUR_LANGS" ]; then LANGS_CHOICE="$CUR_LANGS"
    elif [ "$PROFILE" = "full" ] || [ "$PROFILE" = "ai" ] || [ "$PROFILE" = "raiz" ] || [ "$PROFILE" = "ambos" ]; then LANGS_CHOICE="both"
    else LANGS_CHOICE="none"; fi
  fi
  [ "$WITH_YAZI" = "1" ] && [ "$FILES_CHOICE" = "ranger" ] && FILES_CHOICE="both"
}

ask_yes_no() { # pergunta padrão(s|n) -> 0 se sim
  printf "%s " "$1"
  read -r _a || _a=""
  [ -z "$_a" ] && _a="$2"
  case "$_a" in s|S|sim|SIM|y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

# --- menu interativo ---------------------------------------------------------
if [ -z "$PROFILE" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; }; then
  INTERACTIVE=1
  echo "PocketDev Kit v$VERSION — como você programa?"
  echo ""
  echo "  1) Dev + AI   — tudo: editor, terminal, ferramentas e o agente OpenCode"
  echo "  2) Dev raiz   — editor, terminal e ferramentas, sem IA"
  echo "  3) Vibe code  — OpenCode como agente, kit enxuto"
  echo ""
  printf "Escolha [1/2/3] (Enter = 1): "
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    1|"") PROFILE="ambos" ;;
    2) PROFILE="raiz" ;;
    3) PROFILE="vibe" ;;
    *) echo "Opção inválida: $CHOICE" >&2; exit 2 ;;
  esac
  apply_defaults

  echo ""
  echo "Como você quer instalar?"
  echo "  1) Recomendado — $SHELL_CHOICE, $EDITOR_CHOICE, $FILES_CHOICE, tudo pronto"
  echo "  2) Personalizar — escolher shell, arquivos, editor e linguagens"
  printf "Escolha [1/2] (Enter = 1): "
  read -r MODE || MODE=""
  case "$MODE" in
    1|"") SET_SHELL=1 ;;
    2)
      echo ""
      case "$SHELL_CHOICE" in fish) _d=1 ;; *) _d=2 ;; esac
      echo "Shell (a cara do terminal):"
      echo "  1) fish — sugestões enquanto digita, atalhos prontos (recomendado)"
      echo "  2) zsh  — mais leve e rápido, mesmos atalhos, sem plugins"
      printf "Escolha [1/2] (Enter = %s): " "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) SHELL_CHOICE="fish" ;; 2) SHELL_CHOICE="zsh" ;; *) echo "Opção inválida: $_c" >&2; exit 2 ;; esac

      case "$FILES_CHOICE" in ranger) _d=1 ;; yazi) _d=2 ;; both) _d=3 ;; *) _d=4 ;; esac
      echo ""
      echo "Gerenciador de arquivos:"
      echo "  1) ranger — clássico, config pronta (recomendado)"
      echo "  2) yazi   — moderno e rápido (puxa dependências pesadas)"
      echo "  3) os dois"
      echo "  4) nenhum"
      printf "Escolha [1-4] (Enter = %s): " "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) FILES_CHOICE="ranger" ;; 2) FILES_CHOICE="yazi" ;; 3) FILES_CHOICE="both" ;; 4) FILES_CHOICE="none" ;; *) echo "Opção inválida: $_c" >&2; exit 2 ;; esac

      case "$EDITOR_CHOICE" in nvim) _d=1 ;; *) _d=2 ;; esac
      echo ""
      echo "Editor:"
      echo "  1) Neovim — plugins, explorador, busca (recomendado)"
      echo "  2) Vim    — bem mais leve, sem plugins"
      printf "Escolha [1/2] (Enter = %s): " "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) EDITOR_CHOICE="nvim" ;; 2) EDITOR_CHOICE="vim" ;; *) echo "Opção inválida: $_c" >&2; exit 2 ;; esac

      case "$LANGS_CHOICE" in both) _d=1 ;; python) _d=2 ;; node) _d=3 ;; *) _d=4 ;; esac
      echo ""
      echo "Linguagens:"
      echo "  1) Python + Node"
      echo "  2) só Python"
      echo "  3) só Node"
      echo "  4) nenhuma"
      printf "Escolha [1-4] (Enter = %s): " "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) LANGS_CHOICE="both" ;; 2) LANGS_CHOICE="python" ;; 3) LANGS_CHOICE="node" ;; 4) LANGS_CHOICE="none" ;; *) echo "Opção inválida: $_c" >&2; exit 2 ;; esac

      echo ""
      if ask_yes_no "Adicionar Gitea local (seu servidor Git em 127.0.0.1)? [s/N]:" n; then WITH_GITEA=1; else WITH_GITEA=0; fi
      if ask_yes_no "Ligar sshd + wake-lock ao abrir o shell? (gasta bateria; use chave SSH) [s/N]:" n; then WITH_SERVICES=1; else WITH_SERVICES=0; fi
      if ask_yes_no "Definir o $SHELL_CHOICE como shell padrão do Termux? (recomendado, liga os atalhos) [S/n]:" s; then SET_SHELL=1; else SET_SHELL=0; fi
      ;;
    *) echo "Opção inválida: $MODE" >&2; exit 2 ;;
  esac
fi
[ -z "$PROFILE" ] && PROFILE="essential"
apply_defaults

case "$PROFILE" in
  essential|full|ai) ;;
  raiz)  PROFILE="full" ;;
  vibe)  PROFILE="essential"; WITH_OPENCODE=1 ;;
  ambos) PROFILE="ai" ;;
  *)
    echo "Perfil inválido: $PROFILE (use raiz, vibe, ambos, essential, full ou ai)" >&2
    exit 2
    ;;
esac
[ "$PROFILE" = "ai" ] && WITH_OPENCODE=1
case "$SHELL_CHOICE" in fish|zsh) ;; *) echo "Shell inválido: $SHELL_CHOICE (fish ou zsh)" >&2; exit 2 ;; esac
case "$FILES_CHOICE" in ranger|yazi|both|none) ;; *) echo "Arquivos inválido: $FILES_CHOICE (ranger, yazi, both ou none)" >&2; exit 2 ;; esac
case "$EDITOR_CHOICE" in nvim|vim) ;; *) echo "Editor inválido: $EDITOR_CHOICE (nvim ou vim)" >&2; exit 2 ;; esac
case "$LANGS_CHOICE" in both|python|node|none) ;; *) echo "Linguagens inválido: $LANGS_CHOICE (both, python, node ou none)" >&2; exit 2 ;; esac

case "$PROFILE" in
  ai) PROFILE_NAME="Dev + AI" ;;
  full) PROFILE_NAME="Dev raiz" ;;
  *) PROFILE_NAME="Vibe code" ;;
esac

# --- pacotes conforme as escolhas ---------------------------------------------
PKGS="tmux fastfetch htop git gh ripgrep fzf fd bat eza curl unzip zip jq tree"
PKGS="$PKGS $SHELL_CHOICE"
[ "$EDITOR_CHOICE" = "nvim" ] && PKGS="$PKGS neovim" || PKGS="$PKGS vim"
case "$FILES_CHOICE" in
  ranger) PKGS="$PKGS ranger" ;;
  yazi) PKGS="$PKGS yazi" ;;
  both) PKGS="$PKGS ranger yazi" ;;
esac
if [ "$PROFILE" = "full" ] || [ "$PROFILE" = "ai" ]; then
  PKGS="$PKGS openssh lazygit zoxide ncdu rsync wget"
fi
case "$LANGS_CHOICE" in
  both) PKGS="$PKGS python nodejs-lts" ;;
  python) PKGS="$PKGS python" ;;
  node) PKGS="$PKGS nodejs-lts" ;;
esac
[ "$WITH_GITEA" = "1" ] && PKGS="$PKGS gitea"
[ "$WITH_SERVICES" = "1" ] && case " $PKGS " in *" openssh "*) ;; *) PKGS="$PKGS openssh" ;; esac

case "$LANGS_CHOICE" in
  both) LANGS_NAME="Python + Node" ;;
  python) LANGS_NAME="só Python" ;;
  node) LANGS_NAME="só Node" ;;
  none) LANGS_NAME="nenhuma" ;;
esac
case "$FILES_CHOICE" in
  both) FILES_NAME="ranger + yazi" ;;
  none) FILES_NAME="nenhum" ;;
  *) FILES_NAME="$FILES_CHOICE" ;;
esac

echo ""
echo "PocketDev Kit v$VERSION — perfil: $PROFILE_NAME"
echo "Shell: $SHELL_CHOICE$([ "$SET_SHELL" = "1" ] && echo ' (vira o padrão do Termux)') · Arquivos: $FILES_NAME · Editor: $EDITOR_CHOICE · Linguagens: $LANGS_NAME"
echo "Pacotes: $PKGS"
[ "$WITH_OPENCODE" = "1" ] && echo "Mais: OpenCode via instalador do Hope2333/opencode-termux"
echo "Configs: $SHELL_CHOICE, tmux (usr/etc), $EDITOR_CHOICE$([ "$FILES_CHOICE" = "ranger" ] || [ "$FILES_CHOICE" = "both" ] && echo ', ranger'), fastfetch, htop, termux.properties (com backup)"
[ "$WITH_GITEA" = "1" ] && echo "Mais: Gitea só local (127.0.0.1:3000, registro fechado)"
[ "$WITH_SERVICES" = "1" ] && echo "Mais: sshd + wake-lock ao abrir o shell (gasta bateria; chave SSH recomendada)"
echo ""

# Confirmação única, depois do resumo (menu interativo).
if [ "$YES" != "1" ] && [ "$DRY_RUN" != "1" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; } && [ "$INTERACTIVE" = "1" ]; then
  if ask_yes_no "Instalar agora? [S/n] (n = só mostra o plano):" s; then YES=1; fi
  echo ""
fi

if [ "$YES" != "1" ]; then
  echo "Dry-run: nada foi instalado nem alterado."
  echo "Pra instalar: sh lib/install.sh --yes --profile $PROFILE --shell $SHELL_CHOICE --files $FILES_CHOICE --editor $EDITOR_CHOICE --langs $LANGS_CHOICE"
  exit 0
fi

# --- pacotes ------------------------------------------------------------------
FAILED=""
if [ "$CONFIGS_ONLY" != "1" ]; then
  if ! command -v pkg >/dev/null 2>&1; then
    echo "pkg não encontrado — este instalador é pro Termux no Android." >&2
    echo "Use --configs-only pra copiar só as configs." >&2
    exit 1
  fi
  echo "Atualizando listas de pacotes..."
  if ! pkg update -y; then
    # Mirror fora do ar é o erro nº 1 de quem instala pela primeira
    # vez. Em vez de seguir e falhar pacote por pacote, oferece a
    # troca de mirror na hora: Mirror group -> All mirrors testa os
    # mirrors e escolhe um que responde.
    echo ""
    echo "O pkg update falhou — provavelmente o mirror do Termux"
    echo "está fora do ar ou lento na sua rede. Tem conserto:"
    echo ""
    echo "  termux-change-repo"
    echo "  -> escolha \"Mirror group\" (setas + espaço, depois Enter)"
    echo "  -> escolha \"All mirrors\" e confirme"
    echo ""
    if [ -t 0 ] && command -v termux-change-repo >/dev/null 2>&1; then
      if ask_yes_no "Quer abrir o termux-change-repo agora? [S/n]:" s; then
        termux-change-repo || true
        echo "Tentando o pkg update de novo..."
      fi
    fi
    if ! pkg update -y; then
      echo "" >&2
      echo "O pkg update continua falhando. Nada foi instalado ainda." >&2
      echo "Confira sua internet, rode termux-change-repo (Mirror group" >&2
      echo "-> All mirrors), depois pkg update && pkg upgrade, e rode o" >&2
      echo "instalador de novo:" >&2
      echo "  sh pocketdev.sh" >&2
      exit 1
    fi
  fi
  # Manifesto: anota quais pacotes o kit instalou (os que já existiam
  # NÃO entram — o desinstalador só remove o que o kit trouxe).
  MANIFEST_DIR="$HOME/.config/pocketdev"
  MANIFEST="$MANIFEST_DIR/installed-packages"
  mkdir -p "$MANIFEST_DIR"
  touch "$MANIFEST"
  for p in $PKGS; do
    if dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed"; then
      echo "Já instalado, mantendo o seu: $p"
      continue
    fi
    echo "Instalando $p..."
    if pkg install -y "$p"; then
      grep -qx "$p" "$MANIFEST" || echo "$p" >> "$MANIFEST"
    else
      FAILED="$FAILED $p"
      echo "  pulado (falhou): $p"
    fi
  done
fi

# --- OpenCode (opt-in explícito) ----------------------------------------------
if [ "$WITH_OPENCODE" = "1" ] && [ "$CONFIGS_ONLY" != "1" ]; then
  if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
    echo "OpenCode já presente, pulando."
  else
    echo ""
    echo "Instalando o OpenCode do Hope2333/opencode-termux:"
    echo "  https://github.com/Hope2333/opencode-termux"
    echo "Isso roda o script oficial de instalação deles."
    if curl -fsSL https://hope2333.github.io/repo/install.sh | sh -s -- --install opencode; then
      echo "OpenCode instalado."
    else
      FAILED="$FAILED opencode"
      echo "A instalação do OpenCode falhou — veja o repo acima pras opções manuais."
    fi
  fi
fi

# --- configs com backup ---------------------------------------------------------
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="$HOME/.pocketdev-backup-$STAMP"
BACKED_UP=0

install_config() {
  src="$1"; dst="$2"
  # Idêntica à versão do kit: sem cópia, sem backup duplicado.
  if [ -e "$dst" ] && cmp -s "$src" "$dst"; then
    echo "sem mudança: $dst"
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
if [ "$SHELL_CHOICE" = "fish" ]; then
  install_config "$KIT_ROOT/configs/fish/config.fish"      "$HOME/.config/fish/config.fish"
  install_config "$KIT_ROOT/configs/fish/conf.d/dev.fish"  "$HOME/.config/fish/conf.d/dev.fish"
else
  install_config "$KIT_ROOT/configs/zsh/zshrc"             "$HOME/.zshrc"
fi
install_config "$KIT_ROOT/configs/tmux/tmux.conf"          "$TMUX_DST"
if [ "$EDITOR_CHOICE" = "nvim" ]; then
  install_config "$KIT_ROOT/configs/nvim/init.lua"         "$HOME/.config/nvim/init.lua"
  install_config "$KIT_ROOT/configs/nvim/lua/config/lazy.lua"   "$HOME/.config/nvim/lua/config/lazy.lua"
  install_config "$KIT_ROOT/configs/nvim/lua/plugins/init.lua"  "$HOME/.config/nvim/lua/plugins/init.lua"
  install_config "$KIT_ROOT/configs/nvim/lua/plugins/termux.lua" "$HOME/.config/nvim/lua/plugins/termux.lua"
  install_config "$KIT_ROOT/configs/nvim/lua/plugins/ui.lua"    "$HOME/.config/nvim/lua/plugins/ui.lua"
else
  install_config "$KIT_ROOT/configs/vim/vimrc"             "$HOME/.vimrc"
fi
if [ "$FILES_CHOICE" = "ranger" ] || [ "$FILES_CHOICE" = "both" ]; then
  install_config "$KIT_ROOT/configs/ranger/rc.conf"        "$HOME/.config/ranger/rc.conf"
  install_config "$KIT_ROOT/configs/ranger/rifle.conf"     "$HOME/.config/ranger/rifle.conf"
  install_config "$KIT_ROOT/configs/ranger/scope.sh"       "$HOME/.config/ranger/scope.sh"
  chmod +x "$HOME/.config/ranger/scope.sh"
fi
install_config "$KIT_ROOT/configs/fastfetch/config.jsonc"  "$HOME/.config/fastfetch/config.jsonc"
install_config "$KIT_ROOT/configs/htop/htoprc"             "$HOME/.config/htop/htoprc"
install_config "$KIT_ROOT/configs/termux/termux.properties" "$HOME/.termux/termux.properties"
case "$LANGS_CHOICE" in both|node)
  install_config "$KIT_ROOT/configs/npmrc"                 "$HOME/.npmrc" ;;
esac
if [ "$WITH_OPENCODE" = "1" ]; then
  install_config "$KIT_ROOT/configs/opencode/cli.json"     "$HOME/.config/opencode/cli.json"
  install_config "$KIT_ROOT/configs/opencode/plugins/sidebar-extras/tui.tsx" "$HOME/.config/opencode/plugins/sidebar-extras/tui.tsx"
  for k in "$HOME"/.config/opencode/*.key; do
    [ -e "$k" ] && chmod 600 "$k"
  done
fi

# Serviços opcionais: arquivo gerado, fácil de desligar apagando ele.
SERVICES_FISH="$HOME/.config/fish/conf.d/pocketdev-services.fish"
SERVICES_ZSH="$HOME/.config/pocketdev/services.zsh"
if [ "$WITH_SERVICES" = "1" ] && [ "$SHELL_CHOICE" = "fish" ]; then
  mkdir -p "$(dirname "$SERVICES_FISH")"
  cat > "$SERVICES_FISH" <<'EOF'
# PocketDev services — gerado pelo install.sh (--with-services).
# Desligar: apague este arquivo e rode termux-wake-unlock.
if status is-interactive
    if type -q sshd
        pgrep -x sshd >/dev/null; or sshd
    end
    if type -q termux-wake-lock
        termux-wake-lock
    end
end
EOF
  rm -f "$SERVICES_ZSH"
  echo "serviços: sshd + wake-lock ao abrir o fish"
elif [ "$WITH_SERVICES" = "1" ]; then
  mkdir -p "$(dirname "$SERVICES_ZSH")"
  cat > "$SERVICES_ZSH" <<'EOF'
# PocketDev services — gerado pelo install.sh (--with-services).
# Desligar: apague este arquivo e rode termux-wake-unlock.
if command -v sshd >/dev/null 2>&1; then
  pgrep -x sshd >/dev/null 2>&1 || sshd
fi
if command -v termux-wake-lock >/dev/null 2>&1; then
  termux-wake-lock
fi
EOF
  rm -f "$SERVICES_FISH"
  echo "serviços: sshd + wake-lock ao abrir o zsh"
else
  for _f in "$SERVICES_FISH" "$SERVICES_ZSH"; do
    if [ -f "$_f" ] && grep -q "PocketDev services" "$_f"; then
      rm -f "$_f"
      echo "serviços: desligados (arquivo removido; rode termux-wake-unlock se preciso)"
    fi
  done
fi

echo "Rode termux-reload-settings pra aplicar o termux.properties (teclas extras)."

# Scripts do kit em ~/bin
mkdir -p "$HOME/bin"
cp "$KIT_ROOT/pocketdev.sh" "$HOME/bin/pocketdev"
cp "$SCRIPT_DIR/doctor.sh"  "$HOME/bin/pocketdev-doctor"
cp "$SCRIPT_DIR/session.sh" "$HOME/bin/pocketdev-session"
cp "$SCRIPT_DIR/restore.sh" "$HOME/bin/pocketdev-restore"
cp "$SCRIPT_DIR/uninstall.sh" "$HOME/bin/pocketdev-uninstall"
chmod +x "$HOME/bin/pocketdev" "$HOME/bin/pocketdev-doctor" "$HOME/bin/pocketdev-session" "$HOME/bin/pocketdev-restore" "$HOME/bin/pocketdev-uninstall"
echo "scripts: ~/bin/pocketdev (menu central) + doctor/session/restore/uninstall"
mkdir -p "$HOME/.config/pocketdev"
printf '%s\n' "$PROFILE" > "$HOME/.config/pocketdev/profile"
# Onde o kit mora: o menu central usa pra achar o install.sh.
printf '%s\n' "$KIT_ROOT" > "$HOME/.config/pocketdev/kit-dir"
# Escolhas da pessoa: Doctor, sessão e shell leem daqui.
{
  printf 'shell=%s\n' "$SHELL_CHOICE"
  printf 'files=%s\n' "$FILES_CHOICE"
  printf 'editor=%s\n' "$EDITOR_CHOICE"
  printf 'langs=%s\n' "$LANGS_CHOICE"
} > "$HOME/.config/pocketdev/choices"

if [ "$PROFILE" = "full" ] || [ "$PROFILE" = "ai" ]; then
  if command -v git >/dev/null 2>&1; then
    # Só comportamento: nome/e-mail existentes ficam.
    git config --global init.defaultBranch main
    git config --global pull.rebase true
    git config --global fetch.prune true
    git config --global push.autoSetupRemote true
    git config --global core.editor "$EDITOR_CHOICE"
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
    "$HOME/bin/gitea-setup" || echo "Aviso: gitea-setup falhou; rode ~/bin/gitea-setup na mão."
  else
    echo "Scripts do Gitea instalados; rode ~/bin/gitea-setup depois de: pkg install gitea"
  fi
fi

if [ "$SET_SHELL" = "1" ]; then
  if command -v chsh >/dev/null 2>&1 && command -v "$SHELL_CHOICE" >/dev/null 2>&1; then
    chsh -s "$SHELL_CHOICE" && echo "Shell padrão definido: $SHELL_CHOICE (abra uma sessão nova do Termux)."
  else
    echo "Não consegui definir o $SHELL_CHOICE como shell padrão (chsh ou $SHELL_CHOICE faltando)."
  fi
fi

echo ""
[ "$BACKED_UP" = "1" ] && echo "Suas configs antigas foram salvas em: $BACKUP_DIR"
[ "$BACKED_UP" = "1" ] && echo "Pra voltar: ~/bin/pocketdev-restore --yes"
if [ -n "$FAILED" ]; then
  echo "Alguns pacotes falharam:$FAILED"
  echo "O kit funciona sem eles; tente depois: pkg install$FAILED"
fi
echo ""
echo "Pronto. Próximos passos:"
echo "  1. Feche e abra o Termux (o $SHELL_CHOICE abre a sessão tmux com fastfetch)"
echo "  2. Rode: pd   (menu central — sessão, Doctor, restore, tudo num lugar)"
echo "  3. Confira a nota do setup: doctor"
echo "  4. Opcional: gh auth login (GitHub CLI, pra clonar/criar repos do celular)"
if [ "$EDITOR_CHOICE" = "nvim" ]; then
  echo "  5. A primeira abertura do Neovim baixa os plugins (precisa de internet, uma vez)"
fi
