```text
┌─ lipe@termux: ~/pocketdev-kit ─────────────────────────────┐
│  >_ PocketDev Kit                                           │
│  seu PC de programar é o celular                            │
└─────────────────────────────────────────────────────────────┘
```

# PocketDev Kit — seu PC de programar é o celular

🇺🇸 [English](README.md) · 🇧🇷 **Português**

Muito dev não tem PC, mas tem um celular Android. O PocketDev Kit transforma
esse celular num ambiente de desenvolvimento de verdade, com um comando:

| Peça | Pra quê |
|---|---|
| **Termux** | terminal Linux no Android, sem root |
| **fish ou zsh** | shell com autocomplete e sugestões (digitar menos no celular) |
| **tmux** | sessões que sobrevivem ao trocar de app |
| **OpenCode** (build do Hope2333) | agente de IA programando com você |
| **Neovim + plugins ou Vim** | editor leve: tema, busca fuzzy, git, atalhos |
| **ranger ou yazi** | gerenciador de arquivos no terminal, com preview |
| **fastfetch + htop** | info do sistema e processos, em versão enxuta pra celular |
| **Git + GitHub CLI (`gh`)** | versionar, clonar, criar repositórios e publicar direto do celular (todos os perfis) |
| **Python, Node.js LTS** | a base pra programar de verdade (perfil full) |
| **Gitea local** (opcional) | seu próprio servidor Git no celular, só em 127.0.0.1 |
| git, ripgrep, fzf, fd, bat, eza | o kit de ferramentas moderno |


## ~/do-seu-jeito

Seu celular, seu setup. Instalar pergunta seu estilo primeiro, e
depois **Recomendado ou Personalizar**:

- **Estilo** — **Dev + AI** (tudo), **Dev raiz** (editor e
  ferramentas, sem IA) ou **Vibe code** (OpenCode como agente, kit
  enxuto)
- **Recomendado** — fish + Neovim + ranger, zero pergunta extra
- **Personalizar** — shell **fish ou zsh**, arquivos **ranger, yazi,
  os dois ou nenhum**, editor **Neovim ou Vim**, sessão tmux
  **completa, enxuta, sem IA ou só código**, linguagens **Python,
  Node, as duas ou nenhuma**, mais Gitea local e sshd + wake-lock
- **Idioma** — **English ou Português**, perguntado na primeira
  abertura e seguido pelo kit inteiro (menu, instalador, Doctor,
  restore, desinstalador, cheatsheet)

Suas escolhas ficam salvas em `~/.config/pocketdev/choices` e são
respeitadas em tudo: o Doctor só cobra o que você escolheu, a sessão
tmux abre seu editor e gerenciador de arquivos, e atualizar mantém
tudo.

## ~/instalacao

Pré-requisitos: Termux instalado pelo **F-Droid ou GitHub** (a versão
da Play Store é antiga) e os pacotes atualizados. Antes de tudo:

```sh
pkg update && pkg upgrade
```

Isso atualiza as listas e os pacotes que já vieram no Termux — pode
demorar um pouco e pedir confirmação; se atualizar muita coisa, feche
e abra o Termux depois. Se o `pkg update` der erro de mirror/repositório (acontece: o servidor
que hospeda os pacotes cai ou fica lento na sua rede), troque o mirror
antes de instalar qualquer coisa:

```sh
termux-change-repo
```

Na tela que abre: escolha **Mirror group** (setas pra navegar, espaço
pra selecionar, Enter pra confirmar), depois **All mirrors**. Ele
testa os mirrors e escolhe um que responde. Aí rode
`pkg update && pkg upgrade` de novo. O instalador do kit também detecta essa falha e oferece abrir o
`termux-change-repo` na hora, pra ninguém ficar preso num erro
críptico do apt.

Jeito recomendado — **git clone** (dá pra ler o código antes de rodar e
atualizar depois com `git pull`):

```sh
pkg install git
git clone https://github.com/Liiipe10BR/pocketdev-kit
cd pocketdev-kit
sh pocketdev.sh                     # menu central: Enter instala o kit
```

Sem git, o plano B é baixar o tarball com curl — baixar, olhar, e só
então rodar. Nada de `curl | sh` às cegas:

```sh
pkg install curl tar
curl -L https://github.com/Liiipe10BR/pocketdev-kit/archive/refs/heads/main.tar.gz -o pocketdev.tar.gz
tar xzf pocketdev.tar.gz
cd pocketdev-kit-main
sh pocketdev.sh                     # menu central: Enter instala o kit
```

O `pocketdev.sh` é o **menu central** do kit: sessão tmux, Doctor,
instalar/atualizar, restore, cheatsheet, idioma e desinstalar, tudo
numerado num lugar só (depois de instalado, ele vira o comando
`pocketdev`, atalho `pd`). Na primeira abertura ele pergunta seu
idioma — **English ou Português** — salva em
`~/.config/pocketdev/language`, e o kit inteiro (menu, instalador,
Doctor, restore, desinstalador) segue essa escolha. Troque quando
quiser no menu ou com `pocketdev lang en|pt`. Antes de instalar, o
menu mostra só instalar, restore (se tiver backup), ajuda e idioma. Instalar pergunta seu estilo, e depois **Recomendado ou
Personalizar** — a lista completa de opções está em
**~/do-seu-jeito**, acima. Perguntas de
sim/não aceitam `s`/`sim` e `y`/`yes` nos dois idiomas, então
trocar de língua nunca te trava numa confirmação.
Sem menu, os atalhos são `--profile raiz|vibe|ambos` e
`--shell fish|zsh --files ranger|yazi|both|none --editor nvim|vim
--langs both|python|node|none --lang en|pt --set-shell`. Perfis técnicos:
- `essential` — shell, tmux, editor, arquivos, fastfetch, htop, Git, GitHub CLI e ferramentas base
- `full` — essential + Python, Node.js LTS, SSH, lazygit, zoxide
- `ai` — full + OpenCode (build nativa do Hope2333/opencode-termux)
- `--with-gitea` — soma um Gitea local (só 127.0.0.1:3000, registro fechado,
  scripts `gitea-start`/`gitea-stop`/`gitea-backup`)
- `--with-services` — seu shell sobe **sshd + termux-wake-lock** a
  cada abertura (gasta bateria; use chave SSH)

Sem `--yes`, o instalador só mostra o plano e não muda nada (dry-run).
Configs existentes são salvas em `~/.pocketdev-backup-<data>` antes de
qualquer alteração.

Pra voltar atrás, tem o **restore** — também seguro por padrão, sem
`--yes` ele só mostra o plano:

```sh
pocketdev restore            # menu interativo: escolhe o backup pelo número
pocketdev restore --list     # lista os backups disponíveis (com tamanho)
pocketdev restore            # dry-run: mostra o que voltaria (backup mais novo)
pocketdev restore --yes      # restaura de verdade
pocketdev restore --prune    # mostra backups antigos além dos 3 mais novos
pocketdev restore --prune --yes  # apaga os antigos, mantém os 3 mais novos
```

Reinstalar não duplica backup: config que já está idêntica à do kit
é pulada (`unchanged`), então rodar o instalador de novo sem mudar
nada não cria pasta nova.

Antes de restaurar, suas configs atuais são salvas em
`~/.pocketdev-pre-restore-<data>`, então dá pra desfazer o restore
também. Depois de instalar, o mesmo script fica em
`~/bin/pocketdev-restore`.

## ~/atualizar

O PocketDev checa versão nova sozinho — com educação, e o menu
nunca espera a rede. No máximo **1 vez por semana**, ao abrir o
menu, a checagem roda destacada em segundo plano e o menu abre
na hora; se ela achar versão nova, a pergunta aparece na
**próxima** abertura do menu (nunca interrompendo um menu já na
tela, nunca ao sair): atualizar agora, depois (uma semana de
silêncio) ou pular esta versão (nunca mais mencionada). Enter
significa depois; nada se instala sem um "1" de propósito, e
sem internet é silêncio. A pergunta mostra patch notes curtas
(o que há de novo, o que foi corrigido) quando deu pra buscar.
Atualizar mantém seu perfil e suas escolhas.

```sh
pocketdev update          # checa agora, sem esperar a semana
pocketdev update off      # desliga a checagem semanal (on liga de novo)
```

O jeito manual continua valendo — dentro da pasta do kit:

```sh
cd ~/pocketdev-kit
git pull
pocketdev                           # menu central, item 3 (ou: sh lib/install.sh)
```

O `git pull` baixa só o que mudou. Rodar o instalador de novo aplica as
novidades (com backup das configs atuais, como sempre) e você escolhe o
perfil no menu outra vez — pode manter o mesmo ou trocar.

## ~/uso-no-dia-a-dia

```sh
pocketdev             # menu central (atalho: pd) — sessão, doctor, tudo
dev ~/meu-projeto     # abre a sessão (janelas do preset escolhido)
doctor                # avalia seu setup e lista o que falta
ai                    # OpenCode direto
v arquivo.js          # Neovim
rr                    # ranger (sai na pasta onde você parou)
yy                    # yazi (se você escolheu; q sai na pasta, Q não)
pd-restore            # volta pro backup de configs (dry-run sem --yes)
pocketdev update      # checa versão nova do kit agora (a semanal é automática e quieta)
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
- Quer um pacote que não existe no repositório oficial do Termux?
  O [TUR (Termux User Repository)](https://github.com/termux-user-repository/tur)
  é um repositório da comunidade com pacotes pré-compilados:
  `pkg install tur-repo`. O PocketDev não precisa dele — instale
  só se for usar algo de lá, e problema com pacote do TUR se
  resolve no projeto do TUR, não no fórum oficial do Termux.
- Faça `git push` sempre. Celular quebra, some e é roubado — ele é sua
  máquina de trabalho, não seu backup.


## ~/novidades-v0.6.3

A pergunta de atualização agora mostra patch notes curtas: o
que há de novo e o que foi corrigido, no máximo 5 linhas no seu
idioma, acima das opções atualizar agora / depois / pular. As
notas viajam com a checagem em segundo plano e ficam em cache
pra próxima abertura do menu; se não der pra buscar, a pergunta
aparece sem elas — nota nunca bloqueia a atualização.

## ~/novidades-v0.6.2

A sessão tmux agora tem o seu formato. O Personalizar pergunta
quais janelas o `dev` abre: **completa**
(`agent | editor | files | dev | git`), **enxuta**
(`agent | editor | dev`), **sem IA** (`editor | files | dev | git`)
ou **só código** (`editor | dev`). Instalação nova já nasce no
preset do seu estilo (Dev + AI completa, Dev raiz sem IA, Vibe
code enxuta); atualizar uma instalação antiga mantém as cinco
clássicas até você escolher outra. Mudar o preset vale pra
próxima sessão nova — a que está rodando nunca é refeita nem morta.
A checagem semanal de atualização também foi pro segundo plano:
abrir o menu dispara ela destacada (no máximo 1 vez por semana)
e abre na hora, mesmo com rede ruim; a pergunta de atualizar
aparece na próxima abertura do menu. `pocketdev update` continua
checando na hora.

## ~/novidades-v0.6.1

O yazi ganhou config de verdade do kit, igual o ranger sempre
teve: colunas no tamanho do celular, ordem natural com pastas
primeiro, ocultos escondidos (`.` mostra/esconde), preview de
imagem contido pra celular fraco, texto abrindo no editor que
você escolheu e os mesmos pulos rápidos do ranger (`gh` home,
`gd` Downloads, `gc` ~/.config). E `yy` (e `rr`) viraram
funções, não aliases: sair do gerenciador de arquivos deixa o
shell na pasta onde você parou — no yazi, `q` sai mudando pra
essa pasta e `Q` sai sem mudar.

Versões mais antigas: o histórico completo mora no [CHANGELOG](CHANGELOG.md).

## ~/apoio

O PocketDev Kit é grátis e open source, e continua assim. Se ele te ajuda
a programar pelo celular — com ou sem PC — você pode apoiar pelo
[GitHub Sponsors](https://github.com/sponsors/Liiipe10BR) ou pelo
[Ko-fi](https://ko-fi.com/liiipe10br). Quem apoia recebe notas mensais de
desenvolvimento e um lugar no mural abaixo. Nenhuma função fica atrás de
paywall.

### 💚 Apoiadores

<!-- supporters:start -->
*Seja o primeiro a aparecer aqui — [GitHub Sponsors](https://github.com/sponsors/Liiipe10BR) · [Ko-fi](https://ko-fi.com/liiipe10br)*
<!-- supporters:end -->

Apoiadores **Dev Raiz** aparecem primeiro, em destaque. Obrigado por
manter o dev no celular possível, com ou sem PC.

## ~/licenca

MIT — usa, modifica e compartilha. Veja `LICENSE`.
