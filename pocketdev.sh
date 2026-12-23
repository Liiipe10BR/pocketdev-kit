#!/bin/sh
# PocketDev — menu central do PocketDev Kit v0.5.0.
#
# Um comando só pra tudo, sem juntar o código num script gigante:
# este menu só chama os scripts que já existem (install, doctor,
# session, restore, uninstall), que continuam funcionando sozinhos,
# com as mesmas flags, dry-run e confirmações de sempre.
#
# Uso:
#   sh pocketdev.sh                 # menu interativo (no repo)
#   pocketdev                       # menu interativo (depois de instalado)
#   pocketdev session [pasta]       # atalhos diretos, sem menu:
#   pocketdev doctor|install|restore|uninstall|help
#
# Onde ele procura cada ferramenta, nesta ordem:
#   1. em lib/ ao lado dele (modo repo: lib/install.sh, lib/doctor.sh, ...)
#   2. em lib/ da pasta do kit gravada (menu instalado, repo presente)
#   3. em ~/bin (modo instalado: pocketdev-doctor, pocketdev-session, ...)
# O install é a exceção: ele precisa do repo (configs), então no modo
# instalado o menu lê o caminho salvo em ~/.config/pocketdev/kit-dir
# (gravado pelo install.sh a cada instalação/atualização).

set -u
VERSION="0.5.0"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CONFIG_DIR="$HOME/.config/pocketdev"

# Cores só em terminal de verdade e sem NO_COLOR (celular fraco agradece).
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  C_CYAN=$(printf '\033[36m'); C_GREEN=$(printf '\033[32m')
  C_RED=$(printf '\033[31m');  C_DIM=$(printf '\033[2m')
  C_BOLD=$(printf '\033[1m');  C_OFF=$(printf '\033[0m')
else
  C_CYAN=""; C_GREEN=""; C_RED=""; C_DIM=""; C_BOLD=""; C_OFF=""
fi

# find_tool NOME_NO_REPO NOME_INSTALADO -> imprime o caminho ou nada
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
    # O install grava o perfil técnico; o menu mostra o nome humano.
    case "$(head -n 1 "$CONFIG_DIR/profile")" in
      ai|ambos) printf '%s\n' "Dev + AI" ;;
      full|raiz) printf '%s\n' "Dev raiz" ;;
      essential|vibe) printf '%s\n' "Vibe code" ;;
      *) head -n 1 "$CONFIG_DIR/profile" ;;
    esac
  elif is_installed; then
    printf '%s\n' "instalado (perfil não registrado)"
  else
    printf '%s\n' "não instalado"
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

pause() {
  printf '\n%sEnter pra voltar ao menu...%s ' "$C_DIM" "$C_OFF"
  read -r _x || return 1
}

# --- ações (cada uma chama o script dono da tarefa) --------------------------

do_session() {
  _tool=$(find_tool session.sh pocketdev-session)
  if [ -z "$_tool" ]; then
    echo "Sessão não encontrada. Instale o kit primeiro pelo menu."
    return 1
  fi
  # Sem pasta informada, a sessão abre onde a pessoa está agora.
  sh "$_tool" "${1:-$PWD}"
}

do_doctor() {
  _tool=$(find_tool doctor.sh pocketdev-doctor)
  if [ -z "$_tool" ]; then
    echo "Doctor não encontrado. Instale o kit primeiro pelo menu."
    return 1
  fi
  sh "$_tool" "$@"
}

do_install() {
  _dir=$(kit_dir)
  if [ -z "$_dir" ]; then
    echo "Não achei a pasta do kit pra instalar/atualizar."
    echo "Clone o repo e rode o menu de dentro dele:"
    echo "  git clone https://github.com/Liiipe10BR/pocketdev-kit"
    echo "  cd pocketdev-kit && sh pocketdev.sh"
    return 1
  fi
  # O menu do próprio install.sh continua mandando (perfil, extras,
  # confirmação e dry-run). Aqui a gente só abre a porta — sem
  # argumento, --menu garante o menu mesmo sem terminal detectado.
  [ $# -eq 0 ] && set -- --menu
  sh "$_dir/lib/install.sh" "$@"
}

do_restore() {
  _tool=$(find_tool restore.sh pocketdev-restore)
  if [ -z "$_tool" ]; then
    echo "Restore não encontrado. Instale o kit primeiro pelo menu."
    return 1
  fi
  [ $# -eq 0 ] && set -- --menu
  sh "$_tool" "$@"
}

do_uninstall() {
  # Prefere o lib/uninstall.sh do repo: só ele consegue comparar suas
  # configs com as do kit pra apagar só as idênticas.
  _dir=$(kit_dir)
  if [ -n "$_dir" ]; then _tool="$_dir/lib/uninstall.sh";
  else _tool=$(find_tool uninstall.sh pocketdev-uninstall); fi
  if [ -z "$_tool" ]; then
    echo "Desinstalador não encontrado — o kit não parece instalado."
    return 1
  fi
  printf '%sZona de perigo:%s o desinstalador abre o menu dele e pede confirmação.\n\n' "$C_RED" "$C_OFF"
  sh "$_tool" --menu "$@"
}

do_help() {
  _dir=$(kit_dir)
  if [ -n "$_dir" ] && [ -f "$_dir/CHEATSHEET.md" ]; then
    cat "$_dir/CHEATSHEET.md"
  else
    cat <<'EOF'
PocketDev — atalhos do dia a dia
  pocketdev (ou pd)    menu central (este)
  dev [pasta]          sessão tmux: agent | editor | files | dev | git
  doctor               diagnóstico do setup
  pd-restore           voltar configs de um backup
  pd-uninstall         remover o kit (dry-run por padrão)
EOF
  fi
}

usage() {
  cat <<EOF
PocketDev v$VERSION — menu central do PocketDev Kit

Uso:
  pocketdev (ou pd)         abre o menu
  pocketdev session [pasta] inicia/continua a sessão tmux
  pocketdev doctor          diagnóstico do setup
  pocketdev install         instala / atualiza / muda o perfil
  pocketdev restore         restaura configs de um backup
  pocketdev uninstall       remove o kit (com confirmação)
  pocketdev help            cheatsheet de atalhos
EOF
}

# --- atalhos diretos: pocketdev doctor, pocketdev session ~/projeto, ... ----

case "${1:-}" in
  session|dev)   shift; do_session "$@"; exit $? ;;
  doctor)        shift; do_doctor "$@"; exit $? ;;
  install)       shift; do_install "$@"; exit $? ;;
  restore)       shift; do_restore "$@"; exit $? ;;
  uninstall)     shift; do_uninstall "$@"; exit $? ;;
  help|cheatsheet) do_help; exit 0 ;;
  -h|--help)     usage; exit 0 ;;
  "")            ;; # sem argumento: menu
  *) echo "Comando desconhecido: $1" >&2; usage >&2; exit 2 ;;
esac

# --- menu ---------------------------------------------------------------------

while :; do
  BACKUPS=$(backup_count)

  printf '\n%s┌─ PocketDev Kit v%s ─────────────────────────%s\n' "$C_CYAN" "$VERSION" "$C_OFF"
  if is_installed; then
    printf '%s│%s  perfil: %s%s%s   backups: %s\n' "$C_CYAN" "$C_OFF" "$C_BOLD" "$(profile_name)" "$C_OFF" "$BACKUPS"
    _sum=$(choices_summary)
    [ -n "$_sum" ] && printf '%s│%s  %s%s%s\n' "$C_CYAN" "$C_OFF" "$C_DIM" "$_sum" "$C_OFF"
  else
    printf '%s│%s  Primeira vez por aqui? Vamos instalar.\n' "$C_CYAN" "$C_OFF"
    [ "$BACKUPS" -gt 0 ] && printf '%s│%s  %s backup(s) de configs antigas guardado(s)\n' "$C_CYAN" "$C_OFF" "$BACKUPS"
  fi
  printf '%s└──────────────────────────────────────────────%s\n\n' "$C_CYAN" "$C_OFF"

  if is_installed; then
    if session_active; then
      SESSION_LABEL="Continuar a sessão tmux (agent | editor | files | dev | git)"
    else
      SESSION_LABEL="Iniciar a sessão tmux em $(short_path)"
    fi
    printf '  %s1%s) %s\n' "$C_GREEN" "$C_OFF" "$SESSION_LABEL"
    printf '  %s2%s) Doctor — diagnóstico do setup\n' "$C_GREEN" "$C_OFF"
    printf '  %s3%s) Atualizar / mudar perfil ou escolhas\n' "$C_GREEN" "$C_OFF"
    printf '  %s4%s) Restore — voltar configs de um backup (%s)\n' "$C_GREEN" "$C_OFF" "$BACKUPS"
    printf '  %s5%s) Ajuda — cheatsheet de atalhos\n' "$C_GREEN" "$C_OFF"
    printf '  %s6%s) %sDesinstalar o kit%s\n' "$C_RED" "$C_OFF" "$C_RED" "$C_OFF"
    printf '  %sq%s) Sair\n\n' "$C_DIM" "$C_OFF"
    printf 'Escolha [1-6/q] (Enter = 1): '
    DEFAULT_CHOICE="1"
  else
    # Antes de instalar, só o que faz sentido: nada de sessão,
    # Doctor ou desinstalar pra quem ainda nem tem o kit.
    printf '  %s1%s) Instalar o PocketDev Kit\n' "$C_GREEN" "$C_OFF"
    _n=1
    if [ "$BACKUPS" -gt 0 ]; then
      _n=$((_n + 1)); RESTORE_NUM="$_n"
      printf '  %s%s%s) Restore — voltar configs de um backup (%s)\n' "$C_GREEN" "$_n" "$C_OFF" "$BACKUPS"
    else
      RESTORE_NUM=""
    fi
    _n=$((_n + 1)); HELP_NUM="$_n"
    printf '  %s%s%s) Ajuda — o que é isso?\n' "$C_GREEN" "$_n" "$C_OFF"
    printf '  %sq%s) Sair\n\n' "$C_DIM" "$C_OFF"
    printf 'Escolha [1-%s/q] (Enter = 1): ' "$_n"
    DEFAULT_CHOICE="1"
  fi

  read -r CHOICE || { echo ""; break; }   # EOF (Ctrl-D): sai sem travar
  [ -z "$CHOICE" ] && CHOICE="$DEFAULT_CHOICE"

  if ! is_installed; then
    case "$CHOICE" in
      1|i|install)
        echo ""; do_install; pause || break ;;
      "$RESTORE_NUM"|r|restore)
        if [ -n "$RESTORE_NUM" ]; then echo ""; do_restore; pause || break;
        else printf '%sOpção inválida: %s%s\n' "$C_RED" "$CHOICE" "$C_OFF"; fi ;;
      "$HELP_NUM"|h|help)
        echo ""; do_help; pause || break ;;
      q|Q|sair|exit)
        echo "Até mais. Com ou sem PC, sem desculpa."
        break ;;
      *)
        printf '%sOpção inválida: %s%s\n' "$C_RED" "$CHOICE" "$C_OFF" ;;
    esac
    continue
  fi

  case "$CHOICE" in
    1|s|session)
      do_session || pause || break
      ;;  # detach da sessão volta direto pro menu
    2|d|doctor)
      echo ""; do_doctor; pause || break ;;
    3|i|install)
      echo ""; do_install; pause || break ;;
    4|r|restore)
      echo ""; do_restore; pause || break ;;
    5|h|help)
      echo ""; do_help; pause || break ;;
    6|u|uninstall)
      echo ""; do_uninstall
      # Se desinstalou, este menu pode nem existir mais: encerra aqui.
      echo ""; echo "Menu encerrado. Pra voltar, é só rodar o install de novo."
      break ;;
    q|Q|sair|exit)
      echo "Até mais. Com ou sem PC, sem desculpa."
      break ;;
    *)
      printf '%sOpção inválida: %s%s\n' "$C_RED" "$CHOICE" "$C_OFF" ;;
  esac
done
