# Changelog — PocketDev Kit

🇺🇸 English first, 🇧🇷 português logo abaixo, em cada versão.
Regra da casa: sem entrada aqui, sem release. / House rule: no entry
here, no release.

## v0.6.7 — 2026-12-31

🇺🇸 The clean-screen polish reaches the rest: Help (menu and
direct command), the preset picker, the extra-window form and
the restart/close confirmations now clear the screen first. The
close confirmation lists the sessions with their letters again
on the clean screen.

🇧🇷 O polimento de tela limpa chega no resto: Ajuda (menu e
comando direto), seletor de preset, formulário da janela extra
e confirmações de reiniciar/encerrar agora limpam a tela antes.
A confirmação de encerrar lista as sessões com as letras de
novo na tela limpa.

## v0.6.6 — 2026-12-31

🇺🇸 Small polish: the update question (manual `v`/`pocketdev
update` and the weekly background prompt) now clears the screen
first, so the new version and its patch notes get the whole
terminal instead of appearing under the menu.

🇧🇷 Polimento pequeno: a pergunta de atualização (manual pelo
`v`/`pocketdev update` e a semanal em segundo plano) agora limpa
a tela antes, pra versão nova e as patch notes ficarem com o
terminal inteiro em vez de aparecerem embaixo do menu.

## v0.6.5 — 2026-12-31

🇺🇸 Color where it helps reading. Help now prints section
titles in cyan and commands in green. The Doctor got a simple
view by default — score, verdict and only what needs attention,
with `[ok]` green, `[miss]` red and `[warn]` yellow — while
`pocketdev doctor --full` keeps every check line by line, and
the menu item opens a submenu with simple, full and report; the
report file stays plain text. Also fixed from a phone
screenshot: the session submenu confirmation said `[s/N]` in
English (it follows the language now), and a home session from
before v0.6.4 showed `?` instead of `~`. The menu also gained
`v) Check for updates` right above Uninstall (`u` was already
the uninstall shortcut).

🇧🇷 Cor onde ajuda a ler. A ajuda agora mostra títulos de seção
em ciano e comandos em verde. O Doctor ganhou uma visão simples
por padrão — nota, veredito e só o que precisa de atenção, com
`[ok]` verde, `[miss]` vermelho e `[warn]` amarelo — enquanto
`pocketdev doctor --full` mantém todas as checagens linha a
linha, e o item do menu abre um submenu com simples, detalhado
e relatório; o arquivo de relatório continua texto puro. Correções de
um print do celular: a confirmação do submenu da sessão dizia
`[s/N]` em inglês (agora segue o idioma), e uma sessão da home
de antes da v0.6.4 mostrava `?` em vez de `~`. O menu também
ganhou `v) Checar atualização` logo acima de Desinstalar (o
`u` já era o atalho de desinstalar).

## v0.6.4 — 2026-12-31

🇺🇸 The session got a submenu and each project got its own
session. Menu item 1 used to only start or continue; changing
the preset meant rerunning the install Customize. Now it opens
a submenu: open sessions with folder, window count and uptime
(a letter jumps in), preset picker, an optional extra window
that joins every preset (name + command, like `logs` running
`htop`), restart this folder's session with the current preset,
and close a session — restart and close always ask first.
Sessions are per project now: home is the classic `pocketdev`,
`dev ~/app` opens `pocketdev-app`, and a second folder with the
same name gets `-2`. The extra window survives updates, and the
Doctor lists it.

🇧🇷 A sessão ganhou submenu e cada projeto ganhou a sua sessão.
O item 1 do menu só iniciava ou continuava; trocar o preset
exigia rodar o Personalizar da instalação de novo. Agora ele
abre um submenu: sessões abertas com pasta, número de janelas e
tempo ativa (uma letra entra direto), trocar o preset, uma
janela extra opcional que entra em todo preset (nome + comando,
tipo `logs` rodando `htop`), reiniciar a sessão desta pasta com
o preset atual e encerrar uma sessão — reiniciar e encerrar
sempre perguntam antes. As sessões agora são por projeto: a
home é a clássica `pocketdev`, `dev ~/app` abre `pocketdev-app`,
e uma segunda pasta com o mesmo nome ganha `-2`. A janela extra
sobrevive às atualizações, e o Doctor lista ela.

## v0.6.3 — 2026-12-31

🇺🇸 The update question shows its patch notes now. Until here it
was a blind decision — "new version vX, update?" with no word on
what you gain or what got fixed. A short bilingual `WHATSNEW.txt`
(at most 5 lines per language, written for a phone screen, next
to this changelog in every release) is fetched by the background
check together with the version, cached, and shown above the
update now / later / skip options — and in the manual
`pocketdev update` too. If fetching the notes fails or their
version does not match, the question appears without them:
notes are decoration, they never block updating. Whoever is
several versions behind sees the latest notes plus a link to
this full changelog.

🇧🇷 A pergunta de atualização agora mostra as patch notes dela.
Até aqui era uma decisão cega — "nova versão vX, quer
atualizar?" sem dizer o que você ganha nem o que foi corrigido.
Um `WHATSNEW.txt` curto e bilíngue (no máximo 5 linhas por
idioma, escrito pra tela do celular, ao lado deste changelog em
toda release) é buscado pela checagem em segundo plano junto
com a versão, guardado em cache e mostrado acima das opções
atualizar agora / depois / pular — e no `pocketdev update`
manual também. Se a busca das notas falhar ou a versão delas
não bater, a pergunta aparece sem elas: nota é enfeite, nunca
bloqueia a atualização. Quem está várias versões atrás vê as
notas da última mais o link deste changelog completo.

## v0.6.2 — 2026-12-31

🇺🇸 The tmux session is yours to shape now. Until here `dev`
always opened the same five windows — including an empty `agent`
window for Root Dev, who picked no AI on purpose. Customize now
asks which windows the session opens: **full**
(`agent | editor | files | dev | git`, the classic), **lean**
(`agent | editor | dev`), **no AI** (`editor | files | dev | git`)
or **code only** (`editor | dev`). The choice is saved in
`~/.config/pocketdev/choices` (`session=...`, also `--session` by
flag), the summary line names it, the Doctor lists it, and the
central menu shows the windows you actually have. A fresh install
defaults to the preset that matches the style (Dev + AI full,
Root Dev no AI, Vibe code lean); updating an install from before
presets keeps the classic five — nobody's session changes behind
their back. Changing the preset applies to the next new session:
a running session is never rebuilt or killed. And the weekly
update check moved to the background: until here, once a week,
opening the menu could freeze for up to 3 seconds waiting on
the network — exactly on the weak phone with bad network. Now
opening the menu starts the check detached (at most once a
week) and opens instantly; the result is saved and the update
now / later / skip question appears on the next menu open,
never interrupting a menu already on screen. Offline is still
silence (it retries the next day), and `pocketdev update` still
checks right now, in the foreground.

🇧🇷 A sessão tmux agora tem o seu formato. Até aqui o `dev` sempre
abria as mesmas cinco janelas — incluindo uma janela `agent`
vazia pro Dev raiz, que escolheu não ter IA de propósito. O
Personalizar agora pergunta quais janelas a sessão abre:
**completa** (`agent | editor | files | dev | git`, a clássica),
**enxuta** (`agent | editor | dev`), **sem IA**
(`editor | files | dev | git`) ou **só código** (`editor | dev`).
A escolha fica salva em `~/.config/pocketdev/choices`
(`session=...`, também `--session` por flag), a linha de resumo
cita ela, o Doctor lista ela e o menu central mostra as janelas
que você realmente tem. Instalação nova já nasce no preset do
estilo (Dev + AI completa, Dev raiz sem IA, Vibe code enxuta);
atualizar uma instalação de antes dos presets mantém as cinco
clássicas — a sessão de ninguém muda pelas costas. Mudar o preset
vale pra próxima sessão nova: sessão rodando nunca é refeita nem
morta. E a checagem semanal de atualização foi pro segundo
plano: até aqui, 1 vez por semana, abrir o menu podia travar até
3 segundos esperando a rede — justamente no celular fraco com
rede ruim. Agora abrir o menu dispara a checagem destacada (no
máximo 1 vez por semana) e abre na hora; o resultado fica
gravado e a pergunta atualizar/depois/pular aparece na próxima
abertura do menu, nunca interrompendo um menu já na tela. Sem
internet continua silêncio (tenta de novo no dia seguinte), e
`pocketdev update` continua checando na hora, na frente.

## v0.6.1 — 2026-12-31

🇺🇸 Yazi ships a real kit config now, like ranger always did.
Until here, picking yazi in Customize installed the package and
the `yy` alias, but yazi itself ran stock — the one asymmetry
left in the kit. Now `configs/yazi/yazi.toml` sizes the columns
for a phone screen (parent/current/preview at 1/3/3), sorts
naturally with folders first, keeps hidden files hidden (`.`
toggles), contains image previews (600px, faster filter, lower
quality — less CPU and cache on weaker phones), wraps long code
lines in the preview, and opens text in the editor you chose at
install (`$EDITOR`: Neovim or Vim). `configs/yazi/keymap.toml`
adds only the quick jumps ranger already had — `gh` home, `gd`
Downloads, `gc` ~/.config — everything else stays yazi's
default. The installer applies both files with the usual backup
whenever yazi is picked (alone or with ranger), the summary
line names them, and the uninstaller knows them too. And `yy`
and `rr` are shell functions now, in fish and zsh, not aliases:
quit the file manager and your shell stays in the folder you
stopped at (in yazi, `q` quits into that folder and `Q` quits
without moving — which also makes the old README promise about
`rr` finally true). Small honesty fix in the cheatsheets:
ranger's jump is `gc` ~/.config, not `gp` ~/projects. One note
for people who already used yazi: if image previews look cached
at the old size, run `ya cache clear` once.

🇧🇷 O yazi agora vem com config de verdade do kit, igual o
ranger sempre teve. Até aqui, escolher yazi no Personalizar
instalava o pacote e o alias `yy`, mas o yazi em si rodava do
jeito que vem de fábrica — a única assimetria que restava no
kit. Agora o `configs/yazi/yazi.toml` dimensiona as colunas pra
tela do celular (pai/atual/preview em 1/3/3), ordena de forma
natural com pastas primeiro, mantém os ocultos escondidos (`.`
mostra/esconde), contém o preview de imagem (600px, filtro mais
rápido, qualidade menor — menos CPU e cache em celular fraco),
quebra linha longa de código no preview e abre texto no editor
que você escolheu na instalação (`$EDITOR`: Neovim ou Vim). O
`configs/yazi/keymap.toml` adiciona só os pulos rápidos que o
ranger já tinha — `gh` home, `gd` Downloads, `gc` ~/.config — o
resto continua o padrão do yazi. O instalador aplica os dois
arquivos com o backup de sempre quando o yazi é escolhido
(sozinho ou com o ranger), a linha de resumo cita eles e o
desinstalador também conhece os dois. E `yy` e `rr` viraram
funções do shell, no fish e no zsh, não aliases: sair do
gerenciador de arquivos deixa o shell na pasta onde você parou
(no yazi, `q` sai mudando pra essa pasta e `Q` sai sem mudar —
o que também torna verdade, enfim, a promessa antiga do README
sobre o `rr`). Correçãozinha de honestidade nos cheatsheets: o
pulo do ranger é `gc` ~/.config, não `gp` ~/projects. Um aviso
pra quem já usava o yazi: se o preview de imagem parecer preso
no tamanho antigo, rode `ya cache clear` uma vez.

## v0.6.0 — 2026-12-31

🇺🇸 PocketDev checks for a new version now — politely, the
anti-Windows way. At most **once a week**, only when the menu
opens (never on quit, never in the background, never before the
session or the Doctor), it reads the one-line `VERSION` file on
the repo's main branch and, if there's something newer, asks
once: **1) update now, 2) later, 3) skip this version**. Enter
means later — updating takes a deliberate "1", never an
accident. "Later" means a full week of silence, a skipped
version is never mentioned again, offline is silence (retry the
next day, also silently), and nothing ever installs by itself.
Updating a git clone is a fast-forward-only `git pull` (local
changes in the kit folder stop everything before anything is
touched) plus the installer reapplying the kit with your saved
profile and choices, then the menu reopens on the new version.
A tarball copy is never replaced behind your back — it gets the
manual path printed. `pocketdev update` checks right now,
`pocketdev update off|on` turns the weekly check off or on, and
`POCKETDEV_NO_UPDATE_CHECK=1` skips it for one run. State lives
in `~/.config/pocketdev/update-check` (the uninstaller removes
it). One honest limit: this only starts working from v0.6.0
onward — older installs still update the manual way one last
time.

🇧🇷 O PocketDev agora checa se tem versão nova — com educação,
do jeito anti-Windows. No máximo **1 vez por semana**, só ao
abrir o menu (nunca ao sair, nunca em segundo plano, nunca
antes da sessão ou do Doctor), ele lê o arquivo `VERSION` de
uma linha na branch main do repo e, se tiver algo mais novo,
pergunta uma vez: **1) atualizar agora, 2) depois, 3) pular
esta versão**. Enter significa depois — atualizar exige um "1"
de propósito, nunca por acidente. "Depois" é uma semana inteira
de silêncio, versão pulada nunca mais é mencionada, sem
internet é silêncio (tenta de novo no dia seguinte, também em
silêncio), e nada se instala sozinho, nunca. Atualizar um clone
git é um `git pull` só fast-forward (alteração local na pasta
do kit para tudo antes de mexer em qualquer coisa) mais o
instalador reaplicando o kit com seu perfil e suas escolhas
salvos, e o menu reabre já na versão nova. Cópia de tarball
nunca é substituída pelas suas costas — ela recebe o caminho
manual impresso. `pocketdev update` checa na hora,
`pocketdev update off|on` desliga ou liga a checagem semanal, e
`POCKETDEV_NO_UPDATE_CHECK=1` pula ela numa execução. O estado
fica em `~/.config/pocketdev/update-check` (o desinstalador
remove). Um limite honesto: isso só passa a funcionar da
v0.6.0 em diante — instalações mais antigas ainda atualizam do
jeito manual uma última vez.

## v0.5.9 — 2026-12-26

🇺🇸 The whole install has a loading line now. apt and the
OpenCode script print walls of diagnostics (termux-info, package
lists) that look like errors to a first-time user — caught live
installing the Vibe code profile on the Android 8.1 phone. They
now run with output in log files (`~/.cache/pocketdev/`) and the
installer shows one live line naming what's installing right
now: `Installing packages... | 23% · fzf (7/26) · 62 MB
downloaded · 6s`, each package checked off as it lands, then
the same for OpenCode (`Installing OpenCode... | 65% · 38 MB of
120 MB · 2s`, percentage by stage since their script reports no
real progress). The MB come from apt's own numbers — nothing on
screen is invented. `POCKETDEV_VERBOSE=1` shows the raw output,
and on failure the end of the log is printed either way. Same
test, harder lesson: OpenCode only ships 64-bit builds, so on a
32-bit phone (armv7l/armv8l) the installer now says so plainly
and skips it, keeping the rest of the kit, instead of failing
mid-install. The Dev + AI and Vibe code options say "(64-bit
only)" right in the menu, before anyone picks them.

🇧🇷 A instalação inteira agora tem linha de carregamento. O
apt e o script do OpenCode cospem paredes de diagnóstico
(termux-info, listas de pacotes) que parecem erro pra quem
instala pela primeira vez — pego ao vivo instalando o perfil
Vibe code no celular Android 8.1. Agora eles rodam com a saída
em arquivos de log (`~/.cache/pocketdev/`) e o instalador
mostra uma linha viva dizendo o que está instalando agora:
`Instalando pacotes... | 23% · fzf (7/26) · 62 MB baixados ·
6s`, cada pacote ganhando um ✓ ao pousar, e depois o mesmo pro
OpenCode (`Instalando o OpenCode... | 65% · 38 MB de 120 MB ·
2s`, porcentagem por etapa, porque o script deles não reporta
progresso de verdade). Os MB vêm dos números do próprio apt —
nada na tela é inventado. `POCKETDEV_VERBOSE=1` mostra a saída
crua, e se der erro o final do log aparece de qualquer jeito.
Mesmo teste, lição mais dura: o OpenCode só tem build 64-bit,
então num celular 32-bit (armv7l/armv8l) o instalador agora
avisa isso em português claro e pula ele, mantendo o resto do
kit, em vez de falhar no meio da instalação. E as opções
Dev + AI e Vibe code já dizem "(só 64-bit)" no menu, antes da
pessoa escolher.

## v0.5.8 — 2026-12-25

🇺🇸 The menu owns the screen now. Opening `pd` (or
`sh pocketdev.sh`) clears the terminal before the menu appears,
and picking an option clears it again before that option runs —
session, Doctor, install, restore, help, language, uninstall
and even quit start on a clean screen instead of piling up
under the last command's output. Coming back to the menu clears
too. The scrollback stays (history is still one scroll up), an
invalid option keeps its error on screen, pipes and scripts see
no escape codes, and `POCKETDEV_NO_CLEAR=1` turns it off.

🇧🇷 O menu agora é dono da tela. Abrir o `pd` (ou
`sh pocketdev.sh`) limpa o terminal antes do menu aparecer, e
escolher uma opção limpa de novo antes dela rodar — sessão,
Doctor, instalar, restore, ajuda, idioma, desinstalar e até
sair começam em tela limpa, sem empilhar embaixo da saída do
comando anterior. Voltar pro menu também limpa. O histórico
fica (é só rolar pra cima), opção inválida mantém o erro na
tela, pipe e script não veem código de escape, e
`POCKETDEV_NO_CLEAR=1` desliga.

## v0.5.7 — 2026-12-25

🇺🇸 The motd learned to be quiet. The stock Termux greeting is a
wall of text on every new session — docs, community, package
help — right before fastfetch says hello anyway. The installer
now leaves `$PREFIX/etc/motd` with a single line, **Welcome to
Termux!**, and nothing else. The original motd is backed up like
every other config, so restore brings the wall back, and
uninstall only removes the one-liner if it's still identical to
the kit's.

🇧🇷 O motd aprendeu a ficar quieto. A saudação padrão do Termux
é uma parede de texto a cada sessão nova — docs, comunidade,
ajuda de pacotes — bem antes do fastfetch dar oi de qualquer
jeito. O instalador agora deixa o `$PREFIX/etc/motd` com uma
linha só, **Welcome to Termux!**, e nada mais. O motd original
entra no backup como qualquer outra config, então o restore
traz a parede de volta, e o uninstall só remove a linha única
se ela continuar idêntica à do kit.

## v0.5.6 — 2026-12-25

🇺🇸 The profile name learned English too: "Dev raiz" is now
**Root Dev** in the English UI (menu header, installer profile
picker and Doctor messages), while Portuguese keeps "Dev raiz".
Caught while taking fresh screenshots for the next post — the
English menu was showing a Portuguese profile name.

🇧🇷 O nome do perfil aprendeu inglês também: "Dev raiz" agora
é **Root Dev** na interface em inglês (cabeçalho do menu,
escolha de perfil do instalador e mensagens do Doctor),
enquanto o português mantém "Dev raiz". Reparado tirando prints
novos pro próximo post — o menu em inglês mostrava nome de
perfil em português.

## v0.5.5 — 2026-12-25

🇺🇸 One keypress is enough. The central menu now reads a single
key, Vim-motion style: `q` quits and 1-7 pick without Enter,
while Enter still means the default (session, or install the
first time). No more typing the option and then hunting for
Enter on the phone keyboard. Pipes and scripts keep the classic
line read, Ctrl-C/Ctrl-D still leave cleanly, and the terminal
mode is always restored after the keypress.

🇧🇷 Uma tecla só basta. O menu central agora lê uma tecla
única, estilo motion do Vim: `q` sai e 1-7 escolhem sem Enter,
enquanto Enter continua sendo o padrão (sessão, ou instalar na
primeira vez). Nada de digitar a opção e depois caçar o Enter no
teclado do celular. Pipe e script mantêm a leitura por linha de
sempre, Ctrl-C/Ctrl-D continuam saindo limpo, e o modo do
terminal é sempre restaurado depois da tecla.

## v0.5.4 — 2026-12-25

🇺🇸 The menu updates itself now. The installed menu is a copy in
`~/bin`, so a `git pull` in the kit folder never reached it — you
had to run menu option 3 to actually get the new menu. Now, when
the menu opens, it checks the kit folder's version: if it's
newer, it swaps its own copy atomically, refreshes the other
`~/bin` scripts (doctor/session/restore/uninstall) too, prints
"Menu updated to vX.Y.Z" and reopens already on the new version.
If anything fails, or the kit folder is gone, the current menu
just opens as always. One last manual update gets you here;
after that, `git pull` + `pd` is enough.

🇧🇷 O menu agora se atualiza sozinho. O menu instalado é uma
cópia em `~/bin`, então um `git pull` na pasta do kit nunca
chegava nele — era preciso rodar a opção 3 do menu pra receber
o menu novo de verdade. Agora, ao abrir, o menu confere a versão
da pasta do kit: se for mais nova, ele troca a própria cópia de
forma atômica, atualiza também os outros scripts de `~/bin`
(doctor/session/restore/uninstall), mostra "Menu atualizado pra
vX.Y.Z" e reabre já na versão nova. Se algo falhar, ou a pasta
do kit tiver sumido, o menu atual abre como sempre. Uma última
atualização manual te traz até aqui; depois disso, `git pull` +
`pd` basta.

## v0.5.3 — 2026-12-25

🇺🇸 The anglerfish moved into the menu. A little lamp now hangs
from the top border of the central menu's header, inside the box,
swinging gently while the menu waits for your choice — wire
leaning with the swing, plankton dots around the light, same
abyss identity as the site and the Ko-fi cover. It only animates
on a real terminal wide enough for it, respects NO_COLOR, and
`POCKETDEV_NO_ANIMATION=1` keeps the lamp still; the tiny
background loop that swings it dies the moment you pick an
option. The header box also got a closed right border and now
widens on roomy terminals (62+ columns), so profile and choices
info has space to grow; narrower terminals keep the classic
width. Also fixed along the way: the left border could look
clipped at the terminal edge, and the tmux session label no
longer wraps a lone ")" on phone-width terminals.

🇧🇷 O peixe-pescador entrou no menu. Uma lampadinha agora pende
da borda superior do cabeçalho do menu central, dentro da caixa,
balançando de leve enquanto o menu espera sua escolha — o fio
inclina junto com o balanço, pontinhos de plâncton em volta da
luz, a mesma identidade abismo do site e da capa do Ko-fi. Ela
só anima em terminal de verdade com largura suficiente, respeita
NO_COLOR, e `POCKETDEV_NO_ANIMATION=1` deixa a lampadinha
parada; o loopzinho em segundo plano que balança morre assim que
você escolhe uma opção. A caixa do cabeçalho ganhou borda direita
fechada e agora alarga em terminais espaçosos (62+ colunas), pra
informação do perfil e das escolhas ter espaço pra crescer;
terminais menores mantêm a largura clássica. De quebra: a borda
esquerda podia parecer cortada na beira do terminal, e o rótulo
da sessão tmux não quebra mais um ")" sozinho em largura de
celular.

## v0.5.2 — 2026-12-25

🇺🇸 The kit speaks your language now. The first time the central
menu opens — before installing — it asks **English or Português**,
saves the answer in `~/.config/pocketdev/language`, and every
script follows it: menu, installer (profile, Recommended/Customize,
summary, mirror rescue, next steps), Doctor, restore, uninstaller
and session messages, plus a full English cheatsheet
(`CHEATSHEET.en.md`). Change it anytime in the menu (option 6,
showing the current language) or with `pocketdev lang en|pt`;
`--lang en|pt` works on install/doctor/restore/uninstall, and
`POCKETDEV_LANG=en|pt` overrides for a single run without saving.
Updating from v0.5.x asks once on the next menu open, with Enter
keeping Portuguese; uninstalling removes the saved language, so a
reinstall asks again. Uninstall moved to menu option 7 (danger
stays last). Installer, restore and uninstaller menus got the
central menu's colors (green option numbers, cyan titles, red for
danger/invalid, yellow dry-run) so nobody gets lost mid-install;
colors respect NO_COLOR and disappear when output is not a
terminal. Updating from the menu no longer ends with a stray
"Syntax error: ;;" when you quit: the installer now swaps the
~/bin scripts atomically (rename, not copy-over) so the running
menu is never read half-swapped, and the menu restarts itself
after install/update, already showing the new version. Also
fixed: the session message said Ctrl-b, the kit's
tmux prefix is Ctrl-a.

🇧🇷 O kit agora fala seu idioma. Na primeira abertura do menu
central — antes de instalar — ele pergunta **English ou
Português**, salva a resposta em `~/.config/pocketdev/language`, e
todos os scripts seguem essa escolha: menu, instalador (perfil,
Recomendado/Personalizar, resumo, resgate de mirror, próximos
passos), Doctor, restore, desinstalador e mensagens da sessão,
mais a cheatsheet completa em inglês (`CHEATSHEET.en.md`). Troque
quando quiser no menu (opção 6, mostrando o idioma atual) ou com
`pocketdev lang en|pt`; `--lang en|pt` funciona em
install/doctor/restore/uninstall, e `POCKETDEV_LANG=en|pt` vale
pra uma rodada só sem salvar. Atualizando da v0.5.x ele pergunta
uma vez na próxima abertura do menu, com Enter mantendo português;
desinstalar apaga o idioma salvo, então reinstalar pergunta de
novo. Desinstalar virou a opção 7 do menu (perigo continua por
último). Os menus do instalador, restore e desinstalador ganharam
as cores do menu central (número verde, título ciano, vermelho
pra perigo/inválido, amarelo no dry-run) pra ninguém se perder no
meio da instalação; as cores respeitam NO_COLOR e somem quando a
saída não é terminal. Atualizar pelo menu não termina mais com
um "Syntax error: ;;" perdido ao sair: o instalador agora troca
os scripts de ~/bin de forma atômica (renomeia, não copia por
cima), então o menu rodando nunca é lido pela metade, e o menu
se reinicia sozinho depois de instalar/atualizar, já mostrando a
versão nova. Correção extra: a mensagem da sessão dizia
Ctrl-b, o prefixo do tmux do kit é Ctrl-a.

## v0.5.1 — 2026-12-23

🇺🇸 Dead mirror rescue: if `pkg update` fails during install, the
installer now explains the likely cause (the Termux mirror is down
or slow on your network), offers to open `termux-change-repo` right
there — Mirror group → All mirrors tests the mirrors and picks one
that answers — and retries, instead of failing package by package
with cryptic apt errors. If it still fails, it stops before changing
anything and says exactly what to do. The README prerequisites teach
the same path (`pkg update && pkg upgrade` first,
`termux-change-repo` if it errors) before cloning.

🇧🇷 Resgate de mirror fora do ar: se o `pkg update` falhar durante
a instalação, o instalador agora explica a causa provável (o mirror
do Termux caiu ou está lento na sua rede), oferece abrir o
`termux-change-repo` na hora — Mirror group → All mirrors testa os
mirrors e escolhe um que responde — e tenta de novo, em vez de
falhar pacote por pacote com erros crípticos do apt. Se continuar
falhando, ele para antes de mudar qualquer coisa e diz exatamente o
que fazer. Os pré-requisitos do README ensinam o mesmo caminho
(`pkg update && pkg upgrade` primeiro, `termux-change-repo` se der
erro) antes do clone.

## v0.5.0 — 2026-12-23

🇺🇸 First install, simplified — and your choices, respected. Before
the kit is installed, the central menu shows only what makes sense:
install, restore (when backups exist) and help. Installing asks two
things: your style (Dev + AI / Dev raiz / Vibe code), then
**Recommended** (fish + Neovim + ranger, zero extra questions) or
**Customize**: shell **fish or zsh** (zsh ships a real kit config
with the same shortcuts, no plugins), files **ranger, yazi, both or
none**, editor **Neovim or Vim** (lean vimrc included), languages
Python/Node/both/none, plus the Gitea/services extras. One summary,
one confirmation. Choices are saved to
`~/.config/pocketdev/choices`: the Doctor only scores what you
picked, the tmux session opens your editor and file manager, and
updating keeps your choices. Same choices by flag:
`--shell --files --editor --langs --set-shell`. Installer output is
in Portuguese now, and the menu shortens paths (`~/pocketdev-kit`).

🇧🇷 Primeira instalação simplificada — e suas escolhas respeitadas.
Antes de instalar, o menu central mostra só o que faz sentido:
instalar, restore (se tiver backup) e ajuda. Instalar pergunta duas
coisas: seu estilo (Dev + AI / Dev raiz / Vibe code) e depois
**Recomendado** (fish + Neovim + ranger, zero pergunta extra) ou
**Personalizar**: shell **fish ou zsh** (o zsh ganha config de
verdade do kit, mesmos atalhos, sem plugins), arquivos **ranger,
yazi, os dois ou nenhum**, editor **Neovim ou Vim** (vimrc enxuto
incluso), linguagens Python/Node/as duas/nenhuma, mais os extras
Gitea/serviços. Um resumo, uma confirmação. As escolhas ficam em
`~/.config/pocketdev/choices`: o Doctor só cobra o que você
escolheu, a sessão tmux abre seu editor e gerenciador de arquivos,
e atualizar mantém suas escolhas. As mesmas escolhas por flag:
`--shell --files --editor --langs --set-shell`. A saída do
instalador agora é em português, e o menu encurta caminhos
(`~/pocketdev-kit`).

## v0.4.0 — 2026-12-23

🇺🇸 Central menu: `pocketdev` (alias `pd`) puts session, Doctor,
install/update, restore, cheatsheet and uninstall in one numbered
menu that adapts to the phone's state (Enter installs when the kit
isn't installed yet, opens the tmux session afterwards). The menu
only calls the existing scripts — dry-run, confirmations, flags and
the package manifest are unchanged, and every script still works on
its own (`pocketdev doctor`, `dev`, `pd-restore`...). The installer
records the kit folder (`~/.config/pocketdev/kit-dir`) so
update/uninstall work from anywhere; the uninstaller removes the
menu and that record too. Doctor reports whether the menu is
installed (info only, score unchanged). Only `pocketdev.sh` sits
at the repo root now; the other scripts moved to `lib/`.

🇧🇷 Menu central: `pocketdev` (atalho `pd`) junta sessão, Doctor,
instalar/atualizar, restore, cheatsheet e desinstalar num menu
numerado que se adapta ao estado do celular (Enter instala quando o
kit ainda não está instalado, e abre a sessão tmux depois). O menu
só chama os scripts que já existiam — dry-run, confirmações, flags
e manifesto de pacotes iguais, e cada script continua funcionando
sozinho (`pocketdev doctor`, `dev`, `pd-restore`...). O instalador
anota a pasta do kit (`~/.config/pocketdev/kit-dir`) pra
atualizar/desinstalar de qualquer lugar; o desinstalador remove o
menu e esse registro também. O Doctor mostra se o menu está
instalado (só informação, nota igual). Na raiz só fica o
`pocketdev.sh`; os outros scripts foram pra `lib/`.

## v0.3.9 — 2026-12-22

🇺🇸 Package manifest: installer records only the packages it
installed; uninstaller removes exactly those, never packages you
already had. No manifest, no package removal.

🇧🇷 Manifesto de pacotes: o instalador anota só os pacotes que
instalou; o desinstalador remove exatamente esses, nunca os que
você já tinha. Sem manifesto, nenhum pacote é removido.

## v0.3.8 — 2026-12-22

🇺🇸 Interactive uninstall menu: kit only / + restore / +
packages / everything, with confirmation. Flags and dry-run
unchanged outside a terminal; `--menu` forces it.

🇧🇷 Menu interativo no desinstalador: só o kit / + restaurar /
+ pacotes / tudo, com confirmação. Flags e dry-run iguais fora
de terminal; `--menu` força o menu.

## v0.3.7 — 2026-12-22

🇺🇸 Uninstaller: `uninstall.sh` / `pd-uninstall`, dry-run by
default. Removes kit configs only when identical to the kit's
(your modifications stay), removes generated files and scripts,
`--restore` brings the newest backup back first, `--packages`
also uninstalls kit packages. Backups are never deleted.

🇧🇷 Desinstalador: `uninstall.sh` / `pd-uninstall`, dry-run por
padrão. Remove configs do kit só quando idênticas às do kit (suas
modificações ficam), remove arquivos gerados e scripts,
`--restore` traz o backup mais novo de volta antes, `--packages`
desinstala também os pacotes do kit. Backups nunca são apagados.

## v0.3.6 — 2026-12-22

🇺🇸 Optional services extra, mirroring the maintainer's own
phone: yes in the installer menu (or `--with-services`) makes fish
start sshd + termux-wake-lock on every opening, via a generated
`pocketdev-services.fish`. Off by default — battery cost, and SSH
should use keys. Doctor reports whether services are on.

🇧🇷 Extra de serviços opcional, espelhando o celular do autor:
sim no menu do instalador (ou `--with-services`) faz o fish subir
sshd + termux-wake-lock a cada abertura, via um
`pocketdev-services.fish` gerado. Desligado por padrão — gasta
bateria, e SSH deve usar chave. O Doctor mostra se está ligado.

## v0.3.5 — 2026-12-22

🇺🇸 The `proj` shortcut the README promised now exists: it opens
zoxide's fuzzy folder picker (`zi`), with a clear message when
zoxide isn't installed. CHEATSHEET gained the `z`/`zi` shortcuts.

🇧🇷 O atalho `proj` que o README prometia agora existe: abre a
busca fuzzy de pastas do zoxide (`zi`), com mensagem clara quando
o zoxide não está instalado. CHEATSHEET ganhou os atalhos `z`/`zi`.

## v0.3.4 — 2026-12-22

🇺🇸 Fastfetch greeting in both places: inside the first tmux pane
on session creation, and in the plain fish session after detaching
(or when a new Termux session stays in fish while tmux is attached
elsewhere).

🇧🇷 Fastfetch de boas-vindas nos dois lugares: dentro do primeiro
painel do tmux ao criar a sessão, e na sessão normal do fish ao
desanexar (ou quando uma nova sessão do Termux fica no fish com o
tmux anexado em outro lugar).

## v0.3.3 — 2026-12-22

🇺🇸 The kit went bilingual and easier to drive: README in English
(`README.md`) and Portuguese (`README.pt-BR.md`), an interactive
restore menu (pick a backup by number, prune included), optional
extras as yes/no questions in the installer menu (yazi, local
Gitea, fish as default shell), fastfetch greeting inside the
first tmux pane (it used to hide behind the tmux screen), and
this changelog with the full
version history.

🇧🇷 O kit ficou bilíngue e mais fácil de operar: README em inglês
(`README.md`) e português (`README.pt-BR.md`), menu interativo no
restore (escolhe o backup pelo número, com prune), extras opcionais
como perguntas sim/não no menu do instalador (yazi, Gitea local,
fish como shell padrão), fastfetch de boas-vindas dentro do
primeiro painel do tmux (antes ficava escondido atrás da tela
do tmux) e este changelog com o histórico completo.

## v0.3.2 — 2026-12-22

🇺🇸 Born from r/termux feedback: **`restore.sh`** to roll back to
backed-up configs — dry-run by default like the installer, it saves
your current configs before restoring (a restore can itself be
undone), reinstalling creates no duplicate backup for unchanged
configs, and `--prune` cleans old backups keeping the newest ones.
tmux is no longer the shell: `Ctrl+A d` (detach) returns to fish
instead of closing Termux, fastfetch only shows when the session is
created (no duplicates on reattach or new Termux sessions), and if
the session is already attached elsewhere, a new Termux session
stays in plain fish. **yazi** joined as an option (`--with-yazi`,
shortcut `yy`) for those who prefer it over ranger — ranger stays.

🇧🇷 A partir do feedback da comunidade no r/termux: chegou o
**`restore.sh`** pra voltar pras configs salvas no backup — dry-run
por padrão igual ao instalador, ele salva suas configs atuais antes
de restaurar (o restore também tem volta), reinstalar não cria
backup duplicado de config que não mudou, e `--prune` limpa os
backups antigos mantendo os mais novos. E o tmux não é mais o
shell: `Ctrl+A d` (detach) volta pro fish em vez de fechar o
Termux, o fastfetch só aparece na criação da sessão (não duplica
ao reanexar nem ao abrir outra sessão do Termux) e, se a sessão já
estiver anexada em outro lugar, a nova sessão fica no fish puro. E
o **yazi** entrou como opção (`--with-yazi`, atalho `yy`) pra quem
prefere ele ao ranger, sem tirar o ranger de ninguém.

## v0.3.1 — 2026-12-21

🇺🇸 The **GitHub CLI (`gh`)** now ships in every profile — Dev + AI,
Dev raiz and Vibe code — to clone, create repositories and publish
projects straight from the phone. Doctor also started checking that
`gh` is installed. After installing, connect your account once with
`gh auth login`.

🇧🇷 O **GitHub CLI (`gh`)** agora entra em todos os perfis — Dev +
AI, Dev raiz e Vibe code — pra clonar, criar repositórios e
publicar projetos direto do celular. O Doctor também passou a
conferir se o `gh` está instalado. Depois de instalar, conecte sua
conta uma vez com `gh auth login`.

## v0.3 — 2026-12-21

🇺🇸 Configs revised from a real Termux setup: modular Neovim (init
+ config/lazy + plugins), tmux in `usr/etc` with truecolor and
Android clipboard, lean fastfetch, ranger with light previews, htop
sorted by CPU, lean extra keys in `termux.properties`, Git/Python/
Node shortcuts in fish and optional local Gitea. No personal data:
session, user and secrets are yours.

🇧🇷 Configs revisadas a partir de um setup real de Termux: Neovim
modular (init + config/lazy + plugins), tmux em `usr/etc` com
truecolor e clipboard do Android, fastfetch enxuto, ranger com
preview leve, htop ordenado por CPU, teclas extras enxutas no
`termux.properties`, atalhos de Git/Python/Node no fish e Gitea
local opcional. Nada de dado pessoal: sessão, usuário e segredos
são seus.
