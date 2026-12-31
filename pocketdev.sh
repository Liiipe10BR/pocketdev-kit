#!/bin/sh
# PocketDev — central menu of the PocketDev Kit v0.6.3.
# PocketDev — menu central do PocketDev Kit v0.6.3.
#
# One command for everything, without merging the code into one giant
# script: this menu only calls the existing scripts (install, doctor,
# session, restore, uninstall), which keep working on their own, with
# the same flags, dry-run and confirmations as always.
#
# Language / Idioma: the first time the menu opens it asks
# English or Português, saves the answer in
# ~/.config/pocketdev/language, and every script follows it.
# Change it later in the menu or with: pocketdev lang en|pt
# POCKETDEV_LANG=en|pt overrides for a single run (nothing saved).
#
# Usage / Uso:
#   sh pocketdev.sh                 # interactive menu (in the repo)
#   pocketdev                       # interactive menu (once installed)
#   pocketdev session [folder]      # direct shortcuts, no menu:
#   pocketdev doctor|install|restore|uninstall|help
#   pocketdev lang [en|pt]          # show or change the language
#   pocketdev update                # check for a new version now
#   pocketdev update off|on         # weekly update check on/off
#
# Update check, deliberately un-Windows: at most once a week, and
# the menu never waits for the network. When the weekly check is
# due, opening the menu starts it detached in the background and
# opens instantly; the result is saved, and the question (update
# now / later / skip this version) appears on the NEXT menu open,
# never interrupting a menu already on screen, never on quit,
# never before session/doctor. Enter means "later", "later"
# silences it for a week, a skipped version is never mentioned
# again, and nothing installs without an explicit "1". Offline is
# silence. POCKETDEV_NO_UPDATE_CHECK=1 turns it off for one run.
# pocketdev update still checks right now, in the foreground.
#
# Where it looks for each tool, in this order:
#   1. in lib/ next to it (repo mode: lib/install.sh, lib/doctor.sh, ...)
#   2. in lib/ of the saved kit folder (installed menu, repo present)
#   3. in ~/bin (installed mode: pocketdev-doctor, pocketdev-session, ...)
# Install is the exception: it needs the repo (configs), so in
# installed mode the menu reads the path saved in
# ~/.config/pocketdev/kit-dir (written by install.sh on every
# install/update).

set -u
VERSION="0.6.3"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CONFIG_DIR="$HOME/.config/pocketdev"
LANG_FILE="$CONFIG_DIR/language"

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

saved_lang() {
  [ -r "$LANG_FILE" ] || return 1
  normalize_lang "$(head -n 1 "$LANG_FILE")"
}

# Detection order: POCKETDEV_LANG (one run) > saved file > $LANG > English.
UI_LANG=""
if [ -n "${POCKETDEV_LANG:-}" ]; then
  UI_LANG=$(normalize_lang "$POCKETDEV_LANG") || UI_LANG=""
fi
[ -z "$UI_LANG" ] && UI_LANG=$(saved_lang) || true
if [ -z "$UI_LANG" ]; then
  case "${LANG:-}" in pt*|PT*) UI_LANG="pt-BR" ;; *) UI_LANG="en" ;; esac
fi

lang_name() {
  if [ "$1" = "pt-BR" ]; then printf '%s' "Português (Brasil)"; else printf '%s' "English"; fi
}

save_lang() {
  mkdir -p "$CONFIG_DIR"
  printf '%s\n' "$1" > "$LANG_FILE"
  UI_LANG="$1"
  POCKETDEV_LANG="$1"
  export POCKETDEV_LANG
}

# Bilingual picker. $1 = "first" (no language saved yet) or "change".
# Returns 1 if the person quits/cancels.
choose_language() {
  if [ "$1" = "first" ]; then
    # Someone updating from v0.5.x already used the Portuguese menu:
    # Enter keeps Portuguese for them. A brand-new install follows
    # the phone's $LANG instead.
    if is_installed; then _default="2"
    elif [ "$UI_LANG" = "pt-BR" ]; then _default="2"
    else _default="1"; fi
  elif [ "$UI_LANG" = "pt-BR" ]; then _default="2"
  else _default="1"; fi

  clear_screen
  while :; do
    printf '\n%s%sPocketDev Kit v%s%s\n\n' "$C_CYAN" "$C_BOLD" "$VERSION" "$C_OFF"
    printf '  %sChoose your language / Escolha seu idioma:%s\n' "$C_CYAN$C_BOLD" "$C_OFF"
    echo ""
    printf '  %s1%s) English\n' "$C_GREEN" "$C_OFF"
    printf '  %s2%s) Português (Brasil)\n' "$C_GREEN" "$C_OFF"
    echo ""
    printf '  %s[1/2]%s (Enter = %s): ' "$C_BOLD" "$C_OFF" "$_default"
    if ! read -r _pick; then echo ""; return 1; fi
    [ -z "$_pick" ] && _pick="$_default"
    case "$_pick" in
      1|en|EN|english|English) save_lang "en"; break ;;
      2|pt|PT|portugues|português|Português) save_lang "pt-BR"; break ;;
      q|Q) return 1 ;;
      *) printf '%sInvalid option / Opção inválida: %s%s\n' "$C_RED" "$_pick" "$C_OFF" ;;
    esac
  done
  echo ""
  echo "$(t "Language saved: English. Change it anytime in the menu or with: pocketdev lang" \
            "Idioma salvo: Português (Brasil). Troque quando quiser no menu ou com: pocketdev lang")"
  return 0
}

# First menu opening ever (or first after updating): ask once, save,
# never ask again. A POCKETDEV_LANG override skips the question.
ensure_language() {
  [ -n "${POCKETDEV_LANG:-}" ] && return 0
  saved_lang >/dev/null 2>&1 && return 0
  if ! choose_language first; then
    clear_screen
    echo "See you soon. / Até mais."
    exit 0
  fi
}

# Colors only on a real terminal and without NO_COLOR (weak phones
# say thanks).
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  C_CYAN=$(printf '\033[36m'); C_GREEN=$(printf '\033[32m')
  C_RED=$(printf '\033[31m');  C_DIM=$(printf '\033[2m')
  C_BOLD=$(printf '\033[1m');  C_OFF=$(printf '\033[0m')
  # Anglerfish lamp: bright cyan, blinking by the terminal itself
  # (no background process, no battery cost while the menu waits).
  C_WIRE=$(printf '\033[2;36m')
  if [ -n "${POCKETDEV_NO_ANIMATION:-}" ]; then
    C_LAMP=$(printf '\033[96m')   # lamp stays, just does not blink
  else
    C_LAMP=$(printf '\033[5;96m')
  fi
else
  C_CYAN=""; C_GREEN=""; C_RED=""; C_DIM=""; C_BOLD=""; C_OFF=""
  C_LAMP=""; C_WIRE=""
fi

# The menu owns the screen: it clears when it opens and again
# after a choice, so each screen starts clean instead of piling
# up under the last command's output. Only on a real terminal
# (pipes and scripts see no escape codes), the scrollback stays
# (no 3J: history is still one scroll up), and
# POCKETDEV_NO_CLEAR=1 turns it off.
clear_screen() {
  [ -t 1 ] || return 0
  [ -n "${POCKETDEV_NO_CLEAR:-}" ] && return 0
  case "${TERM:-}" in ''|dumb) return 0 ;; esac
  printf '\033[H\033[2J'
}

# The lamp only shows on a real terminal wide enough for the header
# box and without NO_COLOR. POCKETDEV_NO_ANIMATION=1 keeps the lamp
# but stops the swing and the blink.
lamp_on() {
  [ -t 1 ] && [ -z "${NO_COLOR:-}" ] || return 1
  _cols=$(tput cols 2>/dev/null) || _cols=${COLUMNS:-0}
  case "$_cols" in ''|*[!0-9]*) _cols=0 ;; esac
  [ "$_cols" -ge 51 ]
}


BOX_RIGHT=50
DOT_C=46
layout_header() {
  BOX_RIGHT=50; DOT_C=46
  [ -t 1 ] || return 0
  _cols=$(tput cols 2>/dev/null) || _cols=${COLUMNS:-0}
  case "$_cols" in ''|*[!0-9]*) _cols=0 ;; esac
  if [ "$_cols" -ge 62 ]; then BOX_RIGHT=58; DOT_C=54; fi
}

# draw_header FRAME — header box (right border at column 50) with
# the anglerfish lamp hanging from the top border, inside the box. FRAME 1/2/3 swings the light left,
# center, right. No trailing newline: the caller decides.
draw_header() {
  layout_header
  case "$1" in
    1) _dot=$((DOT_C - 1)); _wire='╱' ;;
    3) _dot=$((DOT_C + 1)); _wire='╲' ;;
    *) _dot=$DOT_C; _wire='│' ;;
  esac
  if [ "$BOX_RIGHT" -eq 58 ]; then
    printf ' %s╭─ PocketDev Kit v%s ────────────────────────────────╮%s' \
      "$C_CYAN" "$VERSION" "$C_OFF"
  else
    printf ' %s╭─ PocketDev Kit v%s ────────────────────────╮%s' \
      "$C_CYAN" "$VERSION" "$C_OFF"
  fi
  if lamp_on; then
    printf '[%sG%s┬%s' "$DOT_C" "$C_WIRE" "$C_OFF"
  fi
  printf '
'
  if is_installed; then
    printf ' %s│%s  %s: %s%s%s   backups: %s' "$C_CYAN" "$C_OFF" \
      "$(t "profile" "perfil")" "$C_BOLD" "$(profile_name)" "$C_OFF" "$BACKUPS"
  else
    printf ' %s│%s  %s' "$C_CYAN" "$C_OFF" \
      "$(t "First time here? Let's install." "Primeira vez por aqui? Vamos instalar.")"
  fi
  if [ -t 1 ]; then
    printf '[K'
    if lamp_on; then
      printf '[%sG%s%s%s' "$DOT_C" "$C_WIRE" "$_wire" "$C_OFF"
    fi
    printf '[%sG%s│%s' "$BOX_RIGHT" "$C_CYAN" "$C_OFF"
  fi
  printf '
'
  if is_installed; then
    _sum=$(choices_summary)
    if [ -n "$_sum" ]; then
      printf ' %s│%s  %s%s%s' "$C_CYAN" "$C_OFF" "$C_DIM" "$_sum" "$C_OFF"
    else
      printf ' %s│%s' "$C_CYAN" "$C_OFF"
    fi
  elif [ "$BACKUPS" -gt 0 ]; then
    printf ' %s│%s  %s: %s' "$C_CYAN" "$C_OFF" \
      "$(t "old backups" "backups antigos")" "$BACKUPS"
  else
    printf ' %s│%s' "$C_CYAN" "$C_OFF"
  fi
  if [ -t 1 ]; then
    printf '[K'
    if lamp_on; then
      printf '[%sG%s·%s[%sG%s●%s[%sG%s·%s' \
        "$((DOT_C - 2))" "$C_WIRE" "$C_OFF" "$_dot" "$C_LAMP" "$C_OFF" \
        "$((DOT_C + 2))" "$C_WIRE" "$C_OFF"
    fi
    printf '[%sG%s│%s' "$BOX_RIGHT" "$C_CYAN" "$C_OFF"
  fi
  if [ "$BOX_RIGHT" -eq 58 ]; then
    printf '
 %s╰───────────────────────────────────────────────────────╯%s' "$C_CYAN" "$C_OFF"
  else
    printf '
 %s╰───────────────────────────────────────────────╯%s' "$C_CYAN" "$C_OFF"
  fi
}

# One short swing when the menu opens, then it rests (blinking).
# Redrawing only the 4 header lines; any failure just leaves the
# resting header on screen.
lamp_intro() {
  lamp_on || return 0
  [ -n "${POCKETDEV_NO_ANIMATION:-}" ] && return 0
  for _f in 1 3 2; do
    printf '\033[3A\r'
    draw_header "$_f"
    sleep 0.18 2>/dev/null || sleep 1
  done
}

# While the menu waits for a choice, a tiny background loop keeps
# the lamp swinging: it only redraws the light (3 columns), saves
# and restores the cursor, and dies as soon as a choice is read.
# Some terminals ignore the blink attribute, so this is what makes
# the light actually move. $1 = rows from the prompt up to the light.
LAMP_PID=""
start_lamp_animator() {
  lamp_on || return 0
  [ -n "${POCKETDEV_NO_ANIMATION:-}" ] && return 0
  _rows=$1
  (
    trap 'exit 0' TERM INT
    _f=0
    while sleep 0.45 2>/dev/null; do
      _f=$((_f + 1))
      case $((_f % 4)) in
        0) _dot=$DOT_C; _wire='│'; _c=$(printf '\033[96m') ;;
        1) _dot=$((DOT_C + 1)); _wire='╲'; _c=$(printf '\033[1;96m') ;;
        2) _dot=$DOT_C; _wire='│'; _c=$(printf '\033[2;36m') ;;
        3) _dot=$((DOT_C - 1)); _wire='╱'; _c=$(printf '\033[1;96m') ;;
      esac
      printf '\033[s\033[%sA\033[%sG   \033[%sG%s%s%s\033[1B\033[%sG   \033[%sG%s●%s\033[u' \
        "$((_rows + 1))" "$((DOT_C - 1))" "$DOT_C" "$C_WIRE" "$_wire" \
        "$C_OFF" "$((DOT_C - 1))" "$_dot" "$_c" "$C_OFF"
    done
  ) &
  LAMP_PID=$!
}

stop_lamp_animator() {
  if [ -n "$LAMP_PID" ]; then
    kill "$LAMP_PID" 2>/dev/null
    wait "$LAMP_PID" 2>/dev/null
    LAMP_PID=""
  fi
}

# find_tool NAME_IN_REPO INSTALLED_NAME -> prints the path or nothing
find_tool() {
  if [ -f "$SCRIPT_DIR/lib/$1" ]; then
    printf '%s\n' "$SCRIPT_DIR/lib/$1"
  else
    _dir=$(kit_dir)
    if [ -n "$_dir" ] && [ -f "$_dir/lib/$1" ]; then
      printf '%s\n' "$_dir/lib/$1"
    elif [ -f "$HOME/bin/$2" ]; then
      printf '%s\n' "$HOME/bin/$2"
    fi
  fi
}

kit_dir() {
  if [ -f "$SCRIPT_DIR/lib/install.sh" ]; then
    printf '%s\n' "$SCRIPT_DIR"
  elif [ -r "$CONFIG_DIR/kit-dir" ]; then
    _d=$(head -n 1 "$CONFIG_DIR/kit-dir")
    [ -f "$_d/lib/install.sh" ] && printf '%s\n' "$_d"
  fi
}

# Self-update: the installed menu is a copy in ~/bin, so a git pull
# in the kit folder does not reach it. On open, if the kit folder
# has a newer menu, swap the copy atomically (same trick as the
# installer), refresh the other ~/bin scripts too, and restart
# into the new version. Any failure just opens the current menu.
version_newer() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    na = split(a, A, "."); nb = split(b, B, ".")
    for (i = 1; i <= 3; i++) {
      if ((A[i] + 0) > (B[i] + 0)) exit 0
      if ((A[i] + 0) < (B[i] + 0)) exit 1
    }
    exit 1
  }'
}

self_update_menu() {
  [ -n "${POCKETDEV_SELF_UPDATED:-}" ] && return 0
  [ "$SCRIPT_DIR" = "$HOME/bin" ] || return 0
  _kit=$(kit_dir) || return 0
  [ -n "$_kit" ] && [ -f "$_kit/pocketdev.sh" ] || return 0
  _new=$(sed -n 's/^VERSION="\([0-9][0-9.]*\)".*/\1/p' "$_kit/pocketdev.sh" | head -n 1)
  [ -n "$_new" ] || return 0
  version_newer "$_new" "$VERSION" || return 0
  _tmp="$HOME/bin/pocketdev.tmp.$$"
  cp "$_kit/pocketdev.sh" "$_tmp" 2>/dev/null || return 0
  chmod +x "$_tmp" 2>/dev/null
  mv -f "$_tmp" "$HOME/bin/pocketdev" 2>/dev/null || { rm -f "$_tmp"; return 0; }
  for _s in doctor session restore uninstall; do
    if [ -f "$_kit/lib/$_s.sh" ]; then
      _t="$HOME/bin/pocketdev-$_s.tmp.$$"
      if cp "$_kit/lib/$_s.sh" "$_t" 2>/dev/null; then
        chmod +x "$_t" 2>/dev/null
        mv -f "$_t" "$HOME/bin/pocketdev-$_s" 2>/dev/null || rm -f "$_t"
      fi
    fi
  done
  POCKETDEV_SELF_UPDATED="$_new" exec "$HOME/bin/pocketdev" "$@"
}

is_installed() {
  [ -r "$CONFIG_DIR/profile" ] || [ -f "$HOME/bin/pocketdev-doctor" ]
}

profile_name() {
  if [ -r "$CONFIG_DIR/profile" ]; then
    # install.sh saves the technical profile; the menu shows the
    # human name, in the menu language (Dev raiz = Root Dev).
    case "$(head -n 1 "$CONFIG_DIR/profile")" in
      ai|ambos) printf '%s\n' "Dev + AI" ;;
      full|raiz) t "Root Dev" "Dev raiz"; echo "" ;;
      essential|vibe) printf '%s\n' "Vibe code" ;;
      *) head -n 1 "$CONFIG_DIR/profile" ;;
    esac
  elif is_installed; then
    t "installed (profile not recorded)" "instalado (perfil não registrado)"; echo ""
  else
    t "not installed" "não instalado"; echo ""
  fi
}

session_active() {
  command -v tmux >/dev/null 2>&1 && tmux has-session -t pocketdev 2>/dev/null
}

backup_count() {
  _n=0
  for _d in "$HOME"/.pocketdev-backup-*; do
    [ -d "$_d" ] && _n=$((_n + 1))
  done
  printf '%s\n' "$_n"
}

short_path() {
  case "$PWD" in
    "$HOME") printf '~\n' ;;
    "$HOME"/*) printf '~/%s\n' "${PWD#$HOME/}" ;;
    *) printf '%s\n' "$PWD" ;;
  esac
}

choices_summary() {
  [ -r "$CONFIG_DIR/choices" ] || return 0
  _sh=""; _fi=""; _ed=""
  while IFS='=' read -r _k _v; do
    case "$_k" in
      shell) _sh="$_v" ;; files) _fi="$_v" ;; editor) _ed="$_v" ;;
    esac
  done < "$CONFIG_DIR/choices"
  [ -n "$_sh" ] && printf '%s · %s · %s\n' "$_sh" "$_fi" "$_ed"
}

# After install/update, restart the menu: the update may have
# replaced this very file, and the new version should show up
# right away instead of the old menu lingering until quit.
restart_menu() {
  exec sh "$0"
}

pause() {
  printf '\n%s%s%s ' "$C_DIM" "$(t "Enter to go back to the menu..." "Enter pra voltar ao menu...")" "$C_OFF"
  read -r _x || return 1
}

# Read one choice. On a real terminal a single keypress is enough
# (q quits, 1-7 pick, Enter = default) — no Enter needed, like a
# Vim motion. Pipes keep the classic line read.
OLD_STTY=""
read_choice() {
  if [ -t 0 ] && [ -t 1 ]; then
    OLD_STTY=$(stty -g 2>/dev/null) || OLD_STTY=""
    if [ -n "$OLD_STTY" ] && stty -echo -icanon min 1 time 0 2>/dev/null; then
      CHOICE=$(dd bs=1 count=1 2>/dev/null)
      stty "$OLD_STTY" 2>/dev/null
      OLD_STTY=""
      case "$CHOICE" in
        ""|"$(printf '\r')") CHOICE=""; return 0 ;;
        "$(printf '\004')") return 1 ;;   # Ctrl-D
        *) printf '%s\n' "$CHOICE"; return 0 ;;
      esac
    fi
  fi
  read -r CHOICE
}

restore_stty() {
  [ -n "$OLD_STTY" ] && stty "$OLD_STTY" 2>/dev/null
  OLD_STTY=""
}

# --- actions (each one calls the script that owns the task) ------------------

do_session() {
  _tool=$(find_tool session.sh pocketdev-session)
  if [ -z "$_tool" ]; then
    echo "$(t "Session not found. Install the kit first from the menu." \
              "Sessão não encontrada. Instale o kit primeiro pelo menu.")"
    return 1
  fi
  # No folder given: the session opens where the person is now.
  POCKETDEV_LANG="$UI_LANG" sh "$_tool" "${1:-$PWD}"
}

do_doctor() {
  _tool=$(find_tool doctor.sh pocketdev-doctor)
  if [ -z "$_tool" ]; then
    echo "$(t "Doctor not found. Install the kit first from the menu." \
              "Doctor não encontrado. Instale o kit primeiro pelo menu.")"
    return 1
  fi
  POCKETDEV_LANG="$UI_LANG" sh "$_tool" "$@"
}

do_install() {
  _dir=$(kit_dir)
  if [ -z "$_dir" ]; then
    echo "$(t "Could not find the kit folder to install/update." \
              "Não achei a pasta do kit pra instalar/atualizar.")"
    echo "$(t "Clone the repo and run the menu from inside it:" \
              "Clone o repo e rode o menu de dentro dele:")"
    echo "  git clone https://github.com/Liiipe10BR/pocketdev-kit"
    echo "  cd pocketdev-kit && sh pocketdev.sh"
    return 1
  fi
  # The install.sh menu still runs the show (profile, extras,
  # confirmation and dry-run). Here we just open the door — with no
  # argument, --menu forces the menu even without a detected terminal.
  [ $# -eq 0 ] && set -- --menu
  POCKETDEV_LANG="$UI_LANG" sh "$_dir/lib/install.sh" "$@"
}

# --- update check (weekly, quiet, never forced) ------------------------------
# State lives in ~/.config/pocketdev/update-check:
#   next_check=<epoch>   earliest next automatic check
#   latest=<version>     newest version seen on the last check
#   snooze_until=<epoch> "later" silence (also set before asking,
#                        so closing the terminal mid-question
#                        still buys a quiet week)
#   skipped=<version>    a version never to mention again
#   enabled=0|1          pocketdev update off|on
# The remote source is the VERSION file on the repo's main branch:
# one line, one tiny request, no telemetry. Forks can point
# POCKETDEV_UPDATE_URL at their own VERSION file. When a newer
# version shows up, the short patch notes next to it (WHATSNEW.txt,
# bilingual, at most 5 lines per language) are fetched too and
# cached in ~/.config/pocketdev/update-notes, so the question can
# show what changed. Notes are decoration: if fetching or matching
# them fails, the question appears without them, never blocked.
UPDATE_STATE="$CONFIG_DIR/update-check"
UPDATE_NOTES="$CONFIG_DIR/update-notes"
UPDATE_URL="${POCKETDEV_UPDATE_URL:-https://raw.githubusercontent.com/Liiipe10BR/pocketdev-kit/main/VERSION}"
case "$UPDATE_URL" in
  */VERSION) WHATSNEW_URL="${POCKETDEV_WHATSNEW_URL:-${UPDATE_URL%/VERSION}/WHATSNEW.txt}" ;;
  *) WHATSNEW_URL="${POCKETDEV_WHATSNEW_URL:-}" ;;
esac
UPD_NEXT=0; UPD_LATEST=""; UPD_SNOOZE=0; UPD_SKIPPED=""; UPD_ENABLED=1
UPD_FROM_MENU=0
WEEK_SECONDS=604800
DAY_SECONDS=86400

now_epoch() {
  _n=$(date +%s 2>/dev/null)
  case "$_n" in ''|*[!0-9]*) printf '0\n' ;; *) printf '%s\n' "$_n" ;; esac
}

valid_version() {
  printf '%s' "$1" | awk '/^[0-9]+\.[0-9]+\.[0-9]+$/ { ok = 1 } END { exit !ok }'
}

load_update_state() {
  UPD_NEXT=0; UPD_LATEST=""; UPD_SNOOZE=0; UPD_SKIPPED=""; UPD_ENABLED=1
  [ -r "$UPDATE_STATE" ] || return 0
  while IFS='=' read -r _k _v; do
    case "$_k" in
      next_check) case "$_v" in ''|*[!0-9]*) ;; *) UPD_NEXT="$_v" ;; esac ;;
      latest) valid_version "$_v" && UPD_LATEST="$_v" ;;
      snooze_until) case "$_v" in ''|*[!0-9]*) ;; *) UPD_SNOOZE="$_v" ;; esac ;;
      skipped) valid_version "$_v" && UPD_SKIPPED="$_v" ;;
      enabled) [ "$_v" = "0" ] && UPD_ENABLED=0 ;;
    esac
  done < "$UPDATE_STATE"
}

save_update_state() {
  mkdir -p "$CONFIG_DIR" 2>/dev/null || return 1
  _tmp="$UPDATE_STATE.tmp.$$"
  {
    printf 'next_check=%s\n' "$UPD_NEXT"
    printf 'latest=%s\n' "$UPD_LATEST"
    printf 'snooze_until=%s\n' "$UPD_SNOOZE"
    printf 'skipped=%s\n' "$UPD_SKIPPED"
    printf 'enabled=%s\n' "$UPD_ENABLED"
  } > "$_tmp" 2>/dev/null || { rm -f "$_tmp"; return 1; }
  mv -f "$_tmp" "$UPDATE_STATE" 2>/dev/null || { rm -f "$_tmp"; return 1; }
}

fetch_url() { # URL -> body on stdout, 3s cap, silence on failure
  if command -v curl >/dev/null 2>&1; then
    curl -fsS --connect-timeout 2 --max-time 3 "$1" 2>/dev/null
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- -T 3 "$1" 2>/dev/null
  else
    return 1
  fi
}

fetch_latest_version() {
  _raw=$(fetch_url "$UPDATE_URL" | head -n 1)
  _raw=$(printf '%s' "$_raw" | tr -d ' \t\r')
  valid_version "$_raw" || return 1
  printf '%s\n' "$_raw"
}

# Fetch the short patch notes for version $1 and cache them.
# The file must declare that exact version on its first line;
# anything else (offline, mismatch, junk) keeps the old cache,
# which the prompt then ignores for not matching. Never fails
# the check: notes are decoration, updating is not.
fetch_update_notes() {
  [ -n "$WHATSNEW_URL" ] || return 0
  _notes=$(fetch_url "$WHATSNEW_URL" | head -n 40) || return 0
  _first=$(printf '%s\n' "$_notes" | head -n 1 | tr -d ' \t\r')
  [ "$_first" = "version=$1" ] || return 0
  mkdir -p "$CONFIG_DIR" 2>/dev/null || return 0
  _tmp="$UPDATE_NOTES.tmp.$$"
  printf '%s\n' "$_notes" > "$_tmp" 2>/dev/null || { rm -f "$_tmp"; return 0; }
  mv -f "$_tmp" "$UPDATE_NOTES" 2>/dev/null || rm -f "$_tmp"
  return 0
}

# Print the cached notes for UPD_LATEST in the UI language, at
# most 5 bullets. Only "- " lines in the matching [en]/[pt]
# section print, control characters stripped, lines capped —
# remote text never gets to drive the terminal.
print_update_notes() {
  [ -r "$UPDATE_NOTES" ] || return 0
  _first=$(head -n 1 "$UPDATE_NOTES" | tr -d ' \t\r')
  [ "$_first" = "version=$UPD_LATEST" ] || return 0
  if [ "$UI_LANG" = "pt-BR" ]; then _want="[pt]"; else _want="[en]"; fi
  _in=0; _shown=0
  while IFS= read -r _line || [ -n "$_line" ]; do
    case "$_line" in
      '[en]'|'[pt]')
        if [ "$_line" = "$_want" ]; then _in=1; else _in=0; fi
        continue ;;
    esac
    [ "$_in" = "1" ] || continue
    case "$_line" in '- '*) ;; *) continue ;; esac
    [ "$_shown" -lt 5 ] || break
    _text=$(printf '%s' "${_line#- }" | tr -d '\000-\010\013-\037\177' | cut -c 1-76)
    [ -n "$_text" ] || continue
    printf '  %s•%s %s\n' "$C_CYAN" "$C_OFF" "$_text"
    _shown=$((_shown + 1))
  done < "$UPDATE_NOTES"
  if [ "$_shown" -gt 0 ]; then
    printf '  %s%s: https://github.com/Liiipe10BR/pocketdev-kit/blob/main/CHANGELOG.md%s\n' \
      "$C_DIM" "$(t "Full changelog" "Changelog completo")" "$C_OFF"
  fi
}

# check_for_update — the manual path (pocketdev update), in the
# foreground, right now:
#   0 = a newer version is available (UPD_LATEST)
#   1 = up to date · 2 = could not check
check_for_update() {
  load_update_state
  _now=$(now_epoch)
  _latest=$(fetch_latest_version) || return 2
  UPD_LATEST="$_latest"
  UPD_NEXT=$((_now + WEEK_SECONDS))
  if version_newer "$UPD_LATEST" "$VERSION"; then
    fetch_update_notes "$UPD_LATEST"
    # Silence first, question second: whatever happens next
    # (later, skip, update, Ctrl-C, dead battery), this version
    # is not mentioned again for a week.
    UPD_SNOOZE=$((_now + WEEK_SECONDS))
    save_update_state
    return 0
  fi
  UPD_SNOOZE=0
  save_update_state
  return 1
}

# The background worker: fetch once, save what was seen, say
# nothing. It reloads the state before writing, so a skip, a
# snooze or an "off" chosen while it was fetching is preserved.
# If Android kills it mid-fetch, nothing is corrupted — the
# claim written before spawning just retries tomorrow.
background_check() {
  _latest=$(fetch_latest_version) || return 0
  if version_newer "$_latest" "$VERSION"; then
    fetch_update_notes "$_latest"
  fi
  load_update_state
  [ "$UPD_ENABLED" = "1" ] || return 0
  UPD_LATEST="$_latest"
  UPD_NEXT=$(($(now_epoch) + WEEK_SECONDS))
  # Up to date: any old snooze was about an older version.
  version_newer "$UPD_LATEST" "$VERSION" || UPD_SNOOZE=0
  save_update_state
}

# Start the weekly check detached, if it is due. The slot is
# claimed (next_check = tomorrow) before spawning, so two menus
# opening at once never fetch twice, and a worker that dies or
# finds no network retries the next day, silently.
maybe_start_background_check() {
  [ -n "${POCKETDEV_NO_UPDATE_CHECK:-}" ] && return 0
  load_update_state
  [ "$UPD_ENABLED" = "1" ] || return 0
  _now=$(now_epoch)
  [ "$_now" -lt "$UPD_NEXT" ] && return 0
  UPD_NEXT=$((_now + DAY_SECONDS))
  save_update_state || return 0
  # HUP-proof: quitting the menu (or closing its terminal) must
  # not kill the check halfway; it finishes and saves quietly.
  ( trap '' HUP; background_check ) </dev/null >/dev/null 2>&1 &
}

# Apply the update the person just approved with "1". A git clone
# updates in place with a fast-forward-only pull (local changes
# stop everything — nothing is overwritten, ever), then the
# installer reapplies the kit keeping the saved profile/choices.
# A tarball copy is never replaced behind the person's back: it
# gets the manual path printed instead.
do_update_now() {
  _dir=$(kit_dir)
  if [ -z "$_dir" ]; then
    echo "$(t "Could not find the kit folder to update." \
              "Não achei a pasta do kit pra atualizar.")"
    echo "  git clone https://github.com/Liiipe10BR/pocketdev-kit"
    echo "  cd pocketdev-kit && sh pocketdev.sh"
    return 1
  fi
  if [ ! -d "$_dir/.git" ] || ! command -v git >/dev/null 2>&1; then
    echo "$(t "This copy was not cloned with git, so I will not replace its folder for you." \
              "Esta cópia não foi clonada com git, então não vou substituir a pasta por você.")"
    echo "$(t "Download the new tarball, look at it, then run it:" \
              "Baixe o tarball novo, dê uma olhada, e só então rode:")"
    echo "  cd ~"
    echo "  curl -L https://github.com/Liiipe10BR/pocketdev-kit/archive/refs/heads/main.tar.gz -o pocketdev.tar.gz"
    echo "  tar xzf pocketdev.tar.gz"
    echo "  cd pocketdev-kit-main && sh pocketdev.sh"
    echo "$(t "Then pick item 3 (update) in the menu. Your configs and backups stay where they are." \
              "Depois escolha o item 3 (atualizar) no menu. Suas configs e backups ficam onde estão.")"
    return 0
  fi
  if [ -n "$(git -C "$_dir" status --porcelain 2>/dev/null)" ]; then
    echo "$(t "The kit folder has local changes, so I stopped before touching anything:" \
              "A pasta do kit tem alterações locais, então parei antes de mexer em qualquer coisa:")"
    echo "  $_dir"
    echo "$(t "Commit, stash or remove them, then run: pocketdev update" \
              "Faça commit, stash ou remova, e rode de novo: pocketdev update")"
    return 1
  fi
  echo "$(t "Downloading PocketDev Kit v$UPD_LATEST..." \
            "Baixando o PocketDev Kit v$UPD_LATEST...")"
  if ! git -C "$_dir" pull --ff-only origin main; then
    echo "$(t "The download did not go through (offline, or the clone diverged). Nothing was changed." \
              "O download não foi (sem internet, ou o clone divergiu). Nada foi alterado.")" >&2
    echo "$(t "Try again anytime with: pocketdev update" \
              "Tente de novo quando quiser: pocketdev update")" >&2
    return 1
  fi
  _new=$(sed -n 's/^VERSION="\([0-9][0-9.]*\)".*/\1/p' "$_dir/pocketdev.sh" | head -n 1)
  if [ -z "$_new" ] || ! version_newer "$_new" "$VERSION"; then
    echo "$(t "The kit folder is already at v${_new:-$VERSION}; nothing newer to apply." \
              "A pasta do kit já está na v${_new:-$VERSION}; nada mais novo pra aplicar.")"
    return 1
  fi
  _profile=""
  [ -r "$CONFIG_DIR/profile" ] && _profile=$(head -n 1 "$CONFIG_DIR/profile")
  case "$_profile" in
    ai|full|essential|raiz|vibe|ambos)
      set -- --yes --profile "$_profile"
      # Vibe code is saved as "essential"; if OpenCode is here,
      # it was part of the deal, so keep it in the update.
      if [ "$_profile" != "ai" ] && [ "$_profile" != "ambos" ] \
         && command -v opencode >/dev/null 2>&1; then
        set -- "$@" --with-opencode
      fi
      POCKETDEV_LANG="$UI_LANG" sh "$_dir/lib/install.sh" "$@"
      ;;
    *)
      POCKETDEV_LANG="$UI_LANG" sh "$_dir/lib/install.sh" --menu
      ;;
  esac
  _st=$?
  if [ "$_st" -ne 0 ]; then
    echo "$(t "The update did not finish. Your previous setup and backups are untouched; item 3 in the menu retries it." \
              "A atualização não terminou. Seu setup anterior e seus backups estão intactos; o item 3 do menu tenta de novo.")" >&2
    return 1
  fi
  load_update_state
  UPD_LATEST="$_new"; UPD_SKIPPED=""; UPD_SNOOZE=0
  UPD_NEXT=$(($(now_epoch) + WEEK_SECONDS))
  save_update_state
  echo "$(t "Updated to PocketDev Kit v$_new. With or without a PC, no excuses." \
            "Atualizado pro PocketDev Kit v$_new. Com ou sem PC, sem desculpa.")"
  if [ "$UPD_FROM_MENU" = "1" ]; then
    # Reopen on the new version instead of lingering in the old
    # menu process (the installer already swapped ~/bin).
    if [ -x "$HOME/bin/pocketdev" ]; then exec "$HOME/bin/pocketdev"; fi
    exec sh "$0"
  fi
  return 0
}

# The one question, asked at most once a week. Enter, q, an
# invalid key and Ctrl-D all mean "later" — updating takes a
# deliberate "1", never an accident.
prompt_update() {
  _dir=$(kit_dir)
  printf '\n%s✦ %s%s\n' "$C_CYAN$C_BOLD" \
    "$(t "New version available: v$UPD_LATEST (you are on v$VERSION)" \
         "Nova versão disponível: v$UPD_LATEST (você está na v$VERSION)")" \
    "$C_OFF"
  print_update_notes
  if [ -n "$_dir" ] && [ -d "$_dir/.git" ]; then
    printf '  %s1%s) %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "Update now (keeps your profile and choices)" \
           "Atualizar agora (mantém seu perfil e suas escolhas)")"
  else
    printf '  %s1%s) %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "Show me how to update" "Ver como atualizar")"
  fi
  printf '  %s2%s) %s\n' "$C_GREEN" "$C_OFF" \
    "$(t "Later (I will ask again in a week, not before)" \
         "Depois (pergunto de novo em uma semana, não antes)")"
  printf '  %s3%s) %s\n' "$C_GREEN" "$C_OFF" \
    "$(t "Skip v$UPD_LATEST (never mention this version again)" \
         "Pular a v$UPD_LATEST (nunca mencionar esta versão de novo)")"
  printf '%s [1/2/3] (Enter = 2): ' "$(t "Choose" "Escolha")"
  if ! read_choice; then CHOICE="2"; fi
  case "$CHOICE" in
    1)
      echo ""
      do_update_now
      return $?
      ;;
    3)
      load_update_state
      UPD_SKIPPED="$UPD_LATEST"
      save_update_state
      echo "$(t "Ok — v$UPD_LATEST will not be mentioned again." \
                "Beleza — a v$UPD_LATEST não vai ser mencionada de novo.")"
      ;;
    *)
      load_update_state
      UPD_SNOOZE=$(($(now_epoch) + WEEK_SECONDS))
      save_update_state
      echo "$(t "Ok, later. No reminders until next week." \
                "Beleza, depois. Sem lembrete até a semana que vem.")"
      ;;
  esac
  return 0
}

# Automatic path: only when the menu opens, only for an installed
# kit, only on a real terminal — and the menu never waits for the
# network. If a previous background check already saved a newer
# version, the question is asked now, from the cache, with no
# fetch. Then, if the weekly check is due, it starts detached
# for next time. The notice stays on screen above the menu
# instead of being cleared away.
maybe_prompt_update() {
  [ -t 0 ] && [ -t 1 ] || return 0
  is_installed || return 0
  [ -n "${POCKETDEV_NO_UPDATE_CHECK:-}" ] && return 0
  load_update_state
  _now=$(now_epoch)
  if [ "$UPD_ENABLED" = "1" ] && [ -n "$UPD_LATEST" ] \
     && [ "$UPD_LATEST" != "$UPD_SKIPPED" ] \
     && [ "$_now" -ge "$UPD_SNOOZE" ] \
     && version_newer "$UPD_LATEST" "$VERSION"; then
    # Silence first, question second: whatever happens next
    # (later, skip, update, Ctrl-C, dead battery), this version
    # is not mentioned again for a week.
    UPD_SNOOZE=$((_now + WEEK_SECONDS))
    save_update_state
    UPD_FROM_MENU=1
    clear_screen
    prompt_update
    UPD_FROM_MENU=0
    _keep_screen=1
  fi
  maybe_start_background_check
}

do_update_command() {
  case "${1:-}" in
    off|desligar)
      load_update_state
      UPD_ENABLED=0
      save_update_state
      echo "$(t "Weekly update check off. Manual check still works: pocketdev update" \
                "Checagem semanal de atualização desligada. A manual continua: pocketdev update")"
      return 0
      ;;
    on|ligar)
      load_update_state
      UPD_ENABLED=1
      UPD_NEXT=0
      save_update_state
      echo "$(t "Weekly update check on (background, at most once a week when the menu opens; the question appears on the next open)." \
                "Checagem semanal de atualização ligada (em segundo plano, no máximo 1 vez por semana ao abrir o menu; a pergunta aparece na próxima abertura).")"
      return 0
      ;;
    "")
      check_for_update
      _st=$?
      case "$_st" in
        0)
          if [ -t 0 ] && [ -t 1 ]; then
            prompt_update
            return $?
          fi
          echo "$(t "New version available: v$UPD_LATEST (you are on v$VERSION). Run pocketdev update in a terminal to install it." \
                    "Nova versão disponível: v$UPD_LATEST (você está na v$VERSION). Rode pocketdev update num terminal pra instalar.")"
          print_update_notes
          return 0
          ;;
        1)
          echo "$(t "You are up to date: PocketDev Kit v$VERSION." \
                    "Você está atualizado: PocketDev Kit v$VERSION.")"
          return 0
          ;;
        *)
          echo "$(t "Could not check for updates (offline?). Nothing was changed." \
                    "Não consegui checar atualização (sem internet?). Nada foi alterado.")" >&2
          return 1
          ;;
      esac
      ;;
    *)
      echo "$(t "Unknown option" "Opção desconhecida"): $1 (use: pocketdev update [off|on])" >&2
      return 2
      ;;
  esac
}

do_restore() {
  _tool=$(find_tool restore.sh pocketdev-restore)
  if [ -z "$_tool" ]; then
    echo "$(t "Restore not found. Install the kit first from the menu." \
              "Restore não encontrado. Instale o kit primeiro pelo menu.")"
    return 1
  fi
  [ $# -eq 0 ] && set -- --menu
  POCKETDEV_LANG="$UI_LANG" sh "$_tool" "$@"
}

do_uninstall() {
  # Prefer the repo's lib/uninstall.sh: only it can compare your
  # configs with the kit's and remove just the identical ones.
  _dir=$(kit_dir)
  if [ -n "$_dir" ]; then _tool="$_dir/lib/uninstall.sh";
  else _tool=$(find_tool uninstall.sh pocketdev-uninstall); fi
  if [ -z "$_tool" ]; then
    echo "$(t "Uninstaller not found — the kit does not look installed." \
              "Desinstalador não encontrado — o kit não parece instalado.")"
    return 1
  fi
  printf '%s%s%s %s\n\n' "$C_RED" "$(t "Danger zone:" "Zona de perigo:")" "$C_OFF" \
    "$(t "the uninstaller opens its own menu and asks for confirmation." \
         "o desinstalador abre o menu dele e pede confirmação.")"
  POCKETDEV_LANG="$UI_LANG" sh "$_tool" --menu "$@"
}

do_help() {
  _dir=$(kit_dir)
  if [ -n "$_dir" ] && [ "$UI_LANG" = "en" ] && [ -f "$_dir/CHEATSHEET.en.md" ]; then
    cat "$_dir/CHEATSHEET.en.md"
  elif [ -n "$_dir" ] && [ -f "$_dir/CHEATSHEET.md" ]; then
    cat "$_dir/CHEATSHEET.md"
  elif [ "$UI_LANG" = "pt-BR" ]; then
    cat <<'EOF'
PocketDev — atalhos do dia a dia
  pocketdev (ou pd)    menu central (este)
  dev [pasta]          sessão tmux (janelas do preset escolhido)
  doctor               diagnóstico do setup
  pocketdev lang       trocar o idioma (en/pt)
  pd-restore           voltar configs de um backup
  pd-uninstall         remover o kit (dry-run por padrão)
EOF
  else
    cat <<'EOF'
PocketDev — everyday shortcuts
  pocketdev (or pd)    central menu (this one)
  dev [folder]         tmux session (windows from your preset)
  doctor               setup diagnostic
  pocketdev lang       change the language (en/pt)
  pd-restore           restore configs from a backup
  pd-uninstall         remove the kit (dry-run by default)
EOF
  fi
}

usage() {
  if [ "$UI_LANG" = "pt-BR" ]; then
    cat <<EOF
PocketDev v$VERSION — menu central do PocketDev Kit

Uso:
  pocketdev (ou pd)         abre o menu
  pocketdev session [pasta] inicia/continua a sessão tmux
  pocketdev doctor          diagnóstico do setup
  pocketdev install         instala / atualiza / muda o perfil
  pocketdev restore         restaura configs de um backup
  pocketdev update          checa se tem versão nova agora
  pocketdev update off|on   desliga/liga a checagem semanal
  pocketdev lang [en|pt]    mostra ou troca o idioma
  pocketdev uninstall       remove o kit (com confirmação)
  pocketdev help            cheatsheet de atalhos
EOF
  else
    cat <<EOF
PocketDev v$VERSION — central menu of the PocketDev Kit

Usage:
  pocketdev (or pd)          open the menu
  pocketdev session [folder] start/continue the tmux session
  pocketdev doctor           setup diagnostic
  pocketdev install          install / update / change profile
  pocketdev restore          restore configs from a backup
  pocketdev update           check for a new version now
  pocketdev update off|on    turn the weekly check off/on
  pocketdev lang [en|pt]     show or change the language
  pocketdev uninstall        remove the kit (with confirmation)
  pocketdev help             shortcut cheatsheet
EOF
  fi
}

do_lang() {
  if [ $# -eq 0 ]; then
    echo "$(t "Language" "Idioma"): $(lang_name "$UI_LANG")"
    echo "$(t "Change it in the menu or with: pocketdev lang en|pt" \
              "Troque no menu ou com: pocketdev lang en|pt")"
    return 0
  fi
  _new=$(normalize_lang "$1") || {
    echo "$(t "Unknown language: $1 (use en or pt)" \
              "Idioma desconhecido: $1 (use en ou pt)")" >&2
    return 2
  }
  save_lang "$_new"
  echo "$(t "Language saved: English." "Idioma salvo: Português (Brasil).")"
}

# --- direct shortcuts: pocketdev doctor, pocketdev session ~/project, ... ----

case "${1:-}" in
  session|dev)   shift; do_session "$@"; exit $? ;;
  doctor)        shift; do_doctor "$@"; exit $? ;;
  install)       shift; do_install "$@"; exit $? ;;
  restore)       shift; do_restore "$@"; exit $? ;;
  update|atualizar) shift; do_update_command "$@"; exit $? ;;
  uninstall)     shift; do_uninstall "$@"; exit $? ;;
  lang|language|idioma) shift; do_lang "$@"; exit $? ;;
  help|cheatsheet) do_help; exit 0 ;;
  -h|--help)     usage; exit 0 ;;
  "")            ;; # no argument: menu
  *) echo "$(t "Unknown command" "Comando desconhecido"): $1" >&2; usage >&2; exit 2 ;;
esac

# --- menu ---------------------------------------------------------------------

self_update_menu "$@"
ensure_language
maybe_prompt_update

while :; do
  BACKUPS=$(backup_count)

  if [ -n "${_keep_screen:-}" ]; then _keep_screen=""; else clear_screen; fi
  if [ -n "${POCKETDEV_SELF_UPDATED:-}" ] && [ "$POCKETDEV_SELF_UPDATED" != "1" ]; then
    printf '%s\n' "$(t "Menu updated to v$POCKETDEV_SELF_UPDATED (from the kit folder)." \
                       "Menu atualizado pra v$POCKETDEV_SELF_UPDATED (da pasta do kit).")"
    POCKETDEV_SELF_UPDATED=1
  fi
  printf '\n'
  draw_header 2
  if [ -z "${_lamp_intro_done:-}" ]; then
    _lamp_intro_done=1
    lamp_intro
  fi
  printf '\n\n'

  if is_installed; then
    if session_active; then
      _sess_preset=""
      if [ -r "$CONFIG_DIR/choices" ]; then
        while IFS='=' read -r _k _v; do
          [ "$_k" = "session" ] && _sess_preset="$_v"
        done < "$CONFIG_DIR/choices"
      fi
      case "$_sess_preset" in
        lean) _sess_windows="agent|editor|dev" ;;
        noai) _sess_windows="editor|files|dev|git" ;;
        code) _sess_windows="editor|dev" ;;
        *) _sess_windows="agent|editor|files|dev|git" ;;
      esac
      SESSION_LABEL=$(t "Continue the tmux session ($_sess_windows)" \
                        "Continuar a sessão tmux ($_sess_windows)")
    else
      SESSION_LABEL="$(t "Start the tmux session in" "Iniciar a sessão tmux em") $(short_path)"
    fi
    printf '  %s1%s) %s\n' "$C_GREEN" "$C_OFF" "$SESSION_LABEL"
    printf '  %s2%s) Doctor — %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "setup diagnostic" "diagnóstico do setup")"
    printf '  %s3%s) %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "Update / change profile or choices" "Atualizar / mudar perfil ou escolhas")"
    printf '  %s4%s) Restore — %s (%s)\n' "$C_GREEN" "$C_OFF" \
      "$(t "restore configs from a backup" "voltar configs de um backup")" "$BACKUPS"
    printf '  %s5%s) %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "Help — shortcut cheatsheet" "Ajuda — cheatsheet de atalhos")"
    printf '  %s6%s) %s: %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "Language" "Idioma")" "$(lang_name "$UI_LANG")"
    printf '  %s7%s) %s%s%s\n' "$C_RED" "$C_OFF" "$C_RED" \
      "$(t "Uninstall the kit" "Desinstalar o kit")" "$C_OFF"
    printf '  %sq%s) %s\n\n' "$C_DIM" "$C_OFF" "$(t "Quit" "Sair")"
    printf '%s [1-7/q] (Enter = 1): ' "$(t "Choose" "Escolha")"
    DEFAULT_CHOICE="1"
    _cols=$(tput cols 2>/dev/null) || _cols=0
    case "$_cols" in ''|*[!0-9]*|0) LAMP_ROWS=0 ;;
      *) _llen=$(printf '%s' "$SESSION_LABEL" | wc -m)
         LAMP_ROWS=$((12 + (5 + _llen - 1) / _cols)) ;;
    esac
  else
    # Before installing, only what makes sense: no session, Doctor
    # or uninstall for someone who does not have the kit yet.
    printf '  %s1%s) %s\n' "$C_GREEN" "$C_OFF" \
      "$(t "Install the PocketDev Kit" "Instalar o PocketDev Kit")"
    _n=1
    if [ "$BACKUPS" -gt 0 ]; then
      _n=$((_n + 1)); RESTORE_NUM="$_n"
      printf '  %s%s%s) Restore — %s (%s)\n' "$C_GREEN" "$_n" "$C_OFF" \
        "$(t "restore configs from a backup" "voltar configs de um backup")" "$BACKUPS"
    else
      RESTORE_NUM=""
    fi
    _n=$((_n + 1)); HELP_NUM="$_n"
    printf '  %s%s%s) %s\n' "$C_GREEN" "$_n" "$C_OFF" \
      "$(t "Help — what is this?" "Ajuda — o que é isso?")"
    _n=$((_n + 1)); LANG_NUM="$_n"
    printf '  %s%s%s) %s: %s\n' "$C_GREEN" "$_n" "$C_OFF" \
      "$(t "Language" "Idioma")" "$(lang_name "$UI_LANG")"
    printf '  %sq%s) %s\n\n' "$C_DIM" "$C_OFF" "$(t "Quit" "Sair")"
    printf '%s [1-%s/q] (Enter = 1): ' "$(t "Choose" "Escolha")" "$_n"
    DEFAULT_CHOICE="1"
    if [ -n "$RESTORE_NUM" ]; then LAMP_ROWS=9; else LAMP_ROWS=8; fi
  fi

  trap 'stop_lamp_animator; restore_stty; exit 130' INT
  trap 'stop_lamp_animator; restore_stty; exit 143' TERM
  [ "${LAMP_ROWS:-0}" -gt 0 ] && start_lamp_animator "$LAMP_ROWS"
  read_choice; _read_st=$?
  stop_lamp_animator
  trap - INT TERM
  [ "$_read_st" -ne 0 ] && { echo ""; break; }   # EOF (Ctrl-D)
  [ -z "$CHOICE" ] && CHOICE="$DEFAULT_CHOICE"

  if ! is_installed; then
    case "$CHOICE" in
      1|i|install)
        clear_screen; do_install; _st=$?; pause || break
        [ "$_st" -eq 0 ] && restart_menu ;;
      "$RESTORE_NUM"|r|restore)
        if [ -n "$RESTORE_NUM" ]; then clear_screen; do_restore; pause || break;
        else _keep_screen=1; printf '%s%s: %s%s\n' "$C_RED" "$(t "Invalid option" "Opção inválida")" "$CHOICE" "$C_OFF"; fi ;;
      "$HELP_NUM"|h|help)
        clear_screen; do_help; pause || break ;;
      "$LANG_NUM"|l|lang|language|idioma)
        choose_language change || true ;;
      q|Q|sair|exit|quit)
        clear_screen
        echo "$(t "See you soon. With or without a PC, no excuses." \
                  "Até mais. Com ou sem PC, sem desculpa.")"
        break ;;
      *)
        _keep_screen=1
        printf '%s%s: %s%s\n' "$C_RED" "$(t "Invalid option" "Opção inválida")" "$CHOICE" "$C_OFF" ;;
    esac
    continue
  fi

  case "$CHOICE" in
    1|s|session)
      clear_screen; do_session || pause || break
      ;;  # detaching from the session returns straight to the menu
    2|d|doctor)
      clear_screen; do_doctor; pause || break ;;
    3|i|install)
      clear_screen; do_install; _st=$?; pause || break
      [ "$_st" -eq 0 ] && restart_menu ;;
    4|r|restore)
      clear_screen; do_restore; pause || break ;;
    5|h|help)
      clear_screen; do_help; pause || break ;;
    6|l|lang|language|idioma)
      choose_language change || true ;;
    7|u|uninstall)
      clear_screen; do_uninstall
      # If it uninstalled, this menu may not even exist anymore: end here.
      echo ""; echo "$(t "Menu closed. To come back, just run the install again." \
                         "Menu encerrado. Pra voltar, é só rodar o install de novo.")"
      break ;;
    q|Q|sair|exit|quit)
      clear_screen
      echo "$(t "See you soon. With or without a PC, no excuses." \
                "Até mais. Com ou sem PC, sem desculpa.")"
      break ;;
    *)
      _keep_screen=1
      printf '%s%s: %s%s\n' "$C_RED" "$(t "Invalid option" "Opção inválida")" "$CHOICE" "$C_OFF" ;;
  esac
done
