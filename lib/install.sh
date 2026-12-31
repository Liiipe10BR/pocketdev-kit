#!/bin/sh
# PocketDev Kit installer v0.6.5 — dev environment for Android/Termux.
# Safe by default: without --yes it only shows the plan (dry-run).
# Existing configs get a backup before anything changes.
# Seguro por padrão: sem --yes só mostra o plano (dry-run).
#
# Language / Idioma: English or Português. The central menu asks on
# first open and saves it in ~/.config/pocketdev/language; this
# installer follows it. --lang en|pt picks for this run (and is
# saved on a real install). POCKETDEV_LANG=en|pt also works.
#
# Usage / Uso:
#   sh pocketdev.sh                 # central menu (recommended)
#   sh lib/install.sh               # menu: profile -> recommended or customize
#   sh lib/install.sh --yes --profile raiz|vibe|ambos
#   sh lib/install.sh --yes --profile full|ai|essential   # technical profiles
#   Customize by flag (no menu):
#     --shell fish|zsh  --files ranger|yazi|both|none
#     --editor nvim|vim --langs both|python|node|none
#     --session full|lean|noai|code   # tmux windows preset
#     --lang en|pt      # interface language
#     --set-shell       # make the chosen shell the Termux default
#   Extras: --with-gitea (local Gitea) --with-services (sshd + wake-lock)
#           --with-yazi (legacy: adds yazi next to ranger)
#           --configs-only (configs only, no pkg) --with-opencode
#
# Choices live in ~/.config/pocketdev/choices and the Doctor and the
# tmux session respect them: whoever picked zsh/yazi/vim is not
# scored on fish/ranger/Neovim.

set -u
VERSION="0.6.5"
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
SESSION_CHOICE=""
LANG_FLAG=""

# --- language / idioma ---------------------------------------------------------
# t "English text" "Texto em português" -> prints the chosen one.
# Detection: --lang > POCKETDEV_LANG > ~/.config/pocketdev/language
# (saved by the menu) > $LANG > English. An interactive install with
# no saved language asks once, before the profile menu.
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
    --session) shift; SESSION_CHOICE="${1:-}" ;;
    --session=*) SESSION_CHOICE="${1#--session=}" ;;
    --lang|--language) shift; LANG_FLAG="${1:-}" ;;
    --lang=*|--language=*) LANG_FLAG="${1#*=}" ;;
    -h|--help) sed -n '2,35p' "$0"; exit 0 ;;
    *)
      echo "$(t "Unknown option" "Opção desconhecida"): $1" >&2
      echo "$(t "Try" "Tente"): sh lib/install.sh --help" >&2
      exit 2
      ;;
  esac
  shift
done

if [ -n "$LANG_FLAG" ]; then
  UI_LANG=$(normalize_lang "$LANG_FLAG") || {
    echo "Unknown language / Idioma desconhecido: $LANG_FLAG (use en or pt)" >&2
    exit 2
  }
fi
export POCKETDEV_LANG="$UI_LANG"

# Choices from the previous install (atualizar mantém o que a pessoa
# já escolheu; recomendado numa atualização não desfaz nada).
CUR_SHELL=""; CUR_FILES=""; CUR_EDITOR=""; CUR_LANGS=""; CUR_SESSION=""; CUR_EXTRA_W=""; CUR_EXTRA_C=""; HAD_CHOICES=0
if [ -r "$HOME/.config/pocketdev/choices" ]; then
  HAD_CHOICES=1
  while IFS='=' read -r _k _v; do
    case "$_k" in
      shell) CUR_SHELL="$_v" ;;
      files) CUR_FILES="$_v" ;;
      editor) CUR_EDITOR="$_v" ;;
      langs) CUR_LANGS="$_v" ;;
      session) CUR_SESSION="$_v" ;;
      extra_window) CUR_EXTRA_W="$_v" ;;
      extra_command) CUR_EXTRA_C="$_v" ;;
    esac
  done < "$HOME/.config/pocketdev/choices"
fi
[ -z "$WITH_GITEA" ] && { [ -e "$HOME/bin/gitea-start" ] && WITH_GITEA=1 || WITH_GITEA=0; }
[ -z "$WITH_SERVICES" ] && { { [ -f "$HOME/.config/fish/conf.d/pocketdev-services.fish" ] || [ -f "$HOME/.config/pocketdev/services.zsh" ]; } && WITH_SERVICES=1 || WITH_SERVICES=0; }

# Defaults (Recommended): the setup tested on the weak phone.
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
  if [ -z "$SESSION_CHOICE" ]; then
    if [ -n "$CUR_SESSION" ]; then SESSION_CHOICE="$CUR_SESSION"
    elif [ "$HAD_CHOICES" = "1" ]; then
      # Updating an install from before presets: keep the classic
      # five windows. Nobody's session changes behind their back;
      # Customize is where a preset gets picked.
      SESSION_CHOICE="full"
    else
      # Fresh install: the preset that matches the profile.
      case "$PROFILE" in
        raiz|full) SESSION_CHOICE="noai" ;;
        vibe|essential) SESSION_CHOICE="lean" ;;
        *) SESSION_CHOICE="full" ;;
      esac
    fi
  fi
}

ask_yes_no() { # question default(s|n) -> 0 if yes; accepts s/y in both languages
  printf "%s " "$1"
  read -r _a || _a=""
  [ -z "$_a" ] && _a="$2"
  case "$_a" in s|S|sim|SIM|y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

# --- interactive menu ---------------------------------------------------------
if [ -z "$PROFILE" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; }; then
  INTERACTIVE=1
  # No saved language yet and nobody picked one for this run: ask
  # first, save it, and the whole install speaks it. (The central
  # menu normally asks before we get here.)
  if [ -z "$LANG_FLAG" ] && [ ! -r "$HOME/.config/pocketdev/language" ]; then
    # Updating from v0.5.x (profile already saved, menu was
    # Portuguese-only): Enter keeps Portuguese, same as the menu.
    if [ -r "$HOME/.config/pocketdev/profile" ]; then _d=2
    elif [ "$UI_LANG" = "pt-BR" ]; then _d=2; else _d=1; fi
    hdr "  Choose your language / Escolha seu idioma:"
    echo ""
    opt 1 "English"
    opt 2 "Português (Brasil)"
    echo ""
    printf "  %s[1/2]%s (Enter = %s): " "$C_BOLD" "$C_OFF" "$_d"
    read -r _pick || _pick=""
    [ -z "$_pick" ] && _pick="$_d"
    case "$_pick" in
      1|en|EN) UI_LANG="en" ;;
      2|pt|PT) UI_LANG="pt-BR" ;;
      *) echo "${C_RED}Invalid option / Opção inválida: $_pick${C_OFF}" >&2; exit 2 ;;
    esac
    mkdir -p "$HOME/.config/pocketdev"
    printf '%s\n' "$UI_LANG" > "$HOME/.config/pocketdev/language"
    export POCKETDEV_LANG="$UI_LANG"
    echo ""
  fi
  hdr "PocketDev Kit v$VERSION — $(t "how do you code?" "como você programa?")"
  echo ""
  opt 1 "Dev + AI   — $(t "everything: editor, terminal, tools and the OpenCode agent (64-bit only)" "tudo: editor, terminal, ferramentas e o agente OpenCode (só 64-bit)")"
  opt 2 "$(t "Root Dev" "Dev raiz")   — $(t "editor, terminal and tools, no AI" "editor, terminal e ferramentas, sem IA")"
  opt 3 "Vibe code  — $(t "OpenCode as the agent (64-bit only), lean kit" "OpenCode como agente (só 64-bit), kit enxuto")"
  echo ""
  printf "%s%s [1/2/3]%s (Enter = 1): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF"
  read -r CHOICE || CHOICE=""
  case "$CHOICE" in
    1|"") PROFILE="ambos" ;;
    2) PROFILE="raiz" ;;
    3) PROFILE="vibe" ;;
    *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $CHOICE${C_OFF}" >&2; exit 2 ;;
  esac
  apply_defaults

  echo ""
  hdr "$(t "How do you want to install?" "Como você quer instalar?")"
  opt 1 "$(t "Recommended" "Recomendado") — $SHELL_CHOICE, $EDITOR_CHOICE, $FILES_CHOICE, $(t "all set" "tudo pronto")"
  opt 2 "$(t "Customize" "Personalizar") — $(t "pick shell, files, editor, session and languages" "escolher shell, arquivos, editor, sessão e linguagens")"
  printf "%s%s [1/2]%s (Enter = 1): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF"
  read -r MODE || MODE=""
  case "$MODE" in
    1|"") SET_SHELL=1 ;;
    2)
      echo ""
      case "$SHELL_CHOICE" in fish) _d=1 ;; *) _d=2 ;; esac
      hdr "$(t "Shell (the face of the terminal):" "Shell (a cara do terminal):")"
      opt 1 "fish — $(t "suggestions as you type, ready shortcuts (recommended)" "sugestões enquanto digita, atalhos prontos (recomendado)")"
      opt 2 "zsh  — $(t "lighter and faster, same shortcuts, no plugins" "mais leve e rápido, mesmos atalhos, sem plugins")"
      printf "%s%s [1/2]%s (Enter = %s): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF" "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) SHELL_CHOICE="fish" ;; 2) SHELL_CHOICE="zsh" ;; *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $_c${C_OFF}" >&2; exit 2 ;; esac

      case "$FILES_CHOICE" in ranger) _d=1 ;; yazi) _d=2 ;; both) _d=3 ;; *) _d=4 ;; esac
      echo ""
      hdr "$(t "File manager:" "Gerenciador de arquivos:")"
      opt 1 "ranger — $(t "classic, config ready (recommended)" "clássico, config pronta (recomendado)")"
      opt 2 "yazi   — $(t "modern and fast, config ready (pulls heavy dependencies)" "moderno e rápido, config pronta (puxa dependências pesadas)")"
      opt 3 "$(t "both" "os dois")"
      opt 4 "$(t "none" "nenhum")"
      printf "%s%s [1-4]%s (Enter = %s): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF" "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) FILES_CHOICE="ranger" ;; 2) FILES_CHOICE="yazi" ;; 3) FILES_CHOICE="both" ;; 4) FILES_CHOICE="none" ;; *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $_c${C_OFF}" >&2; exit 2 ;; esac

      case "$EDITOR_CHOICE" in nvim) _d=1 ;; *) _d=2 ;; esac
      echo ""
      hdr "Editor:"
      opt 1 "Neovim — $(t "plugins, explorer, search (recommended)" "plugins, explorador, busca (recomendado)")"
      opt 2 "Vim    — $(t "much lighter, no plugins" "bem mais leve, sem plugins")"
      printf "%s%s [1/2]%s (Enter = %s): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF" "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) EDITOR_CHOICE="nvim" ;; 2) EDITOR_CHOICE="vim" ;; *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $_c${C_OFF}" >&2; exit 2 ;; esac

      case "$SESSION_CHOICE" in full) _d=1 ;; lean) _d=2 ;; noai) _d=3 ;; *) _d=4 ;; esac
      echo ""
      hdr "$(t "tmux session (the dev windows):" "Sessão tmux (as janelas do dev):")"
      opt 1 "$(t "full" "completa")  — agent | editor | files | dev | git"
      opt 2 "$(t "lean" "enxuta")    — agent | editor | dev"
      opt 3 "$(t "no AI" "sem IA")    — editor | files | dev | git"
      opt 4 "$(t "code only" "só código") — editor | dev"
      echo "  $(t "(applies to the next new session; a running one is left alone)" "(vale pra próxima sessão nova; a que está rodando fica como está)")"
      printf "%s%s [1-4]%s (Enter = %s): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF" "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) SESSION_CHOICE="full" ;; 2) SESSION_CHOICE="lean" ;; 3) SESSION_CHOICE="noai" ;; 4) SESSION_CHOICE="code" ;; *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $_c${C_OFF}" >&2; exit 2 ;; esac

      case "$LANGS_CHOICE" in both) _d=1 ;; python) _d=2 ;; node) _d=3 ;; *) _d=4 ;; esac
      echo ""
      hdr "$(t "Languages:" "Linguagens:")"
      opt 1 "Python + Node"
      opt 2 "$(t "Python only" "só Python")"
      opt 3 "$(t "Node only" "só Node")"
      opt 4 "$(t "none" "nenhuma")"
      printf "%s%s [1-4]%s (Enter = %s): " "$C_BOLD" "$(t "Choose" "Escolha")" "$C_OFF" "$_d"; read -r _c || _c=""
      [ -z "$_c" ] && _c="$_d"
      case "$_c" in 1) LANGS_CHOICE="both" ;; 2) LANGS_CHOICE="python" ;; 3) LANGS_CHOICE="node" ;; 4) LANGS_CHOICE="none" ;; *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $_c${C_OFF}" >&2; exit 2 ;; esac

      echo ""
      if ask_yes_no "$(t "Add local Gitea (your Git server on 127.0.0.1)? [y/N]:" "Adicionar Gitea local (seu servidor Git em 127.0.0.1)? [s/N]:")" n; then WITH_GITEA=1; else WITH_GITEA=0; fi
      if ask_yes_no "$(t "Start sshd + wake-lock when the shell opens? (uses battery; use an SSH key) [y/N]:" "Ligar sshd + wake-lock ao abrir o shell? (gasta bateria; use chave SSH) [s/N]:")" n; then WITH_SERVICES=1; else WITH_SERVICES=0; fi
      if ask_yes_no "$(t "Make $SHELL_CHOICE the Termux default shell? (recommended, enables the shortcuts) [Y/n]:" "Definir o $SHELL_CHOICE como shell padrão do Termux? (recomendado, liga os atalhos) [S/n]:")" s; then SET_SHELL=1; else SET_SHELL=0; fi
      ;;
    *) echo "${C_RED}$(t "Invalid option" "Opção inválida"): $MODE${C_OFF}" >&2; exit 2 ;;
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
    echo "$(t "Invalid profile" "Perfil inválido"): $PROFILE ($(t "use" "use") raiz, vibe, ambos, essential, full $(t "or" "ou") ai)" >&2
    exit 2
    ;;
esac
[ "$PROFILE" = "ai" ] && WITH_OPENCODE=1
case "$SHELL_CHOICE" in fish|zsh) ;; *) echo "$(t "Invalid shell" "Shell inválido"): $SHELL_CHOICE (fish $(t "or" "ou") zsh)" >&2; exit 2 ;; esac
case "$FILES_CHOICE" in ranger|yazi|both|none) ;; *) echo "$(t "Invalid files" "Arquivos inválido"): $FILES_CHOICE (ranger, yazi, both $(t "or" "ou") none)" >&2; exit 2 ;; esac
case "$EDITOR_CHOICE" in nvim|vim) ;; *) echo "$(t "Invalid editor" "Editor inválido"): $EDITOR_CHOICE (nvim $(t "or" "ou") vim)" >&2; exit 2 ;; esac
case "$LANGS_CHOICE" in both|python|node|none) ;; *) echo "$(t "Invalid languages" "Linguagens inválido"): $LANGS_CHOICE (both, python, node $(t "or" "ou") none)" >&2; exit 2 ;; esac
case "$SESSION_CHOICE" in full|lean|noai|code) ;; *) echo "$(t "Invalid session" "Sessão inválida"): $SESSION_CHOICE (full, lean, noai $(t "or" "ou") code)" >&2; exit 2 ;; esac

case "$PROFILE" in
  ai) PROFILE_NAME="Dev + AI" ;;
  full) PROFILE_NAME="$(t "Root Dev" "Dev raiz")" ;;
  *) PROFILE_NAME="Vibe code" ;;
esac

# --- packages following the choices -------------------------------------------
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
  python) LANGS_NAME=$(t "Python only" "só Python") ;;
  node) LANGS_NAME=$(t "Node only" "só Node") ;;
  none) LANGS_NAME=$(t "none" "nenhuma") ;;
esac
case "$FILES_CHOICE" in
  both) FILES_NAME="ranger + yazi" ;;
  none) FILES_NAME=$(t "none" "nenhum") ;;
  *) FILES_NAME="$FILES_CHOICE" ;;
esac

echo ""
hdr "PocketDev Kit v$VERSION — $(t "profile" "perfil"): $PROFILE_NAME"
case "$SESSION_CHOICE" in
  lean) SESSION_NAME="$(t "lean" "enxuta") (agent | editor | dev)" ;;
  noai) SESSION_NAME="$(t "no AI" "sem IA") (editor | files | dev | git)" ;;
  code) SESSION_NAME="$(t "code only" "só código") (editor | dev)" ;;
  *) SESSION_NAME="$(t "full" "completa") (agent | editor | files | dev | git)" ;;
esac

echo "Shell: $SHELL_CHOICE$([ "$SET_SHELL" = "1" ] && echo " $(t "(becomes the Termux default)" "(vira o padrão do Termux)")") · $(t "Files" "Arquivos"): $FILES_NAME · Editor: $EDITOR_CHOICE · $(t "Languages" "Linguagens"): $LANGS_NAME"
echo "$(t "Session" "Sessão"): $SESSION_NAME"
echo "${C_DIM}$(t "Packages" "Pacotes"): $PKGS${C_OFF}"
[ "$WITH_OPENCODE" = "1" ] && echo "$(t "Plus: OpenCode via the Hope2333/opencode-termux installer (64-bit only)" "Mais: OpenCode via instalador do Hope2333/opencode-termux (só 64-bit)")"
echo "Configs: $SHELL_CHOICE, tmux (usr/etc), $EDITOR_CHOICE$([ "$FILES_CHOICE" != "none" ] && echo ", $FILES_NAME"), fastfetch, htop, termux.properties, motd ($(t "only" "só") \"Welcome to Termux!\") ($(t "with backup" "com backup"))"
[ "$WITH_GITEA" = "1" ] && echo "$(t "Plus: local-only Gitea (127.0.0.1:3000, registration closed)" "Mais: Gitea só local (127.0.0.1:3000, registro fechado)")"
[ "$WITH_SERVICES" = "1" ] && echo "$(t "Plus: sshd + wake-lock when the shell opens (uses battery; SSH key recommended)" "Mais: sshd + wake-lock ao abrir o shell (gasta bateria; chave SSH recomendada)")"
echo ""

# One confirmation, after the summary (interactive menu).
if [ "$YES" != "1" ] && [ "$DRY_RUN" != "1" ] && { [ "$MENU" = "1" ] || [ -t 0 ]; } && [ "$INTERACTIVE" = "1" ]; then
  if ask_yes_no "$(t "Install now? [Y/n] (n = just show the plan):" "Instalar agora? [S/n] (n = só mostra o plano):")" s; then YES=1; fi
  echo ""
fi

if [ "$YES" != "1" ]; then
  echo "${C_YELLOW}$(t "Dry-run: nothing was installed or changed." "Dry-run: nada foi instalado nem alterado.")${C_OFF}"
  echo "$(t "To install" "Pra instalar"): sh lib/install.sh --yes --profile $PROFILE --shell $SHELL_CHOICE --files $FILES_CHOICE --editor $EDITOR_CHOICE --langs $LANGS_CHOICE --session $SESSION_CHOICE --lang $UI_LANG"
  exit 0
fi

# --- loading line --------------------------------------------------------------
# apt and the OpenCode script print walls of diagnostics that look
# like errors to a first-time user. So they run with output in a
# log file and the installer shows one live line instead: spinner,
# percentage, current package, MB downloaded, elapsed time. The MB
# come from apt's own numbers in the log — nothing on screen is
# invented. POCKETDEV_VERBOSE=1 shows the raw output; on failure
# the end of the log is printed either way.
apt_progress() {
  # $1 = log file. Prints "stage_pct downloaded_kb total_kb".
  awk '
    function kb(n, u) { if (u == "GB") return n * 1048576; if (u == "MB") return n * 1024; return n }
    /termux-info|architecture:/ { if (pct < 10) pct = 10 }
    /^(Get|Hit|Ign):/ { if (pct < 25) pct = 25 }
    /Reading package lists/ { if (pct < 35) pct = 35 }
    /Need to get/ { if (pct < 45) pct = 45; total += kb($4, $5) }
    /^Get:.*\[/ { if (pct < 55) pct = 55 }
    /^Fetched/ { if (pct < 65) pct = 65; down += kb($2, $3) }
    /Unpacking/ { if (pct < 80) pct = 80 }
    /Setting up/ { if (pct < 90) pct = 90 }
    END { printf "%d %d %d", pct + 0, down + 0, total + 0 }
  ' "$1" 2>/dev/null
}
fmt_mb() {
  # $1 = kB -> "38 MB" / "1.2 GB" / "716 kB"
  awk -v kb="$1" 'BEGIN {
    if (kb >= 1048576) printf "%.1f GB", kb / 1048576
    else if (kb >= 1024) printf "%.0f MB", kb / 1024
    else printf "%d kB", kb
  }'
}
fmt_elapsed() {
  # $1 = seconds -> "32s" / "1m12s"
  if [ "$1" -ge 60 ]; then printf '%dm%02ds' $(( $1 / 60 )) $(( $1 % 60 ))
  else printf '%ds' "$1"; fi
}
spin_char() {
  case $(( $1 % 4 )) in
    0) printf '%s' '-' ;; 1) printf '%s' '\' ;; 2) printf '%s' '|' ;; *) printf '%s' '/' ;;
  esac
}

# --- packages -----------------------------------------------------------------
FAILED=""
if [ "$CONFIGS_ONLY" != "1" ]; then
  if ! command -v pkg >/dev/null 2>&1; then
    echo "$(t "pkg not found — this installer is for Termux on Android." "pkg não encontrado — este instalador é pro Termux no Android.")" >&2
    echo "$(t "Use --configs-only to copy just the configs." "Use --configs-only pra copiar só as configs.")" >&2
    exit 1
  fi
  echo "$(t "Updating package lists..." "Atualizando listas de pacotes...")"
  if ! pkg update -y; then
    # A dead mirror is the #1 first-install error. Instead of
    # pushing on and failing package by package, offer the mirror
    # switch right there: Mirror group -> All mirrors tests the
    # mirrors and picks one that answers.
    echo ""
    echo "$(t "pkg update failed — the Termux mirror is probably" "O pkg update falhou — provavelmente o mirror do Termux")"
    echo "$(t "down or slow on your network. There is a fix:" "está fora do ar ou lento na sua rede. Tem conserto:")"
    echo ""
    echo "  termux-change-repo"
    echo "  -> $(t "choose" "escolha") \"Mirror group\" ($(t "arrows + space, then Enter" "setas + espaço, depois Enter"))"
    echo "  -> $(t "choose" "escolha") \"All mirrors\" $(t "and confirm" "e confirme")"
    echo ""
    if [ -t 0 ] && command -v termux-change-repo >/dev/null 2>&1; then
      if ask_yes_no "$(t "Open termux-change-repo now? [Y/n]:" "Quer abrir o termux-change-repo agora? [S/n]:")" s; then
        termux-change-repo || true
        echo "$(t "Trying pkg update again..." "Tentando o pkg update de novo...")"
      fi
    fi
    if ! pkg update -y; then
      echo "" >&2
      echo "$(t "pkg update keeps failing. Nothing was installed yet." "O pkg update continua falhando. Nada foi instalado ainda.")" >&2
      echo "$(t "Check your internet, run termux-change-repo (Mirror group" "Confira sua internet, rode termux-change-repo (Mirror group")" >&2
      echo "$(t "-> All mirrors), then pkg update && pkg upgrade, and run the" "-> All mirrors), depois pkg update && pkg upgrade, e rode o")" >&2
      echo "$(t "installer again:" "instalador de novo:")" >&2
      echo "  sh pocketdev.sh" >&2
      exit 1
    fi
  fi
  # Manifest: records which packages the kit installed (the ones
  # already there do NOT go in — the uninstaller only removes what
  # the kit brought).
  MANIFEST_DIR="$HOME/.config/pocketdev"
  MANIFEST="$MANIFEST_DIR/installed-packages"
  mkdir -p "$MANIFEST_DIR"
  touch "$MANIFEST"
  # One live line for the whole package stage, naming the package
  # being installed right now: spinner, real percentage (current
  # package / total), MB downloaded, elapsed time.
  PKG_LOG="$HOME/.cache/pocketdev/packages-install.log"
  mkdir -p "$(dirname "$PKG_LOG")"
  : > "$PKG_LOG"
  pkg_total=0; for p in $PKGS; do pkg_total=$(( pkg_total + 1 )); done
  pkg_done=0; pkg_frame=0; pkg_start=$(date +%s)
  for p in $PKGS; do
    pkg_done=$(( pkg_done + 1 ))
    if dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed"; then
      echo "${C_DIM}$(t "Already installed, keeping yours" "Já instalado, mantendo o seu"): $p ($pkg_done/$pkg_total)${C_OFF}"
      continue
    fi
    if [ "${POCKETDEV_VERBOSE:-}" = "1" ]; then
      echo "${C_GREEN}▸${C_OFF} $(t "Installing" "Instalando") ${C_BOLD}$p${C_OFF} ($pkg_done/$pkg_total)..."
      if pkg install -y "$p"; then
        grep -qx "$p" "$MANIFEST" || echo "$p" >> "$MANIFEST"
      else
        FAILED="$FAILED $p"
        echo "  ${C_RED}$(t "skipped (failed)" "pulado (falhou)"): $p${C_OFF}"
      fi
      continue
    fi
    echo "=== $p ===" >> "$PKG_LOG"
    pkg install -y "$p" >> "$PKG_LOG" 2>&1 &
    pkg_pid=$!
    trap 'kill "$pkg_pid" 2>/dev/null; exit 130' INT TERM
    while kill -0 "$pkg_pid" 2>/dev/null; do
      pkg_elapsed=$(( $(date +%s) - pkg_start ))
      set -- $(apt_progress "$PKG_LOG")
      pkg_down=${2:-0}
      pkg_pct=$(( (pkg_done - 1) * 100 / pkg_total ))
      pkg_line="$(t "Installing packages" "Instalando pacotes")... $(spin_char "$pkg_frame") $pkg_pct% · $p ($pkg_done/$pkg_total)"
      pkg_frame=$(( pkg_frame + 1 ))
      [ "$pkg_down" -gt 0 ] && pkg_line="$pkg_line · $(fmt_mb "$pkg_down") $(t "downloaded" "baixados")"
      pkg_line="$pkg_line · $(fmt_elapsed "$pkg_elapsed")"
      if [ -t 1 ]; then
        printf '\r\033[K%s' "$pkg_line"
      elif [ $(( pkg_elapsed % 15 )) -eq 0 ]; then
        printf '%s\n' "$pkg_line"
      fi
      sleep 1
    done
    wait "$pkg_pid"; pkg_status=$?
    trap - INT TERM
    [ -t 1 ] && printf '\r\033[K'
    if [ "$pkg_status" -eq 0 ]; then
      grep -qx "$p" "$MANIFEST" || echo "$p" >> "$MANIFEST"
      echo "${C_GREEN}✓${C_OFF} $p ($pkg_done/$pkg_total)"
    else
      FAILED="$FAILED $p"
      echo "${C_RED}✗${C_OFF} $p ($pkg_done/$pkg_total) — $(t "skipped (failed), see" "pulado (falhou), veja") $PKG_LOG"
    fi
  done
  pkg_elapsed=$(( $(date +%s) - pkg_start ))
  set -- $(apt_progress "$PKG_LOG")
  pkg_down=${2:-0}
  pkg_line="${C_GREEN}✓${C_OFF} $(t "Packages done" "Pacotes prontos") · 100%"
  [ "$pkg_down" -gt 0 ] && pkg_line="$pkg_line · $(fmt_mb "$pkg_down") $(t "downloaded" "baixados")"
  echo "$pkg_line · $(fmt_elapsed "$pkg_elapsed")"
fi

# --- OpenCode (explicit opt-in) -----------------------------------------------
# Same loading line as the packages, but the percentage is by
# stage: their script reports no real progress, so the installer
# reads the log and advances as each phase appears.
install_opencode() {
  oc_log="$HOME/.cache/pocketdev/opencode-install.log"
  oc_script="${TMPDIR:-/tmp}/pocketdev-opencode-install.sh"
  mkdir -p "$(dirname "$oc_log")"
  : > "$oc_log"
  echo ""
  hdr "$(t "Installing OpenCode" "Instalando o OpenCode")"
  echo "${C_DIM}$(t "From Hope2333/opencode-termux (their official script):" "Do Hope2333/opencode-termux (script oficial deles):") https://github.com/Hope2333/opencode-termux${C_OFF}"
  if [ "${POCKETDEV_VERBOSE:-}" = "1" ]; then
    curl -fsSL https://hope2333.github.io/repo/install.sh -o "$oc_script" \
      && sh "$oc_script" --install opencode
    return $?
  fi
  ( curl -fsSL https://hope2333.github.io/repo/install.sh -o "$oc_script" \
      && sh "$oc_script" --install opencode ) >> "$oc_log" 2>&1 &
  oc_pid=$!
  trap 'kill "$oc_pid" 2>/dev/null; exit 130' INT TERM
  oc_start=$(date +%s)
  oc_frame=0
  while kill -0 "$oc_pid" 2>/dev/null; do
    oc_elapsed=$(( $(date +%s) - oc_start ))
    set -- $(apt_progress "$oc_log")
    oc_pct=${1:-5}; [ "$oc_pct" -lt 5 ] && oc_pct=5
    oc_down=${2:-0}; oc_total=${3:-0}
    oc_spin=$(spin_char "$oc_frame")
    oc_frame=$(( oc_frame + 1 ))
    oc_line="$(t "Installing OpenCode" "Instalando o OpenCode")... $oc_spin $oc_pct%"
    if [ "$oc_down" -gt 0 ]; then
      if [ "$oc_total" -gt "$oc_down" ]; then
        oc_line="$oc_line · $(fmt_mb "$oc_down") $(t "of" "de") $(fmt_mb "$oc_total")"
      else
        oc_line="$oc_line · $(fmt_mb "$oc_down") $(t "downloaded" "baixados")"
      fi
    fi
    oc_line="$oc_line · $(fmt_elapsed "$oc_elapsed")"
    if [ -t 1 ]; then
      printf '\r\033[K%s' "$oc_line"
    elif [ $(( oc_elapsed % 15 )) -eq 0 ]; then
      printf '%s\n' "$oc_line"
    fi
    sleep 1
  done
  wait "$oc_pid"; oc_status=$?
  trap - INT TERM
  oc_elapsed=$(( $(date +%s) - oc_start ))
  set -- $(apt_progress "$oc_log")
  oc_down=${2:-0}
  if [ "$oc_status" -eq 0 ]; then
    [ -t 1 ] && printf '\r\033[K'
    oc_line="${C_GREEN}✓${C_OFF} $(t "OpenCode installed" "OpenCode instalado") · 100%"
    [ "$oc_down" -gt 0 ] && oc_line="$oc_line · $(fmt_mb "$oc_down")"
    echo "$oc_line · $(fmt_elapsed "$oc_elapsed")"
    echo "${C_DIM}$(t "Install log" "Log da instalação"): $oc_log${C_OFF}"
  else
    [ -t 1 ] && printf '\r\033[K'
    echo "${C_RED}✗${C_OFF} $(t "The OpenCode install failed" "A instalação do OpenCode falhou") ($(fmt_elapsed "$oc_elapsed"))."
    echo "${C_DIM}$(t "Last lines of the log" "Últimas linhas do log") ($oc_log):${C_OFF}"
    tail -n 20 "$oc_log" | sed 's/^/  /'
    echo "$(t "Manual options" "Opções manuais"): https://github.com/Hope2333/opencode-termux"
  fi
  return "$oc_status"
}
if [ "$WITH_OPENCODE" = "1" ] && [ "$CONFIGS_ONLY" != "1" ]; then
  if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
    echo "$(t "OpenCode already present, skipping." "OpenCode já presente, pulando.")"
  else
    # OpenCode only ships 64-bit builds. On a 32-bit phone (armv7l/
    # armv8l, like an Android 8.1 J7 Prime) installing it can only
    # fail, so say so plainly and keep the rest of the kit instead
    # of dumping the upstream error wall. Caught live 2026-12-26.
    case "$(uname -m)" in
      aarch64|arm64|x86_64|amd64)
        install_opencode || FAILED="$FAILED opencode"
        ;;
      *)
        echo ""
        echo "${C_YELLOW}$(t "OpenCode needs a 64-bit phone" "O OpenCode precisa de um celular 64-bit")${C_OFF} ($(t "this one is" "este é") $(uname -m))."
        echo "$(t "Skipping it — the rest of the kit works fine here." "Pulando ele — o resto do kit funciona normal aqui.")"
        echo "${C_DIM}$(t "Tip: the Root Dev profile is the full kit without the agent." "Dica: o perfil Dev raiz é o kit completo sem o agente.")${C_OFF}"
        ;;
    esac
  fi
fi

# --- configs with backup --------------------------------------------------------
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="$HOME/.pocketdev-backup-$STAMP"
BACKED_UP=0

install_config() {
  src="$1"; dst="$2"
  # Identical to the kit version: no copy, no duplicate backup.
  if [ -e "$dst" ] && cmp -s "$src" "$dst"; then
    echo "${C_DIM}$(t "unchanged" "sem mudança"): $dst${C_OFF}"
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
if [ "$FILES_CHOICE" = "yazi" ] || [ "$FILES_CHOICE" = "both" ]; then
  install_config "$KIT_ROOT/configs/yazi/yazi.toml"        "$HOME/.config/yazi/yazi.toml"
  install_config "$KIT_ROOT/configs/yazi/keymap.toml"      "$HOME/.config/yazi/keymap.toml"
fi
install_config "$KIT_ROOT/configs/fastfetch/config.jsonc"  "$HOME/.config/fastfetch/config.jsonc"
install_config "$KIT_ROOT/configs/htop/htoprc"             "$HOME/.config/htop/htoprc"
install_config "$KIT_ROOT/configs/termux/termux.properties" "$HOME/.termux/termux.properties"
# The stock Termux motd is a wall of text on every new session;
# fastfetch already says hello, so the motd keeps one line.
# The original is backed up like every other config, and
# restore brings it back.
MOTD_DST="${PREFIX:-$HOME/../usr}/etc/motd"
install_config "$KIT_ROOT/configs/termux/motd"             "$MOTD_DST"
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

# Optional services: a generated file, easy to turn off by deleting it.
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
  echo "$(t "services: sshd + wake-lock when fish opens" "serviços: sshd + wake-lock ao abrir o fish")"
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
  echo "$(t "services: sshd + wake-lock when zsh opens" "serviços: sshd + wake-lock ao abrir o zsh")"
else
  for _f in "$SERVICES_FISH" "$SERVICES_ZSH"; do
    if [ -f "$_f" ] && grep -q "PocketDev services" "$_f"; then
      rm -f "$_f"
      echo "$(t "services: off (file removed; run termux-wake-unlock if needed)" "serviços: desligados (arquivo removido; rode termux-wake-unlock se preciso)")"
    fi
  done
fi

echo "$(t "Run termux-reload-settings to apply termux.properties (extra keys)." "Rode termux-reload-settings pra aplicar o termux.properties (teclas extras).")"

# Kit scripts in ~/bin. Installed atomically (write next to it,
# then rename): updating from the menu replaces ~/bin/pocketdev
# while that very menu is still running, and the shell reads a
# script little by little — copying over it in place made the
# running menu trip on the new file ("Syntax error: ;;").
# Renaming swaps the file while the running shell keeps reading
# the old one to the end, untouched.
install_script() {
  _tmp="$2.tmp.$$"
  cp "$1" "$_tmp" && chmod +x "$_tmp" && mv -f "$_tmp" "$2"
}
mkdir -p "$HOME/bin"
install_script "$KIT_ROOT/pocketdev.sh" "$HOME/bin/pocketdev"
install_script "$SCRIPT_DIR/doctor.sh"  "$HOME/bin/pocketdev-doctor"
install_script "$SCRIPT_DIR/session.sh" "$HOME/bin/pocketdev-session"
install_script "$SCRIPT_DIR/restore.sh" "$HOME/bin/pocketdev-restore"
install_script "$SCRIPT_DIR/uninstall.sh" "$HOME/bin/pocketdev-uninstall"
echo "scripts: ~/bin/pocketdev ($(t "central menu" "menu central")) + doctor/session/restore/uninstall"
mkdir -p "$HOME/.config/pocketdev"
printf '%s\n' "$PROFILE" > "$HOME/.config/pocketdev/profile"
# Where the kit lives: the central menu uses it to find install.sh.
printf '%s\n' "$KIT_ROOT" > "$HOME/.config/pocketdev/kit-dir"
# The person's choices: Doctor, session and shell read from here.
# The language too: menu, installer, Doctor, restore and uninstall
# all follow ~/.config/pocketdev/language.
printf '%s\n' "$UI_LANG" > "$HOME/.config/pocketdev/language"
{
  printf 'shell=%s\n' "$SHELL_CHOICE"
  printf 'files=%s\n' "$FILES_CHOICE"
  printf 'editor=%s\n' "$EDITOR_CHOICE"
  printf 'langs=%s\n' "$LANGS_CHOICE"
  printf 'session=%s\n' "$SESSION_CHOICE"
  # Extra window set in the menu survives updates.
  if [ -n "$CUR_EXTRA_W" ]; then
    printf 'extra_window=%s\n' "$CUR_EXTRA_W"
    printf 'extra_command=%s\n' "$CUR_EXTRA_C"
  fi
} > "$HOME/.config/pocketdev/choices"

if [ "$PROFILE" = "full" ] || [ "$PROFILE" = "ai" ]; then
  if command -v git >/dev/null 2>&1; then
    # Behavior only: existing name/e-mail stay.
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
    install_script "$KIT_ROOT/scripts/$f" "$HOME/bin/$f"
  done
  if command -v gitea >/dev/null 2>&1; then
    "$HOME/bin/gitea-setup" || echo "$(t "Warning: gitea-setup failed; run ~/bin/gitea-setup by hand." "Aviso: gitea-setup falhou; rode ~/bin/gitea-setup na mão.")"
  else
    echo "$(t "Gitea scripts installed; run ~/bin/gitea-setup after: pkg install gitea" "Scripts do Gitea instalados; rode ~/bin/gitea-setup depois de: pkg install gitea")"
  fi
fi

if [ "$SET_SHELL" = "1" ]; then
  if command -v chsh >/dev/null 2>&1 && command -v "$SHELL_CHOICE" >/dev/null 2>&1; then
    chsh -s "$SHELL_CHOICE" && echo "$(t "Default shell set" "Shell padrão definido"): $SHELL_CHOICE ($(t "open a new Termux session" "abra uma sessão nova do Termux"))."
  else
    echo "$(t "Could not set $SHELL_CHOICE as the default shell (chsh or $SHELL_CHOICE missing)." "Não consegui definir o $SHELL_CHOICE como shell padrão (chsh ou $SHELL_CHOICE faltando).")"
  fi
fi

echo ""
[ "$BACKED_UP" = "1" ] && echo "$(t "Your old configs were saved to" "Suas configs antigas foram salvas em"): $BACKUP_DIR"
[ "$BACKED_UP" = "1" ] && echo "$(t "To go back" "Pra voltar"): ~/bin/pocketdev-restore --yes"
if [ -n "$FAILED" ]; then
  echo "$(t "Some packages failed" "Alguns pacotes falharam"):$FAILED"
  echo "$(t "The kit works without them; try later" "O kit funciona sem eles; tente depois"): pkg install$FAILED"
fi
echo ""
printf '%s%s%s\n' "$C_GREEN$C_BOLD" "$(t "Done. Next steps:" "Pronto. Próximos passos:")" "$C_OFF"
echo "  1. $(t "Close and reopen Termux ($SHELL_CHOICE opens the tmux session with fastfetch)" "Feche e abra o Termux (o $SHELL_CHOICE abre a sessão tmux com fastfetch)")"
echo "  2. $(t "Run: pd   (central menu — session, Doctor, restore, everything in one place)" "Rode: pd   (menu central — sessão, Doctor, restore, tudo num lugar)")"
echo "  3. $(t "Check your setup score: doctor" "Confira a nota do setup: doctor")"
echo "  4. $(t "Optional: gh auth login (GitHub CLI, to clone/create repos from the phone)" "Opcional: gh auth login (GitHub CLI, pra clonar/criar repos do celular)")"
if [ "$EDITOR_CHOICE" = "nvim" ]; then
  echo "  5. $(t "Neovim's first launch downloads the plugins (needs internet, once)" "A primeira abertura do Neovim baixa os plugins (precisa de internet, uma vez)")"
fi
