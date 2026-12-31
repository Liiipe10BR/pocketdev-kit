# Git, Python, Node.js e Gitea — atalhos pro dia a dia no celular.
if status is-interactive
    abbr -a g git
    abbr -a py python
    abbr -a pip 'python -m pip'
    abbr -a nr 'npm run'
    abbr -a ni 'npm install'

    # venv: cria .venv se não existir e ativa
    function venv
        if not test -d .venv
            python -m venv .venv
        end
        source .venv/bin/activate.fish
    end

    # Gitea local (scripts em ~/bin)
    alias gitea-start '$HOME/bin/gitea-start'
    alias gitea-stop '$HOME/bin/gitea-stop'
    alias gitea-backup '$HOME/bin/gitea-backup'
end

    # PocketDev: menu central, sessão, diagnóstico e agente
    alias pd '$HOME/bin/pocketdev'
    alias dev '$HOME/bin/pocketdev-session'
    alias doctor '$HOME/bin/pocketdev-doctor'
    alias ai opencode
    # rr/yy são funções, não aliases: ao sair do gerenciador de
    # arquivos, o shell fica na pasta onde você parou. No yazi,
    # q sai mudando de pasta e Q sai sem mudar.
    function rr --description 'ranger: sai na pasta onde parou'
        set tmp (mktemp -t "ranger-cwd.XXXXXX")
        command ranger --choosedir="$tmp" $argv
        set code $status
        if test -s "$tmp"
            set cwd (cat -- "$tmp")
            if test -n "$cwd"; and test "$cwd" != "$PWD"; and test -d "$cwd"
                builtin cd -- "$cwd"
            end
        end
        rm -f -- "$tmp"
        return $code
    end
    function yy --description 'yazi: sai na pasta onde parou (Q sai sem mudar)'
        set tmp (mktemp -t "yazi-cwd.XXXXXX")
        command yazi $argv --cwd-file="$tmp"
        set code $status
        if read -z cwd < "$tmp"; and test -n "$cwd"; and test "$cwd" != "$PWD"; and test -d "$cwd"
            builtin cd -- "$cwd"
        end
        rm -f -- "$tmp"
        return $code
    end
    alias pd-restore '$HOME/bin/pocketdev-restore'
    alias pd-uninstall '$HOME/bin/pocketdev-uninstall'
    # proj: pula pra uma pasta conhecida com busca fuzzy (zoxide)
    function proj
        if type -q zi
            zi $argv
        else
            echo "proj precisa do zoxide (perfil full): pkg install zoxide"
        end
    end
    alias ll 'eza -la --icons'
    alias lt 'eza --tree --level=2 --icons'
    abbr -a ga 'git add'
    abbr -a gc 'git commit'
    abbr -a gp 'git push'
    abbr -a gpl 'git pull'

    function mkcd
        mkdir -p $argv[1]; and cd $argv[1]
    end
