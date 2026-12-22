```text
┌─ lipe@termux: ~/pocketdev-kit ─────────────────────────────┐
│  >_ PocketDev Kit                                           │
│  seu PC de programar é o celular                            │
└─────────────────────────────────────────────────────────────┘
```

# PocketDev Kit — seu PC de programar é o celular

Muito dev não tem PC, mas tem um celular Android. O PocketDev Kit transforma
esse celular num ambiente de desenvolvimento de verdade, com um comando:

| Peça | Pra quê |
|---|---|
| **Termux** | terminal Linux no Android, sem root |
| **fish** | shell com autocomplete e sugestões (digitar menos no celular) |
| **tmux** | sessões que sobrevivem ao trocar de app |
| **OpenCode** (build do Hope2333) | agente de IA programando com você |
| **Neovim + plugins** | editor leve: tema, busca fuzzy, git, atalhos |
| **ranger** | gerenciador de arquivos no terminal, com preview |
| **fastfetch + htop** | info do sistema e processos, em versão enxuta pra celular |
| **Git + GitHub CLI (`gh`)** | versionar, clonar, criar repositórios e publicar direto do celular (todos os perfis) |
| **Python, Node.js LTS** | a base pra programar de verdade (perfil full) |
| **Gitea local** (opcional) | seu próprio servidor Git no celular, só em 127.0.0.1 |
| git, ripgrep, fzf, fd, bat, eza | o kit de ferramentas moderno |

## ~/instalacao

Pré-requisito: Termux instalado pelo **F-Droid ou GitHub** (a versão da
Play Store é antiga).

Jeito recomendado — **git clone** (dá pra ler o código antes de rodar e
atualizar depois com `git pull`):

```sh
pkg install git
git clone https://github.com/Liiipe10BR/pocketdev-kit
cd pocketdev-kit
sh install.sh                       # menu: Dev + AI / Dev raiz / Vibe code
```

Sem git, o plano B é baixar o tarball com curl — baixar, olhar, e só
então rodar. Nada de `curl | sh` às cegas:

```sh
pkg install curl tar
curl -L https://github.com/Liiipe10BR/pocketdev-kit/archive/refs/heads/main.tar.gz -o pocketdev.tar.gz
tar xzf pocketdev.tar.gz
cd pocketdev-kit-main
sh install.sh                       # menu: Dev + AI / Dev raiz / Vibe code
```

O menu pergunta seu estilo: **1) Dev + AI** (tudo), **2) Dev raiz**
(editor e ferramentas, sem IA) ou **3) Vibe code** (OpenCode como
agente, kit enxuto).
Sem menu, os atalhos são `--profile raiz|vibe|ambos`. Perfis técnicos:
- `essential` — fish, tmux, Neovim, ranger, fastfetch, htop, Git, GitHub CLI e ferramentas base
- `full` — essential + Node.js LTS, Python, SSH, lazygit, zoxide
- `ai` — full + OpenCode (build nativa do Hope2333/opencode-termux)
- `--with-gitea` — soma um Gitea local (só 127.0.0.1:3000, registro fechado,
  scripts `gitea-start`/`gitea-stop`/`gitea-backup`)
- `--with-yazi` — soma o **yazi** como gerenciador de arquivos opcional
  (atalho `yy`); o ranger continua instalado, você escolhe

Sem `--yes`, o instalador só mostra o plano e não muda nada (dry-run).
Configs existentes são salvas em `~/.pocketdev-backup-<data>` antes de
qualquer alteração.

Pra voltar atrás, tem o **restore** — também seguro por padrão, sem
`--yes` ele só mostra o plano:

```sh
sh restore.sh --list     # lista os backups disponíveis (com tamanho)
sh restore.sh            # dry-run: mostra o que voltaria (backup mais novo)
sh restore.sh --yes      # restaura de verdade
sh restore.sh --prune    # mostra backups antigos além dos 3 mais novos
sh restore.sh --prune --yes  # apaga os antigos, mantém os 3 mais novos
```

Reinstalar não duplica backup: config que já está idêntica à do kit
é pulada (`unchanged`), então rodar o instalador de novo sem mudar
nada não cria pasta nova.

Antes de restaurar, suas configs atuais são salvas em
`~/.pocketdev-pre-restore-<data>`, então dá pra desfazer o restore
também. Depois de instalar, o mesmo script fica em
`~/bin/pocketdev-restore`.

## ~/atualizar

Já clonou? Não precisa clonar de novo — dentro da pasta do kit:

```sh
cd ~/pocketdev-kit
git pull
sh install.sh
```

O `git pull` baixa só o que mudou. Rodar o `install.sh` de novo aplica as
novidades (com backup das configs atuais, como sempre) e você escolhe o
perfil no menu outra vez — pode manter o mesmo ou trocar.

## ~/uso-no-dia-a-dia

```sh
dev ~/meu-projeto     # abre a sessão: agent | editor | files | dev | git
doctor                # avalia seu setup e lista o que falta
ai                    # OpenCode direto
v arquivo.js          # Neovim
rr                    # ranger (sai na pasta onde você parou)
yy                    # yazi (se instalou com --with-yazi)
pd-restore            # volta pro backup de configs (dry-run sem --yes)
proj                  # pula pra uma pasta de projeto com busca fuzzy
gh auth login         # conecta sua conta do GitHub (uma vez)
gh repo create meu-projeto --public --source=. --push
```

Atalhos completos em `CHEATSHEET.md`.

## ~/notas-honestas

- A primeira abertura do Neovim baixa os plugins (precisa de internet, uma vez).
  Sem internet ele abre mesmo assim, só sem plugins:
  `POCKETDEV_NVIM_NO_PLUGINS=1 nvim`
- Treesitter é opcional (`POCKETDEV_TREESITTER=1 nvim`) porque compilar
  parsers num celular é lento e gasta bateria.
- O OpenCode do perfil `ai` usa o instalador oficial do projeto
  Hope2333/opencode-termux. Se você já tem OpenCode, ele é mantido.
- Faça `git push` sempre. Celular quebra, some e é roubado — ele é sua
  máquina de trabalho, não seu backup.


## ~/novidades-v0.3.2

A partir do feedback da comunidade no r/termux: chegou o
**`restore.sh`** pra voltar pras configs salvas no backup — dry-run
por padrão igual ao instalador, ele salva suas configs atuais antes
de restaurar (o restore também tem volta), reinstalar não cria
backup duplicado de config que não mudou, e `--prune` limpa os
backups antigos mantendo os mais novos. E o tmux não é mais o
shell: `Ctrl+A d` (detach) volta pro fish em vez de fechar o
Termux, o fastfetch só aparece na criação da sessão (não duplica
ao reanexar nem ao abrir outra sessão do Termux) e, se a sessão já
estiver anexada em outro lugar, a nova sessão fica no fish puro. E o **yazi** entrou
como opção (`--with-yazi`, atalho `yy`) pra quem prefere ele ao
ranger, sem tirar o ranger de ninguém.

## ~/novidades-v0.3.1

O **GitHub CLI (`gh`)** agora entra em todos os perfis — Dev + AI,
Dev raiz e Vibe code — pra clonar, criar repositórios e publicar
projetos direto do celular. O Doctor também passou a conferir se o
`gh` está instalado. Depois de instalar, conecte sua conta uma vez
com `gh auth login`.

## ~/novidades-v0.3

Configs revisadas a partir de um setup real de Termux: Neovim modular
(init + config/lazy + plugins), tmux em `usr/etc` com truecolor e
clipboard do Android, fastfetch enxuto, ranger com preview leve,
htop ordenado por CPU, teclas extras enxutas no
`termux.properties`, atalhos de Git/Python/Node no fish e Gitea local
opcional. Nada de dado pessoal: sessão, usuário e segredos são seus.

```text
lipe@termux ~ doctor
PocketDev score: 92/100
Verdict: ready to code from your phone.
```

## ~/licenca

MIT — usa, modifica e compartilha. Veja `LICENSE`.
