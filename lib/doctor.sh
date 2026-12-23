#!/bin/sh
# PocketDev Doctor v0.5.1 — read-only diagnostic for the PocketDev Kit
# (Termux + tmux + fastfetch + OpenCode + your shell/editor/files choices).
# No network. No secrets. It never prints config contents, tokens, e-mail,
# device model, serial, IP, or file contents. Existence checks only.
# Usage:
#   pocketdev doctor [--profile raiz|vibe|ambos]
#   pocketdev doctor --report   # also writes ./pocketdev-report.txt
# Profile defaults to ~/.config/pocketdev/profile (written by install.sh).
# "raiz" (Dev raiz, no AI) does not penalize a missing OpenCode.

set -u
VERSION="0.5.1"
PROFILE=""
REPORT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --report) REPORT=1 ;;
    --profile) shift; PROFILE="${1:-}" ;;
    --profile=*) PROFILE="${1#--profile=}" ;;
  esac
  shift
done
if [ -z "$PROFILE" ] && [ -r "$HOME/.config/pocketdev/profile" ]; then
  PROFILE=$(head -n 1 "$HOME/.config/pocketdev/profile")
fi
case "$PROFILE" in
  full) PROFILE="raiz" ;;
  ai) PROFILE="ambos" ;;
  essential) PROFILE="vibe" ;;
esac
# Escolhas da instalação (personalizar): o Doctor cobra só o que a
# pessoa escolheu. Sem arquivo de escolhas (kit antigo), vale o
# padrão do perfil.
CHOICE_SHELL="fish"; CHOICE_FILES="ranger"; CHOICE_EDITOR="nvim"
case "$PROFILE" in raiz|ambos) CHOICE_LANGS="both" ;; *) CHOICE_LANGS="none" ;; esac
if [ -r "$HOME/.config/pocketdev/choices" ]; then
  while IFS='=' read -r _k _v; do
    case "$_k" in
      shell) CHOICE_SHELL="$_v" ;;
      files) CHOICE_FILES="$_v" ;;
      editor) CHOICE_EDITOR="$_v" ;;
      langs) CHOICE_LANGS="$_v" ;;
    esac
  done < "$HOME/.config/pocketdev/choices"
fi
SCORE=0
MAX=0
WARNINGS=""

emit() { printf '%s\n' "$*"; }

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
    [ -n "$fix" ] && warn "$label missing. Try: $fix"
  fi
}

check_file() {
  label="$1"; points="$2"; path="$3"; fix="${4:-}"
  MAX=$((MAX + points))
  if [ -e "$path" ]; then
    SCORE=$((SCORE + points)); emit "[ok]   $label"
  else
    emit "[miss] $label"
    [ -n "$fix" ] && warn "$label not found. $fix"
  fi
}

run() {
  emit "PocketDev Doctor v$VERSION"
  emit "Read-only. No network. No secrets printed."
  [ -n "$PROFILE" ] && emit "profile: $PROFILE"
  emit "choices: shell=$CHOICE_SHELL files=$CHOICE_FILES editor=$CHOICE_EDITOR langs=$CHOICE_LANGS"
  emit ""

  emit "== Environment =="
  emit "arch: $(uname -m 2>/dev/null || echo unknown)"
  emit "kernel: $(uname -s 2>/dev/null || echo unknown)"
  if command -v getprop >/dev/null 2>&1; then
    rel=$(getprop ro.build.version.release 2>/dev/null)
    sdk=$(getprop ro.build.version.sdk 2>/dev/null)
    [ -n "$rel" ] && emit "android: $rel (API $sdk)"
  fi
  if [ -n "${TERMUX_VERSION:-}" ]; then emit "termux: $TERMUX_VERSION"; else emit "termux: not detected (TERMUX_VERSION empty)"; fi
  if [ -n "${PREFIX:-}" ]; then emit "prefix: set"; else emit "prefix: not set"; fi
  emit "shell: ${SHELL:-unknown}"
  emit "term: ${TERM:-unknown}"
  if [ -r /proc/meminfo ]; then
    mem=$(awk '/MemTotal/ {printf "%.1f GB", $2/1024/1024}' /proc/meminfo 2>/dev/null)
    [ -n "$mem" ] && emit "ram: $mem"
  fi
  free_kb=$(df -k "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')
  if [ -n "${free_kb:-}" ]; then
    emit "free space in HOME: $((free_kb / 1024)) MB"
    MAX=$((MAX + 10))
    if [ "$free_kb" -gt 1048576 ]; then SCORE=$((SCORE + 10)); emit "[ok]   at least 1 GB free"
    else emit "[warn] less than 1 GB free"; warn "Free up space: pkg clean (review before deleting anything else)."; fi
  fi
  emit ""

  emit "== Core tools =="
  # OpenCode: either generation counts. Dev raiz chose no AI: not a gap.
  if [ "$PROFILE" = "raiz" ]; then
    if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
      emit "[ok]   opencode present (optional in Dev raiz)"
    else
      emit "[info] opencode not installed (fine: Dev raiz is no-AI)"
    fi
  else
  MAX=$((MAX + 25))
  if command -v opencode >/dev/null 2>&1 || command -v opencode1 >/dev/null 2>&1; then
    SCORE=$((SCORE + 25)); emit "[ok]   opencode present"
    for c in opencode opencode1; do
      if command -v "$c" >/dev/null 2>&1 && command -v timeout >/dev/null 2>&1; then
        v=$(timeout 5 "$c" --version 2>/dev/null | head -n 1)
        [ -n "$v" ] && emit "       $c: $v"
      fi
    done
  else
    emit "[miss] opencode"
    warn "OpenCode missing. On Termux, use a native/community build (e.g. Hope2333/opencode-termux) or proot-distro; plain npm install is unreliable on Android."
  fi
  fi
  check_cmd "tmux (sessions survive app switches)" 15 tmux "pkg install tmux"
  check_cmd "git" 15 git "pkg install git"
  check_cmd "GitHub CLI (gh)" 5 gh "pkg install gh"
  check_cmd "ripgrep (rg, used by agents)" 10 rg "pkg install ripgrep"
  check_cmd "curl" 5 curl "pkg install curl"
  case "$CHOICE_LANGS" in
    both|node) check_cmd "node" 5 node "pkg install nodejs-lts" ;;
    *) emit "[info] node not chosen (langs=$CHOICE_LANGS)" ;;
  esac
  case "$CHOICE_LANGS" in
    both|python) check_cmd "python" 5 python "pkg install python" ;;
    *) emit "[info] python not chosen (langs=$CHOICE_LANGS)" ;;
  esac
  case "$PROFILE" in
    raiz|ambos) check_cmd "ssh" 5 ssh "pkg install openssh" ;;
    *) emit "[info] ssh optional in this profile" ;;
  esac
  emit ""
  emit "== PocketDev Kit tools =="
  check_cmd "$CHOICE_SHELL shell" 8 "$CHOICE_SHELL" "pkg install $CHOICE_SHELL"
  if [ "$CHOICE_EDITOR" = "nvim" ]; then
    check_cmd "neovim (nvim)" 8 nvim "pkg install neovim"
  else
    check_cmd "vim" 8 vim "pkg install vim"
  fi
  case "$CHOICE_FILES" in
    ranger) check_cmd "ranger file manager" 6 ranger "pkg install ranger" ;;
    yazi) check_cmd "yazi file manager" 6 yazi "pkg install yazi" ;;
    both)
      check_cmd "ranger file manager" 3 ranger "pkg install ranger"
      check_cmd "yazi file manager" 3 yazi "pkg install yazi" ;;
    none) emit "[info] no file manager chosen" ;;
  esac
  check_cmd "fastfetch" 4 fastfetch "pkg install fastfetch"
  check_cmd "fzf fuzzy finder" 5 fzf "pkg install fzf"
  check_cmd "fd finder" 4 fd "pkg install fd"
  check_cmd "bat" 3 bat "pkg install bat"
  check_cmd "eza" 3 eza "pkg install eza"
  check_cmd "htop" 3 htop "pkg install htop"
  if command -v gitea >/dev/null 2>&1; then emit "[ok]   gitea (optional local git server)"; else emit "[info] gitea not installed (optional: --with-gitea)"; fi
  if [ -f "$HOME/.config/fish/conf.d/pocketdev-services.fish" ] || [ -f "$HOME/.config/pocketdev/services.zsh" ]; then emit "[ok]   services (sshd + wake-lock on shell start)"; else emit "[info] services off (optional: --with-services)"; fi
  case "$CHOICE_FILES" in
    ranger|none)
      if command -v yazi >/dev/null 2>&1; then emit "[ok]   yazi (optional file manager)"; else emit "[info] yazi not installed (optional: pocketdev install, personalizar)"; fi ;;
  esac
  if [ -e "$HOME/bin/pocketdev-restore" ]; then emit "[ok]   pocketdev-restore (undo a config install)"; else emit "[info] pocketdev-restore not installed (re-run: pocketdev install)"; fi
  if [ -e "$HOME/bin/pocketdev" ]; then emit "[ok]   pocketdev menu (session, doctor, install, restore, uninstall)"; else emit "[info] pocketdev menu not installed (re-run: pocketdev install)"; fi
  emit ""

  emit "== Config & safety =="
  if [ "$PROFILE" = "raiz" ]; then
    emit "[info] opencode config not required (Dev raiz)"
  elif [ -e "$HOME/.config/opencode/opencode.json" ] || [ -e "$HOME/.config/opencode/opencode.jsonc" ] || [ -e "$HOME/.config/opencode/cli.json" ]; then
    MAX=$((MAX + 10)); SCORE=$((SCORE + 10)); emit "[ok]   opencode config exists (contents not read)"
  else
    MAX=$((MAX + 10)); emit "[miss] opencode config"
    warn "No OpenCode config found in ~/.config/opencode/. Run opencode once and connect a provider."
  fi
  MAX=$((MAX + 5))
  if [ -e "${PREFIX:-$HOME/../usr}/etc/tmux.conf" ] || [ -e "$HOME/.tmux.conf" ]; then
    SCORE=$((SCORE + 5)); emit "[ok]   tmux config (usr/etc or ~/.tmux.conf)"
  else
    emit "[miss] tmux config"; warn "No tmux config found in usr/etc or ~/.tmux.conf."
  fi
  check_file "termux extra keys (~/.termux/termux.properties)" 3 "$HOME/.termux/termux.properties" "Extra keys make coding on a phone keyboard bearable."
  if [ "$CHOICE_EDITOR" = "nvim" ]; then
    check_file "neovim modular config (lua/plugins)" 3 "$HOME/.config/nvim/lua/plugins/init.lua" "PocketDev ships a modular Neovim config."
  else
    check_file "vim config (~/.vimrc)" 3 "$HOME/.vimrc" "PocketDev ships a lean vimrc."
  fi
  check_file "shared storage (~/storage)" 5 "$HOME/storage" "Run termux-setup-storage if you need access to Downloads/Documents."
  MAX=$((MAX + 5))
  if command -v git >/dev/null 2>&1 && git config --global user.name >/dev/null 2>&1; then
    SCORE=$((SCORE + 5)); emit "[ok]   git identity configured (value not printed)"
  else
    emit "[miss] git identity"
    warn "Set git identity before your first push: git config --global user.name 'Your Name' and user.email."
  fi
  MAX=$((MAX + 5))
  if [ -n "${SSL_CERT_FILE:-}" ] && [ -e "${SSL_CERT_FILE:-}" ]; then
    SCORE=$((SCORE + 5)); emit "[ok]   SSL_CERT_FILE set and exists"
  else
    emit "[info] SSL_CERT_FILE not set (fine for native builds; some wrappers need it)"
  fi
  if command -v tmux >/dev/null 2>&1; then
    n=$(tmux list-sessions 2>/dev/null | wc -l | tr -d ' ')
    emit "tmux sessions running: ${n:-0}"
  fi
  emit ""

  pct=0
  [ "$MAX" -gt 0 ] && pct=$((SCORE * 100 / MAX))
  emit "== Result =="
  emit "PocketDev score: $pct/100"
  if [ "$pct" -ge 85 ]; then emit "Verdict: ready to code from your phone."
  elif [ "$pct" -ge 60 ]; then emit "Verdict: usable, with a few gaps below."
  else emit "Verdict: setup needs work before long agent sessions."; fi
  if [ -n "$WARNINGS" ]; then
    emit ""
    emit "Fix list:$WARNINGS"
  fi
  emit ""
  emit "Tip: run long agent work inside tmux, and push to GitHub often."
  emit "Your phone is a dev machine, not a backup."
}

if [ "$REPORT" = "1" ]; then
  run | tee pocketdev-report.txt
  emit ""
  emit "Report written to ./pocketdev-report.txt (safe to share: no secrets, no device model)."
else
  run
fi
