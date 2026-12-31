# PocketDev — atalhos pra tela pequena

## Menu central
- `pocketdev` (ou `pd`) — menu com sessão, doctor, instalar/atualizar, restore, idioma e desinstalar; Enter abre a sessão (antes de instalar, o menu é enxuto: instalar, restore se tiver backup, ajuda, idioma)
- `pocketdev doctor` · `pocketdev session ~/projeto` · `pocketdev restore` — atalhos diretos, sem menu
- `pocketdev lang en|pt` — troca o idioma da interface (salvo em `~/.config/pocketdev/language`)
- `pocketdev update` — checa versão nova agora (o menu já checa sozinho em segundo plano no máximo 1x/semana ao abrir, sem travar; a pergunta aparece na próxima abertura; Enter = depois, sem insistência) · `pocketdev update off|on` desliga/liga a checagem semanal
- No repo, antes de instalar: `sh pocketdev.sh`

## Sessão (tmux)
- `dev ~/projeto` — abre/reconecta na sessão daquele projeto (uma por pasta; home = `pocketdev`); item 1 do menu `pd` lista as sessões abertas, troca o preset, configura janela extra, reinicia e encerra
- `Ctrl-a` depois `1`–`5` — troca de janela (as do seu preset: completa agent/editor/files/dev/git, enxuta agent/editor/dev, sem IA editor/files/dev/git, só código editor/dev — muda no Personalizar, vale pra próxima sessão nova)
- `Ctrl-a` depois `|` — divide a tela na vertical; `-` na horizontal
- `Ctrl-a` depois `h/j/k/l` — move entre painéis
- `Ctrl-a` depois `d` — detach: volta pro fish sem fechar o Termux nem matar a sessão (reconecta com `dev` ou reabrindo o Termux)
- Toque na barra inferior também troca de janela (mouse ligado)

## Shell (fish ou zsh — os atalhos são os mesmos)
- `pd` menu central · `ai` OpenCode · `v` editor escolhido · `rr` ranger · `yy` yazi · `doctor` diagnóstico simples e colorido (`pocketdev doctor --full` detalhado)
- `gs` git status · `gl` git log bonito · `ga/gc/gp/gpl` add/commit/push/pull
- `ll` lista detalhada · `lt` árvore de pastas
- `z <nome>` pula pra pasta conhecida (zoxide) · `zi`/`proj` escolhe com busca fuzzy
- `mkcd pasta` cria e entra · `..` / `...` sobe pastas
- No fish, seta pra direita aceita a sugestão cinza; o zsh do kit é leve, sem plugins

## Neovim (líder = Espaço)
- `Espaço f f` buscar arquivo · `Espaço f g` buscar texto no projeto
- `Espaço f b` buffers abertos · `Espaço f r` arquivos recentes
- `Espaço w` salvar · `Espaço q` sair · `Espaço e` explorador
- `Espaço |` / `Espaço -` dividir tela · `Ctrl-h/j/k/l` trocar de painel
- `gcc` comentar linha · `Espaço` sozinho mostra os atalhos (which-key)

## ranger
- Setas ou `h/j/k/l` navega · `Enter` abre · `e` abre no Neovim
- `zh` mostra/esconde arquivos ocultos
- `gh` home · `gc` ~/.config · `gd` Downloads
- `q` sai (com `rr`, você fica na pasta onde parou)

## Backup e restore
- `pd-restore --list` — lista os backups de config
- `pocketdev restore` no terminal abre menu interativo: escolhe o backup pelo número (Enter = mais novo), `p` limpa antigos, `q` sai
- `pd-restore` — no terminal abre o menu; fora dele, mostra o plano (dry-run, não muda nada)
- `pd-restore --yes` — restaura o backup mais novo (salva o atual antes)
- `pd-restore --prune` — mostra backups antigos além dos 3 mais novos (`--yes` apaga)

## yazi (se você escolheu na instalação)
- `yy` abre · setas ou `h/j/k/l` navega · `Enter` abre no editor escolhido
- `.` mostra/esconde ocultos · `gh` home · `gc` ~/.config · `gd` Downloads
- `q` sai e o shell fica na pasta onde você parou · `Q` sai sem mudar de pasta
- Escolheu os dois? `rr` ranger e `yy` yazi convivem

## Vim (se você escolheu na instalação)
- `Espaço w` salvar · `Espaço q` sair · `Espaço e` explorador (líder = Espaço, igual ao Neovim)

## Mirror do Termux fora do ar
- `pkg update` deu erro de mirror/repositório? Rode `termux-change-repo`
- Escolha **Mirror group** (setas + espaço + Enter), depois **All mirrors** — ele testa e escolhe um que responde
- Rode `pkg update && pkg upgrade` de novo; o instalador do kit oferece esse caminho sozinho se detectar a falha

## GitHub CLI (`gh`)
- `gh auth login` — conecta sua conta do GitHub (uma vez por aparelho)
- `gh repo clone dono/repositorio` — clona um repositório
- `gh repo create meu-projeto --public --source=. --push` — cria e publica a pasta atual
- `gh repo view --web` — abre o repositório atual no navegador
- `gh pr status` — PRs relacionados a você
- `gh issue list` — issues do repositório atual

## OpenCode no Termux
- O teclado virtual não manda `Shift+Tab`: use `Ctrl-x` depois `a`
  pra trocar de agente (build/plan)
- Rode sempre dentro do tmux (`dev`) pra sessão não morrer ao trocar de app
- Tarefa grande? Peça plano primeiro, aprove, depois deixe executar

## Dev (perfil full)
- `g` git · `py` python · `pip` python -m pip · `venv` cria/ativa .venv
- `nr` npm run · `ni` npm install
- `gitea-start` / `gitea-stop` / `gitea-backup` — Gitea local (se instalou)
