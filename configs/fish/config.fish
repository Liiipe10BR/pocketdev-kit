# PocketDev Kit — fish config
# fastfetch roda uma vez, dentro do primeiro painel do tmux.

if status is-interactive
    # ─── Cosmético ─────────────────────────────────────────────
    set -g fish_greeting ""

    # ─── Ambiente ──────────────────────────────────────────────
    set -gx EDITOR nvim
    set -gx VISUAL nvim
    # Editor escolhido na instalação (personalizar): nvim ou vim.
    if test -r $HOME/.config/pocketdev/choices
        for line in (cat $HOME/.config/pocketdev/choices)
            set -l parts (string split -m1 = -- $line)
            if test "$parts[1]" = editor
                set -gx EDITOR $parts[2]
                set -gx VISUAL $parts[2]
            end
        end
    end
    fish_add_path $HOME/bin

    # Atalhos curtos (digitar menos no celular)
    alias v $EDITOR
    alias gs 'git status -sb'
    alias gl 'git log --oneline --graph --decorate -15'
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'

    if type -q zoxide
        zoxide init fish | source
    end

    # ─── Fastfetch dentro do tmux, só no primeiro painel ───────
    # O fish de fora deixa um marcador ao criar a sessão; o
    # primeiro painel mostra o fastfetch e apaga o marcador, então
    # painel/janela nova não repete. Arquivo, não variável de
    # ambiente: o servidor do tmux nem sempre repassa o ambiente
    # do cliente pros painéis.
    if set -q TMUX; and test -f $HOME/.cache/pocketdev-greeting
        rm -f $HOME/.cache/pocketdev-greeting
        if type -q fastfetch
            fastfetch
        end
    end

    # ─── Só fora do tmux: abertura do Termux ───────────────────
    # Dentro do tmux (cada janela/painel novo) nada disso roda de novo.
    if not set -q TMUX
        # Serviços
        # sshd: só sobe se não estiver rodando (evita erro de bind).
        # Segurança: confira se ele aceita só chave, sem senha
        # (PasswordAuthentication no em $PREFIX/etc/ssh/sshd_config).
        # pgrep -x sshd >/dev/null; or sshd

        # wakelock: idempotente. Lembre que ele drena bateria;
        # desligue com termux-wake-unlock quando não precisar.
        # termux-wake-lock

        # ─── Auto-anexa ao tmux, sem virar o shell ─────────────
        # Nada de `exec`: o tmux roda como filho do fish, então
        # Ctrl+A d (detach) volta pro fish em vez de fechar o
        # Termux. O fastfetch aparece dentro do primeiro painel,
        # só na criação da sessão — reanexar não duplica.
        if type -q tmux
            if tmux has-session -t pocketdev 2>/dev/null
                # Sessão existe: reanexa só se ninguém estiver nela.
                # Se já estiver anexada em outra sessão do Termux,
                # fica no fish puro (atalhos do Termux trocam de sessão).
                if test (tmux list-clients -t pocketdev 2>/dev/null | count) -eq 0
                    tmux attach-session -t pocketdev
                    # Voltou do tmux (detach ou sessão encerrada):
                    # fastfetch também na sessão normal.
                    if type -q fastfetch
                        fastfetch
                    end
                else if type -q fastfetch
                    # Sessão normal, fish puro: greeting aqui também.
                    fastfetch
                end
            else
                # Marca pro primeiro painel mostrar o fastfetch lá
                # dentro — fora do tmux ele ficaria escondido atrás
                # da tela do tmux e só apareceria no detach.
                mkdir -p $HOME/.cache
                touch $HOME/.cache/pocketdev-greeting
                tmux new-session -s pocketdev
                if type -q fastfetch
                    fastfetch
                end
            end
        else if type -q fastfetch
            fastfetch
        end
    end
end
