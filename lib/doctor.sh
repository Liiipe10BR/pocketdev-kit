#!/bin/sh
# PocketDev Doctor v0.6.5 — read-only diagnostic for the PocketDev Kit
# Language follows ~/.config/pocketdev/language (or --lang en|pt).
# (Termux + tmux + fastfetch + OpenCode + your shell/editor/files choices).
# No network. No secrets. It never prints config contents, tokens, e-mail,
# device model, serial, IP, or file contents. Existence checks only.
# Usage:
#   pocketdev doctor [--profile raiz|vibe|ambos]
#   pocketdev doctor --full     # every check, line by line
#   pocketdev doctor --report   # also writes ./pocketdev-report.txt
# Default is the simple view: score, verdict and only what needs
# attention. Colors on a real terminal, plain in pipes/reports.
# Profile defaults to ~/.config/pocketdev/profile (written by install.sh).
# "raiz" (Dev raiz, no AI) does not penalize a missing OpenCode.

set -u
VERSION="0.6.5"
PROFILE=""
REPORT=0
FULL=0
LANG_FLAG=""

# --- language / idioma ---------------------------------------------------------
# t "English text" "Texto em português" -> prints the chosen one.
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
while [ $# -gt 0 ]; do
  case "$1" in
    --report) REPORT=1 ;;
    --full|--detalhado|--detailed) FULL=1 ;;
    --simple|--simples) FULL=0 ;;
    --profile) shift; PROFILE="${1:-}" ;;
    --profile=*) PROFILE="${1#--profile=}" ;;
    --lang|--language) shift; LANG_FLAG="${1:-}" ;;
    --lang=*|--language=*) LANG_FLAG="${1#*=}" ;;
  esac
  shift
done
if [ -n "$LANG_FLAG" ]; then
  UI_LANG=$(normalize_lang "$LANG_FLAG") || {
    echo "Unknown language / Idioma desconhecido: $LANG_FLAG (use en or pt)" >&2; exit 2; }
fi
if [ -z "$PROFILE" ] && [ -r "$HOME/.config/pocketdev/profile" ]; then
  PROFILE=$(head -n 1 "$HOME/.config/pocketdev/profile")
fi
case "$PROFILE" in
  full) PROFILE="raiz" ;;
  ai) PROFILE="ambos" ;;
  essential) PROFILE="vibe" ;;
esac
# Install choices (Customize): the Doctor only scores what the
# person chose. No choices file (old kit): the profile default rules.
CHOICE_SHELL="fish"; CHOICE_FILES="ranger"; CHOICE_EDITOR="nvim"; CHOICE_SESSION="full"; CHOICE_EXTRA=""
case "$PROFILE" in raiz|ambos) CHOICE_LANGS="both" ;; *) CHOICE_LANGS="none" ;; esac
if [ -r "$HOME/.config/pocketdev/choices" ]; then
  while IFS='=' read -r _k _v; do
    case "$_k" in
      shell) CHOICE_SHELL="$_v" ;;
      files) CHOICE_FILES="$_v" ;;
      editor) CHOICE_EDITOR="$_v" ;;
      langs) CHOICE_LANGS="$_v" ;;
      session) CHOICE_SESSION="$_v" ;;
        extra_window) CHOICE_EXTRA="$_v" ;;
    esac
  done < "$HOME/.config/pocketdev/choices"
fi
SCORE=0
MAX=0
WARNINGS=""
OK_COUNT=0
MISS_LINES=""

# Colors only on a real terminal, never in the report file.
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "$REPORT" != "1" ]; then
  C_CYAN=$(printf '\033[36m'); C_GREEN=$(printf '\033[32m')
  C_RED=$(printf '\033[31m');  C_YELLOW=$(printf '\033[33m')
  C_DIM=$(printf '\033[2m');   C_BOLD=$(printf '\033[1m')
  C_OFF=$(printf '\033[0m')
else
  C_CYAN=""; C_GREEN=""; C_RED=""; C_YELLOW=""; C_DIM=""; C_BOLD=""; C_OFF=""
fi

# Simple view keeps the full run in memory and prints only the
# headline: title, choices, misses, score, verdict, fix list.
SIMPLE=0
[ "$FULL" != "1" ] && [ "$REPORT" != "1" ] && SIMPLE=1

emit() {
  case "$1" in
    "[ok]"*) OK_COUNT=$((OK_COUNT + 1)) ;;
    "[miss]"*|"[warn]"*) MISS_LINES="${MISS_LINES}
$1" ;;
  esac
  if [ "$SIMPLE" = "1" ]; then
    case "$1" in
      "PocketDev Doctor"*|"profile:"*|"perfil:"*|"choices:"*|"escolhas:"*|\
      "== "*"Result"*|"== "*"Resultado"*|"PocketDev score:"*|\
      "Verdict:"*|"Veredito:"*|"Fix list"*|"Lista de correções"*|\
      "- "*|"Tip:"*|"Dica:"*|\
      "Needs attention"*|"Precisa de atenção"*|\
      "All "*"checks passed"*|"Todas as "*"checagens"*|\
      "Every check"*|"Todas as checagens, linha"* ) ;;
      "[miss]"*|"[warn]"*) [ "${SHOW_MISS:-0}" = "1" ] || return 0 ;;
      *) return 0 ;;
    esac
  fi
  case "$1" in
    "[ok]"*)   printf '%s[ok]%s   %s\n' "$C_GREEN" "$C_OFF" "${1#\[ok\]   }" ;;
    "[miss]"*) printf '%s[miss]%s %s\n' "$C_RED$C_BOLD" "$C_OFF" "${1#\[miss\] }" ;;
    "[warn]"*) printf '%s[warn]%s %s\n' "$C_YELLOW$C_BOLD" "$C_OFF" "${1#\[warn\] }" ;;
    "[info]"*) printf '%s%s%s\n' "$C_DIM" "$1" "$C_OFF" ;;
    "== "*)    printf '%s%s%s%s\n' "$C_CYAN" "$C_BOLD" "$1" "$C_OFF" ;;
    "PocketDev Doctor"*) printf '%s%s%s%s\n' "$C_CYAN" "$C_BOLD" "$1" "$C_OFF" ;;
    "PocketDev score:"*)
      _pct=${1#PocketDev score: }; _pct=${_pct%/100}
      if [ "$_pct" -ge 85 ] 2>/dev/null; then _c="$C_GREEN"
      elif [ "$_pct" -ge 60 ] 2>/dev/null; then _c="$C_YELLOW"
      else _c="$C_RED"; fi
      printf '%s%s%s%s\n' "$_c" "$C_BOLD" "$1" "$C_OFF" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

warn() {
  WARNINGS="${WARNINGS}
- $1"
}

# check LABEL POINTS COMMAND [FIX]
check_cmd() {
  label="$1"; points="$2"; cmd="$3"; fix="${4:-}"
  MAX=$((MAX + points))
  if command -v "$cmd" >/dev/null 2>&1; then
    SCORE=$((SCORE + points))
    ver=""
    case "$cmd" in
      opencode|opencode1|tmux|git|gh|node|bun|rg|curl|python3|fish|zsh|nvim|vim|ranger|yazi|fastfetch|fzf|fd|bat|eza)
        if command -v timeout >/dev/null 2>&1; then
          ver=$(timeout 5 "$cmd" --version 2>/dev/null | head -n 1)
          [ -z "$ver" ] && ver=$(timeout 5 "$cmd" -V 2>/dev/null | head -n 1)
        fi
        ;;
    esac
    if [ -n "$ver" ]; then emit "[ok]   $label — $ver"; else emit "[ok]   $label"; fi
  else
    emit "[miss] $label"
    [ -n "$fix" ] && warn "$label $(t "missing. Try" "faltando. Tente"): $fix"
  fi
}

check_file() {
  label="$1"; points="$2"; path="$3"; fix="${4:-}"
  MAX=$((MAX + points))
  if [ -e "$path" ]; then
    SCORE=$((SCORE + points)); emit "[ok]   $label"
  else
    emit "[miss] $label"
    [ -n "$fix" ] && warn "$label $(t "not found." "não encontrado.") $fix"
  fi
}

run() {
  emit "PocketDev Doctor v$VERSION"
  emit "$(t "Read-only. No network. No secrets printed." "Somente leitura. Sem rede. Nenhum segredo impresso.")"
  [ -n "$PROFILE" ] && emit "$(t "profile" "perfil"): $PROFILE"
  emit "$(t "language" "idioma"): $UI_LANG"
  emit "$(t "choices" "escolhas"): shell=$CHOICE_SHELL files=$CHOICE_FILES editor=$CHOICE_EDITOR langs=$CHOICE_LANGS session=$CHOICE_SESSION${CHOICE_EXTRA:+ extra=$CHOICE_EXTRA}"
  emit ""

  emit "== $(t "Environment" "Ambiente") =="
  emit "arch: $(uname -m 2>/dev/null || echo unknown)"
  emit "kernel: $(uname -s 2>/dev/null || echo unknown)"
  if command -v getprop >/dev/null 2>&1; then
    rel=$(getprop ro.build.version.release 2>/dev/null)
    sdk=$(getprop ro.build.version.sdk 2>/dev/null)
    [ -n "$rel" ] && emit "android: $rel (API $sdk)"
  fi
  if [ -n "${TERMUX_VERSION:-}" ]; then emit "termux: $TERMUX_VERSION"; else emit "termux: $(t "not detected (TERMUX_VERSION empty)" "não detectado (TERMUX_VERSION vazio)")"; fi
  if [ -n "${PREFIX:-}" ]; then emit "prefix: $(t "set" "definido")"; else emit "prefix: $(t "not set" "não definido")"; fi
  emit "shell: ${SHELL:-unknown}"
  emit "term: ${TERM:-unknown}"
  if [ -r /proc/meminfo ]; then
    mem=$(awk '/MemTotal/ {printf "%.1f GB", $2/1024/1024}' /proc/meminfo 2>/dev/null)
    [ -n "$mem" ] && emit "ram: $mem"
  fi
  free_kb=$(df -k "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')
  if [ -n "${free_kb:-}" ]; then
    emit "$(t "free space in HOME" "espaço livre no HOME"): $((free_kb / 1024)) MB"
    MAX=$((MAX + 10))
    if [ "$free_kb" -gt 1048576 ]; then SCORE=$((SCORE + 10)); emit "[ok]   $(t "at least 1 GB free" "pelo menos 1 GB livre")"
    else emit "[warn] $(t "less than 1 GB free" "menos de 1 GB livre")"; warn "$(t "Free up space: pkg clean (review before deleting anything else)." "Libere espaço: pkg clean (revise antes de apagar qualquer outra coisa).")"; fi
  fi
  emit ""

  emit "== $(t "Core tools" "Ferramentas principais") =="
  # OpenCode: either generation counts. Dev raiz chose no AI: not a gap.
  if [ "$PROFILE" = "raiz" ]; then
    if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
      emit "[ok]   $(t "opencode present (optional in Root Dev)" "opencode presente (opcional no Dev raiz)")"
    else
      emit "[info] $(t "opencode not installed (fine: Root Dev is no-AI)" "opencode não instalado (tudo bem: Dev raiz é sem IA)")"
    fi
  else
  MAX=$((MAX + 25))
  if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
    SCORE=$((SCORE + 25)); emit "[ok]   $(t "opencode present" "opencode presente")"
    for c in opencode opencode1; do
      if command -v "$c" >/dev/null 2>&1 && command -v timeout >/dev/null 2>&1; then
        v=$(timeout 5 "$c" --version 2>/dev/null | head -n 1)
        [ -n "$v" ] && emit "       $c: $v"
      fi
    done
  else
    emit "[miss] opencode"
    warn "$(t "OpenCode missing. On Termux, use a native/community build (e.g. Hope2333/opencode-termux) or proot-distro; plain npm install is unreliable on Android." "OpenCode faltando. No Termux, use uma build nativa/da comunidade (ex.: Hope2333/opencode-termux) ou proot-distro; npm install puro não é confiável no Android.")"
  fi
  fi
  check_cmd "tmux ($(t "sessions survive app switches" "sessões sobrevivem à troca de app"))" 15 tmux "pkg install tmux"
  check_cmd "git" 15 git "pkg install git"
  check_cmd "GitHub CLI (gh)" 5 gh "pkg install gh"
  check_cmd "ripgrep (rg, used by agents)" 10 rg "pkg install ripgrep"
  check_cmd "curl" 5 curl "pkg install curl"
  case "$CHOICE_LANGS" in
    both|node) check_cmd "node" 5 node "pkg install nodejs-lts" ;;
    *) emit "[info] $(t "node not chosen" "node não escolhido") (langs=$CHOICE_LANGS)" ;;
  esac
  case "$CHOICE_LANGS" in
    both|python) check_cmd "python" 5 python "pkg install python" ;;
    *) emit "[info] $(t "python not chosen" "python não escolhido") (langs=$CHOICE_LANGS)" ;;
  esac
  case "$PROFILE" in
    raiz|ambos) check_cmd "ssh" 5 ssh "pkg install openssh" ;;
    *) emit "[info] $(t "ssh optional in this profile" "ssh opcional neste perfil")" ;;
  esac
  emit ""
  emit "== $(t "PocketDev Kit tools" "Ferramentas do PocketDev Kit") =="
  check_cmd "$CHOICE_SHELL shell" 8 "$CHOICE_SHELL" "pkg install $CHOICE_SHELL"
  if [ "$CHOICE_EDITOR" = "nvim" ]; then
    check_cmd "neovim (nvim)" 8 nvim "pkg install neovim"
  else
    check_cmd "vim" 8 vim "pkg install vim"
  fi
  case "$CHOICE_FILES" in
    ranger) check_cmd "ranger $(t "file manager" "gerenciador de arquivos")" 6 ranger "pkg install ranger" ;;
    yazi) check_cmd "yazi $(t "file manager" "gerenciador de arquivos")" 6 yazi "pkg install yazi" ;;
    both)
      check_cmd "ranger $(t "file manager" "gerenciador de arquivos")" 3 ranger "pkg install ranger"
      check_cmd "yazi $(t "file manager" "gerenciador de arquivos")" 3 yazi "pkg install yazi" ;;
    none) emit "[info] $(t "no file manager chosen" "nenhum gerenciador de arquivos escolhido")" ;;
  esac
  check_cmd "fastfetch" 4 fastfetch "pkg install fastfetch"
  check_cmd "fzf $(t "fuzzy finder" "busca fuzzy")" 5 fzf "pkg install fzf"
  check_cmd "fd finder" 4 fd "pkg install fd"
  check_cmd "bat" 3 bat "pkg install bat"
  check_cmd "eza" 3 eza "pkg install eza"
  check_cmd "htop" 3 htop "pkg install htop"
  if command -v gitea >/dev/null 2>&1; then emit "[ok]   gitea ($(t "optional local git server" "servidor git local opcional"))"; else emit "[info] $(t "gitea not installed (optional: --with-gitea)" "gitea não instalado (opcional: --with-gitea)")"; fi
  if [ -f "$HOME/.config/fish/conf.d/pocketdev-services.fish" ] || [ -f "$HOME/.config/pocketdev/services.zsh" ]; then emit "[ok]   $(t "services (sshd + wake-lock on shell start)" "serviços (sshd + wake-lock ao abrir o shell)")"; else emit "[info] $(t "services off (optional: --with-services)" "serviços desligados (opcional: --with-services)")"; fi
  case "$CHOICE_FILES" in
    ranger|none)
      if command -v yazi >/dev/null 2>&1; then emit "[ok]   yazi ($(t "optional file manager" "gerenciador de arquivos opcional"))"; else emit "[info] $(t "yazi not installed (optional: pocketdev install, Customize)" "yazi não instalado (opcional: pocketdev install, Personalizar)")"; fi ;;
  esac
  if [ -e "$HOME/bin/pocketdev-restore" ]; then emit "[ok]   pocketdev-restore ($(t "undo a config install" "desfaz uma instalação de configs"))"; else emit "[info] $(t "pocketdev-restore not installed (re-run: pocketdev install)" "pocketdev-restore não instalado (rode de novo: pocketdev install)")"; fi
  if [ -e "$HOME/bin/pocketdev" ]; then emit "[ok]   pocketdev $(t "menu (session, doctor, install, restore, language, uninstall)" "menu (sessão, doctor, install, restore, idioma, uninstall)")"; else emit "[info] $(t "pocketdev menu not installed (re-run: pocketdev install)" "menu pocketdev não instalado (rode de novo: pocketdev install)")"; fi
  emit ""

  emit "== $(t "Config & safety" "Config & segurança") =="
  if [ "$PROFILE" = "raiz" ]; then
    emit "[info] $(t "opencode config not required (Root Dev)" "config do opencode não exigida (Dev raiz)")"
  elif [ -e "$HOME/.config/opencode/opencode.json" ] || [ -e "$HOME/.config/opencode/opencode.jsonc" ] || [ -e "$HOME/.config/opencode/cli.json" ]; then
    MAX=$((MAX + 10)); SCORE=$((SCORE + 10)); emit "[ok]   $(t "opencode config exists (contents not read)" "config do opencode existe (conteúdo não lido)")"
  else
    MAX=$((MAX + 10)); emit "[miss] opencode config"
    warn "$(t "No OpenCode config found in ~/.config/opencode/. Run opencode once and connect a provider." "Nenhuma config do OpenCode em ~/.config/opencode/. Rode o opencode uma vez e conecte um provedor.")"
  fi
  MAX=$((MAX + 5))
  if [ -e "${PREFIX:-$HOME/../usr}/etc/tmux.conf" ] || [ -e "$HOME/.tmux.conf" ]; then
    SCORE=$((SCORE + 5)); emit "[ok]   tmux config (usr/etc $(t "or" "ou") ~/.tmux.conf)"
  else
    emit "[miss] tmux config"; warn "$(t "No tmux config found in usr/etc or ~/.tmux.conf." "Nenhuma config do tmux em usr/etc ou ~/.tmux.conf.")"
  fi
  check_file "termux $(t "extra keys" "teclas extras") (~/.termux/termux.properties)" 3 "$HOME/.termux/termux.properties" "$(t "Extra keys make coding on a phone keyboard bearable." "Teclas extras tornam programar no teclado do celular suportável.")"
  if [ "$CHOICE_EDITOR" = "nvim" ]; then
    check_file "neovim $(t "modular config" "config modular") (lua/plugins)" 3 "$HOME/.config/nvim/lua/plugins/init.lua" "$(t "PocketDev ships a modular Neovim config." "O PocketDev traz uma config modular do Neovim.")"
  else
    check_file "vim config (~/.vimrc)" 3 "$HOME/.vimrc" "$(t "PocketDev ships a lean vimrc." "O PocketDev traz um vimrc enxuto.")"
  fi
  check_file "$(t "shared storage" "armazenamento compartilhado") (~/storage)" 5 "$HOME/storage" "$(t "Run termux-setup-storage if you need access to Downloads/Documents." "Rode termux-setup-storage se precisar acessar Downloads/Documentos.")"
  MAX=$((MAX + 5))
  if command -v git >/dev/null 2>&1 && git config --global user.name >/dev/null 2>&1; then
    SCORE=$((SCORE + 5)); emit "[ok]   $(t "git identity configured (value not printed)" "identidade do git configurada (valor não impresso)")"
  else
    emit "[miss] git identity"
    warn "$(t "Set git identity before your first push: git config --global user.name 'Your Name' and user.email." "Configure a identidade do git antes do primeiro push: git config --global user.name 'Seu Nome' e user.email.")"
  fi
  MAX=$((MAX + 5))
  if [ -n "${SSL_CERT_FILE:-}" ] && [ -e "${SSL_CERT_FILE:-}" ]; then
    SCORE=$((SCORE + 5)); emit "[ok]   SSL_CERT_FILE $(t "set and exists" "definido e existe")"
  else
    emit "[info] SSL_CERT_FILE $(t "not set (fine for native builds; some wrappers need it)" "não definido (ok pra builds nativas; alguns wrappers precisam)")"
  fi
  if command -v tmux >/dev/null 2>&1; then
    n=$(tmux list-sessions 2>/dev/null | wc -l | tr -d ' ')
    emit "$(t "tmux sessions running" "sessões tmux rodando"): ${n:-0}"
  fi
  emit ""

  if [ "$SIMPLE" = "1" ]; then
    printf '\n'
    if [ -n "$MISS_LINES" ]; then
      emit "$(t "Needs attention" "Precisa de atenção") ($OK_COUNT ok):"
      SHOW_MISS=1
      printf '%s\n' "$MISS_LINES" | while IFS= read -r _l; do
        [ -n "$_l" ] && emit "$_l"
      done
    else
      emit "$(t "All $OK_COUNT checks passed. Nothing missing." "Todas as $OK_COUNT checagens passaram. Nada faltando.")"
    fi
    printf '\n'
  fi

  pct=0
  [ "$MAX" -gt 0 ] && pct=$((SCORE * 100 / MAX))
  emit "== $(t "Result" "Resultado") =="
  emit "PocketDev score: $pct/100"
  if [ "$pct" -ge 85 ]; then emit "$(t "Verdict: ready to code from your phone." "Veredito: pronto pra programar do celular.")"
  elif [ "$pct" -ge 60 ]; then emit "$(t "Verdict: usable, with a few gaps below." "Veredito: usável, com algumas lacunas abaixo.")"
  else emit "$(t "Verdict: setup needs work before long agent sessions." "Veredito: o setup precisa de trabalho antes de sessões longas com agente.")"; fi
  if [ -n "$WARNINGS" ]; then
    emit ""
    emit "$(t "Fix list" "Lista de correções"):$WARNINGS"
  fi
  emit ""
  emit "$(t "Tip: run long agent work inside tmux, and push to GitHub often." "Dica: rode trabalho longo com agente dentro do tmux e faça push pro GitHub sempre.")"
  emit "$(t "Your phone is a dev machine, not a backup." "Seu celular é uma máquina de dev, não um backup.")"
  if [ "$SIMPLE" = "1" ]; then
    emit "$(t "Every check, line by line: pocketdev doctor --full" "Todas as checagens, linha a linha: pocketdev doctor --full")"
  fi
}

if [ "$REPORT" = "1" ]; then
  run | tee pocketdev-report.txt
  emit ""
  emit "$(t "Report written to ./pocketdev-report.txt (safe to share: no secrets, no device model)." "Relatório gravado em ./pocketdev-report.txt (seguro pra compartilhar: sem segredos, sem modelo do aparelho).")"
else
  run
fi
