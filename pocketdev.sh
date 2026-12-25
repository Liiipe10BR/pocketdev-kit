#!/bin/sh
# PocketDev — central menu of the PocketDev Kit v0.5.2.
# PocketDev — menu central do PocketDev Kit v0.5.2.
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
VERSION="0.5.2"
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
else
  C_CYAN=""; C_GREEN=""; C_RED=""; C_DIM=""; C_BOLD=""; C_OFF=""
fi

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

is_installed() {
  [ -r "$CONFIG_DIR/profile" ] || [ -f "$HOME/bin/pocketdev-doctor" ]
}

profile_name() {
  if [ -r "$CONFIG_DIR/profile" ]; then
    # install.sh saves the technical profile; the menu shows the
    # human name. Profile names stay the same in both languages.
    case "$(head -n 1 "$CONFIG_DIR/profile")" in
      ai|ambos) printf '%s\n' "Dev + AI" ;;
      full|raiz) printf '%s\n' "Dev raiz" ;;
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
  dev [pasta]          sessão tmux: agent | editor | files | dev | git
  doctor               diagnóstico do setup
  pocketdev lang       trocar o idioma (en/pt)
  pd-restore           voltar configs de um backup
  pd-uninstall         remover o kit (dry-run por padrão)
EOF
  else
    cat <<'EOF'
PocketDev — everyday shortcuts
  pocketdev (or pd)    central menu (this one)
  dev [folder]         tmux session: agent | editor | files | dev | git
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
  uninstall)     shift; do_uninstall "$@"; exit $? ;;
  lang|language|idioma) shift; do_lang "$@"; exit $? ;;
  help|cheatsheet) do_help; exit 0 ;;
  -h|--help)     usage; exit 0 ;;
  "")            ;; # no argument: menu
  *) echo "$(t "Unknown command" "Comando desconhecido"): $1" >&2; usage >&2; exit 2 ;;
esac

# --- menu ---------------------------------------------------------------------

ensure_language

while :; do
  BACKUPS=$(backup_count)

  printf '\n%s┌─ PocketDev Kit v%s ─────────────────────────%s\n' "$C_CYAN" "$VERSION" "$C_OFF"
  if is_installed; then
    printf '%s│%s  %s: %s%s%s   backups: %s\n' "$C_CYAN" "$C_OFF" \
      "$(t "profile" "perfil")" "$C_BOLD" "$(profile_name)" "$C_OFF" "$BACKUPS"
    _sum=$(choices_summary)
    [ -n "$_sum" ] && printf '%s│%s  %s%s%s\n' "$C_CYAN" "$C_OFF" "$C_DIM" "$_sum" "$C_OFF"
  else
    printf '%s│%s  %s\n' "$C_CYAN" "$C_OFF" \
      "$(t "First time here? Let's install." "Primeira vez por aqui? Vamos instalar.")"
    [ "$BACKUPS" -gt 0 ] && printf '%s│%s  %s %s\n' "$C_CYAN" "$C_OFF" "$BACKUPS" \
      "$(t "backup(s) of old configs saved" "backup(s) de configs antigas guardado(s)")"
  fi
  printf '%s└──────────────────────────────────────────────%s\n\n' "$C_CYAN" "$C_OFF"

  if is_installed; then
    if session_active; then
      SESSION_LABEL=$(t "Continue the tmux session (agent | editor | files | dev | git)" \
                        "Continuar a sessão tmux (agent | editor | files | dev | git)")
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
  fi

  read -r CHOICE || { echo ""; break; }   # EOF (Ctrl-D): leave without hanging
  [ -z "$CHOICE" ] && CHOICE="$DEFAULT_CHOICE"

  if ! is_installed; then
    case "$CHOICE" in
      1|i|install)
        echo ""; do_install; _st=$?; pause || break
        [ "$_st" -eq 0 ] && restart_menu ;;
      "$RESTORE_NUM"|r|restore)
        if [ -n "$RESTORE_NUM" ]; then echo ""; do_restore; pause || break;
        else printf '%s%s: %s%s\n' "$C_RED" "$(t "Invalid option" "Opção inválida")" "$CHOICE" "$C_OFF"; fi ;;
      "$HELP_NUM"|h|help)
        echo ""; do_help; pause || break ;;
      "$LANG_NUM"|l|lang|language|idioma)
        choose_language change || true ;;
      q|Q|sair|exit|quit)
        echo "$(t "See you soon. With or without a PC, no excuses." \
                  "Até mais. Com ou sem PC, sem desculpa.")"
        break ;;
      *)
        printf '%s%s: %s%s\n' "$C_RED" "$(t "Invalid option" "Opção inválida")" "$CHOICE" "$C_OFF" ;;
    esac
    continue
  fi

  case "$CHOICE" in
    1|s|session)
      do_session || pause || break
      ;;  # detaching from the session returns straight to the menu
    2|d|doctor)
      echo ""; do_doctor; pause || break ;;
    3|i|install)
      echo ""; do_install; _st=$?; pause || break
      [ "$_st" -eq 0 ] && restart_menu ;;
    4|r|restore)
      echo ""; do_restore; pause || break ;;
    5|h|help)
      echo ""; do_help; pause || break ;;
    6|l|lang|language|idioma)
      choose_language change || true ;;
    7|u|uninstall)
      echo ""; do_uninstall
      # If it uninstalled, this menu may not even exist anymore: end here.
      echo ""; echo "$(t "Menu closed. To come back, just run the install again." \
                         "Menu encerrado. Pra voltar, é só rodar o install de novo.")"
      break ;;
    q|Q|sair|exit|quit)
      echo "$(t "See you soon. With or without a PC, no excuses." \
                "Até mais. Com ou sem PC, sem desculpa.")"
      break ;;
    *)
      printf '%s%s: %s%s\n' "$C_RED" "$(t "Invalid option" "Opção inválida")" "$CHOICE" "$C_OFF" ;;
  esac
done
