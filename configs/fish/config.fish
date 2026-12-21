# PocketDev Kit — fish config
# fastfetch e tmux rodam uma vez por abertura do Termux, não em cada painel.

if status is-interactive
    # ─── Cosmético ─────────────────────────────────────────────
    set -g fish_greeting ""

    # ─── Ambiente ──────────────────────────────────────────────
    set -gx EDITOR nvim
    set -gx VISUAL nvim
    fish_add_path $HOME/bin

    # Atalhos curtos (digitar menos no celular)
    alias v nvim
    alias gs 'git status -sb'
    alias gl 'git log --oneline --graph --decorate -15'
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'

    if type -q zoxide
        zoxide init fish | source
    end

    # ─── Só fora do tmux: abertura do Termux ───────────────────
    # Dentro do tmux (cada janela/painel novo) nada disso roda de novo.
    if not set -q TMUX
        # Info do sistema (opcional)
        if type -q fastfetch
            fastfetch
        end

        # Serviços
        # sshd: só sobe se não estiver rodando (evita erro de bind).
        # Segurança: confira se ele aceita só chave, sem senha
        # (PasswordAuthentication no em $PREFIX/etc/ssh/sshd_config).
        # pgrep -x sshd >/dev/null; or sshd

        # wakelock: idempotente. Lembre que ele drena bateria;
        # desligue com termux-wake-unlock quando não precisar.
        # termux-wake-lock

        # ─── Auto-anexa ao tmux ────────────────────────────────
        # exec = tmux substitui o shell; ao sair do tmux, o Termux fecha.
        if type -q tmux
            exec tmux new-session -A -s pocketdev
        end
    end
end
