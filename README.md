```text
┌─ lipe@termux: ~/pocketdev-kit ─────────────────────────────┐
│  >_ PocketDev Kit                                           │
│  your phone is your coding PC                               │
└─────────────────────────────────────────────────────────────┘
```

# PocketDev Kit — your phone is your coding PC

🇺🇸 **English** · 🇧🇷 [Português](README.pt-BR.md)

Plenty of devs don't have a PC, but they do have an Android phone.
PocketDev Kit turns that phone into a real development environment,
with one command:

| Piece | What it's for |
|---|---|
| **Termux** | Linux terminal on Android, no root |
| **fish or zsh** | shell with autocomplete and suggestions (type less on a phone) |
| **tmux** | sessions that survive switching apps |
| **OpenCode** (Hope2333 build) | AI coding agent working with you |
| **Neovim + plugins or Vim** | lightweight editor: theme, fuzzy search, git, shortcuts |
| **ranger or yazi** | terminal file manager with previews |
| **fastfetch + htop** | system info and processes, phone-sized |
| **Git + GitHub CLI (`gh`)** | version, clone, create repos and publish straight from the phone (every profile) |
| **Python, Node.js LTS** | the base for real programming (full profile) |
| **Local Gitea** (optional) | your own Git server on the phone, 127.0.0.1 only |
| git, ripgrep, fzf, fd, bat, eza | the modern toolbox |


## ~/your-way

Your phone, your setup. Installing asks your style first, then
**Recommended or Customize**:

- **Style** — **Dev + AI** (everything), **Root Dev** (editor and
  tools, no AI) or **Vibe code** (OpenCode as the agent, lean kit)
- **Recommended** — fish + Neovim + ranger, zero extra questions
- **Customize** — shell **fish or zsh**, files **ranger, yazi, both
  or none**, editor **Neovim or Vim**, tmux session **full, lean,
  no AI or code only**, languages **Python, Node, both or none**,
  plus local Gitea and sshd + wake-lock extras
- **Language** — **English or Português**, asked on first open and
  followed by the whole kit (menu, installer, Doctor, restore,
  uninstall, cheatsheet)

Your choices are saved in `~/.config/pocketdev/choices` and respected
everywhere: the Doctor only scores what you picked, the tmux session
opens your editor and file manager, and updating keeps them.

## ~/install

Prerequisites: Termux installed from **F-Droid or GitHub** (the Play
Store version is outdated) and packages up to date. First thing:

```sh
pkg update && pkg upgrade
```

That refreshes the lists and upgrades the packages Termux shipped
with — it can take a while and ask for confirmation; if a lot
updates, close and reopen Termux afterwards. If `pkg update` fails with a mirror/repository error (it happens: the
server hosting the packages goes down or is slow on your network),
switch mirrors before installing anything:

```sh
termux-change-repo
```

On the screen that opens: pick **Mirror group** (arrows to navigate,
space to select, Enter to confirm), then **All mirrors**. It tests
the mirrors and picks one that answers. Then run
`pkg update && pkg upgrade` again.
The kit installer also detects this failure and offers to open
`termux-change-repo` on the spot, so nobody gets stuck on a cryptic
apt error.

Recommended way — **git clone** (you can read the code before running
it, and update later with `git pull`):

```sh
pkg install git
git clone https://github.com/Liiipe10BR/pocketdev-kit
cd pocketdev-kit
sh pocketdev.sh                     # central menu: Enter installs the kit
```

No git? Plan B is downloading the tarball with curl — download, look,
then run. No blind `curl | sh`:

```sh
pkg install curl tar
curl -L https://github.com/Liiipe10BR/pocketdev-kit/archive/refs/heads/main.tar.gz -o pocketdev.tar.gz
tar xzf pocketdev.tar.gz
cd pocketdev-kit-main
sh pocketdev.sh                     # central menu: Enter installs the kit
```

`pocketdev.sh` is the kit's **central menu**: tmux session, Doctor,
install/update, restore, cheatsheet, language and uninstall, all
numbered in one place (once installed it becomes the `pocketdev`
command, alias `pd`). The first time it opens, it asks your
language — **English or Português** — saves it in
`~/.config/pocketdev/language`, and the whole kit (menu, installer,
Doctor, restore, uninstall) follows it. Change it anytime in the
menu or with `pocketdev lang en|pt`. Before it's installed, the
menu shows only install, restore (when backups exist), help and
language. Installing asks your style, then **Recommended or
Customize** — the full list of options is in **~/your-way** above.
Yes/no questions accept `y`/`yes` and `s`/`sim` in both languages,
so switching language never traps you at a confirmation.
Without the menu, the shortcuts are `--profile raiz|vibe|ambos` and
`--shell fish|zsh --files ranger|yazi|both|none --editor nvim|vim
--langs both|python|node|none --lang en|pt --set-shell`.
Technical profiles:
- `essential` — shell, tmux, editor, files, fastfetch, htop, Git, GitHub CLI and base tools
- `full` — essential + Python, Node.js LTS, SSH, lazygit, zoxide
- `ai` — full + OpenCode (native Hope2333/opencode-termux build)
- `--with-gitea` — adds a local Gitea (127.0.0.1:3000 only, registration closed,
  `gitea-start`/`gitea-stop`/`gitea-backup` scripts)
- `--with-services` — your shell starts **sshd + termux-wake-lock**
  on every opening (battery cost; use SSH keys)

Without `--yes`, the installer only shows the plan and changes
nothing (dry-run). Existing configs are saved to
`~/.pocketdev-backup-<timestamp>` before anything is touched.

To go back, there's **restore** — also safe by default, without
`--yes` it only shows the plan:

```sh
pocketdev restore            # interactive menu: pick a backup by number
pocketdev restore --list     # list available backups (with sizes)
pocketdev restore --yes      # restore the newest backup for real
pocketdev restore --prune    # show old backups beyond the newest 3
pocketdev restore --prune --yes  # delete the old ones, keep the newest 3
```

Reinstalling doesn't duplicate backups: a config that's already
identical to the kit's is skipped (`unchanged`), so running the
installer again without changes creates no new folder.

Before restoring, your current configs are saved to
`~/.pocketdev-pre-restore-<timestamp>`, so a restore can itself be
undone. After installing, the same script lives at
`~/bin/pocketdev-restore`.

## ~/update

PocketDev checks for a new version by itself — politely, and the
menu never waits for the network. At most **once a week**, when
the menu opens, the check runs detached in the background and
the menu opens instantly; if it finds a new version, the
question appears on the **next** menu open (never interrupting a
menu already on screen, never on quit): update now, later (a
week of silence), or skip this version (never mentioned again).
Enter means later; nothing installs without a deliberate "1",
and offline is silence. The question shows short patch notes
(what is new, what got fixed) when they could be fetched.
Updating keeps your profile and choices.

```sh
pocketdev update          # check right now, don't wait for the week
pocketdev update off      # turn the weekly check off (on brings it back)
```

The manual way still works too — inside the kit folder:

```sh
cd ~/pocketdev-kit
git pull
pocketdev                           # central menu, item 3 (or: sh lib/install.sh)
```

`git pull` downloads only what changed. Running the installer again
applies the new stuff (backing up your current configs, as always)
and you pick your profile in the menu again — keep the same one or
switch.

## ~/daily-use

```sh
pocketdev             # central menu (alias: pd) — session, doctor, everything
dev ~/my-project      # opens the session (windows from your preset)
doctor                # grades your setup and lists what's missing
ai                    # OpenCode, straight away
v file.js             # Neovim
rr                    # ranger (exits in the folder you stopped at)
yy                    # yazi (if you chose it; q exits in the folder, Q doesn't)
pd-restore            # back to a config backup (dry-run without --yes)
pocketdev update      # check for a new kit version now (weekly check is automatic and quiet)
proj                  # jump to a project folder with fuzzy search
gh auth login         # connect your GitHub account (once)
gh repo create my-project --public --source=. --push
```

Full shortcuts in `CHEATSHEET.md`.

## ~/honest-notes

- Neovim's first launch downloads plugins (needs internet, once).
  Without internet it still opens, just without plugins:
  `POCKETDEV_NVIM_NO_PLUGINS=1 nvim`
- Treesitter is optional (`POCKETDEV_TREESITTER=1 nvim`) because
  compiling parsers on a phone is slow and eats battery.
- The `ai` profile's OpenCode uses the official installer from the
  Hope2333/opencode-termux project. If you already have OpenCode,
  it's kept.
- Want a package that isn't in Termux's official repository?
  [TUR (Termux User Repository)](https://github.com/termux-user-repository/tur)
  is a community repository of prebuilt packages:
  `pkg install tur-repo`. PocketDev doesn't need it — install it
  only if you'll use something from there, and take TUR package
  issues to the TUR project, not the official Termux forum.
- Always `git push`. Phones break, get lost and get stolen — it's
  your work machine, not your backup.

## ~/whats-new-v0.6.3

The update question shows short patch notes now: what is new
and what got fixed, at most 5 lines in your language, above the
update now / later / skip options. The notes travel with the
background check and are cached for the next menu open; if they
cannot be fetched, the question appears without them — notes
never block updating.

## ~/whats-new-v0.6.2

The tmux session is yours to shape now. Customize asks which
windows `dev` opens: **full** (`agent | editor | files | dev | git`),
**lean** (`agent | editor | dev`), **no AI**
(`editor | files | dev | git`) or **code only** (`editor | dev`).
A fresh install defaults to the preset that matches your style
(Dev + AI full, Root Dev no AI, Vibe code lean); updating an older
install keeps the classic five until you pick otherwise. Changing
the preset applies to the next new session — a running one is
never rebuilt or killed. The weekly update check also moved to
the background: opening the menu starts it detached (at most
once a week) and opens instantly, even on bad network; the
update question appears on the next menu open. `pocketdev
update` still checks right now.

## ~/whats-new-v0.6.1

Yazi gets a real kit config, like ranger always had: phone-sized
columns, natural sort with folders first, hidden files hidden
(`.` toggles), contained image previews for weaker phones, text
opening in your chosen editor, and the same quick jumps as
ranger (`gh` home, `gd` Downloads, `gc` ~/.config). And `yy`
(and `rr`) are functions now, not aliases: quit the file manager
and your shell stays in the folder you stopped at — in yazi,
`q` quits into that folder, `Q` quits without moving.

## ~/whats-new-v0.6.0

The kit notices new versions now, without being Windows about
it: a check at most once a week, only when the menu opens, one
question (update now / later / skip this version), Enter means
later, "later" buys a week of silence, a skipped version is
never mentioned again, and nothing installs by itself.
`pocketdev update` checks on demand; `pocketdev update off`
turns the weekly check off.

## ~/whats-new-v0.5.9

The whole install has a loading line: apt and the OpenCode
script run with diagnostics in log files, and the installer
shows one live line naming what's installing now — percentage,
current package (7/26), MB downloaded, elapsed time, each
package checked off as it lands. Nothing invented: the MB come
from apt's own numbers. `POCKETDEV_VERBOSE=1` shows the raw
output; on failure the end of the log is printed. And since
OpenCode is 64-bit only, a 32-bit phone now gets a plain
warning and skips it instead of failing mid-install.

## ~/whats-new-v0.5.8

The menu owns the screen: opening `pd` clears the terminal
before the menu appears, picking an option clears it again
before that option runs, and coming back to the menu clears
too. Scrollback stays, invalid options keep their error
visible, pipes see no escape codes, and
`POCKETDEV_NO_CLEAR=1` turns it off.

## ~/whats-new-v0.5.7

The motd learned to be quiet: the installer leaves
`$PREFIX/etc/motd` with a single line — **Welcome to Termux!** —
instead of the stock wall of text on every new session. The
original is backed up like every other config, so restore
brings it back.

## ~/whats-new-v0.5.6

The profile name learned English too: "Dev raiz" is **Root Dev**
in the English UI now (menu, installer, Doctor).

## ~/whats-new-v0.5.5

One keypress is enough: the menu reads a single key, Vim-motion
style — `q` quits and 1-7 pick without Enter, Enter still means
the default.

## ~/whats-new-v0.5.4

The menu updates itself: on open, if the kit folder has a newer
version (say, after a `git pull`), the installed menu swaps its
own `~/bin` copy, refreshes doctor/session/restore/uninstall too,
and reopens on the new version. No more option 3 just to receive
the new menu.

## ~/whats-new-v0.5.3

The anglerfish lamp from the site now lives in the menu: it hangs
from the header's top border, swinging gently while the menu waits
for your choice, wire leaning with the swing. It only animates on
a real, wide-enough terminal, respects NO_COLOR, and
`POCKETDEV_NO_ANIMATION=1` keeps it still. The header box got a
closed right border and widens on roomy terminals (62+ columns)
so profile/choices info has space to grow.

## ~/whats-new-v0.5.2

The kit now speaks your language. The first time the menu opens it
asks **English or Português**, saves the answer in
`~/.config/pocketdev/language`, and everything follows it: central
menu, installer, Doctor, restore, uninstall, session messages and
the cheatsheet (`CHEATSHEET.en.md` / `CHEATSHEET.md`). Change it
anytime in the menu (option 6) or with `pocketdev lang en|pt`;
`--lang en|pt` works on the installer and friends, and
`POCKETDEV_LANG=en|pt` overrides for a single run. Updating from
v0.5.x asks once too, with Enter keeping Portuguese. Uninstall is
now menu option 7 (language took 6, danger stays last).

## ~/whats-new-v0.5.1

A dead mirror no longer blocks installation: if `pkg update` fails,
the installer explains the problem, offers to open
`termux-change-repo` (Mirror group → All mirrors) on the spot and
retries — and the prerequisites above teach the same path before
cloning.

## ~/whats-new-v0.5.0

First install simplified, choices respected: the pre-install menu
shows only install/restore/help, and installing is style →
**Recommended** (zero extra questions) or **Customize** (fish or
zsh, ranger or yazi, Neovim or Vim, Python/Node). Choices are saved
to `~/.config/pocketdev/choices` — Doctor and tmux session follow
them, updates keep them. Zsh and Vim ship real kit configs.

## ~/whats-new-v0.4.0

Central menu: `pocketdev` (alias `pd`) puts session, Doctor,
install/update, restore, cheatsheet and uninstall in one numbered
menu that adapts to the phone — Enter installs the first time and
opens the session afterwards. The menu only calls the existing
scripts: dry-run, confirmations and the package manifest are
unchanged, and the old shortcuts (`dev`, `doctor`, `pd-restore`)
still work. Only `pocketdev.sh` sits at the repo root — the other
scripts live in `lib/`.

## ~/whats-new-v0.3.9

Fair uninstall: the installer now records which packages it
actually installed (`~/.config/pocketdev/installed-packages`).
Packages you already had are never removed — and with no
manifest, the uninstaller removes no packages at all.

## ~/whats-new-v0.3.8

The uninstaller got a menu too: run `pd-uninstall` in a terminal
and pick — kit only, kit + restore your backup, kit + packages,
or everything — then confirm. Flags and dry-run still work
outside a terminal.

## ~/whats-new-v0.3.7

Didn't like it? Now there's a way out: `pd-uninstall` (or
`pocketdev uninstall`) removes the kit — dry-run by default, configs
you modified are kept, `--restore` brings your newest backup
back, and `--packages` also removes the kit's packages. Your
backups are never deleted by the uninstaller.

## ~/whats-new-v0.3.6

Optional services extra, like the maintainer's own phone:
answer yes in the installer menu (or `--with-services`) and fish
starts **sshd + termux-wake-lock** on every opening. Off by
default — it drains battery, and SSH should use keys. Turn it
off by reinstalling without the extra or deleting
`~/.config/fish/conf.d/pocketdev-services.fish`.

## ~/whats-new-v0.3.5

The promised `proj` shortcut now actually exists: it opens
zoxide's fuzzy folder picker (`zi`), with a clear message if
zoxide isn't installed.

## ~/whats-new-v0.3.4

Fastfetch greeting in both places now: inside the first tmux
pane when the session is created, and in the plain fish session
after detaching (or when a new Termux session stays in fish).

## ~/whats-new-v0.3.3

The kit went bilingual and easier to drive: **README in English and
Portuguese** ([English](README.md) · [Português](README.pt-BR.md)),
an **interactive restore menu** (pick a backup by number, no folder
names to memorize), **extras in the installer menu** (yazi, Gitea
and fish as default shell are now yes/no questions) and a
**[CHANGELOG.md](CHANGELOG.md)** with the full version history,
kept up to date with every release.

Full history: [CHANGELOG.md](CHANGELOG.md).

```text
lipe@termux ~ doctor
PocketDev score: 92/100
Verdict: ready to code from your phone.
```

## ~/support

PocketDev Kit is free and open source, and it stays that way. If it helps
you code from your phone — with or without a PC — you can support it on
[GitHub Sponsors](https://github.com/sponsors/Liiipe10BR) or
[Ko-fi](https://ko-fi.com/liiipe10br). Supporters get monthly dev notes
and a spot on the wall below. No feature is ever locked behind support.

### 💚 Supporters

<!-- supporters:start -->
*Be the first to appear here — [GitHub Sponsors](https://github.com/sponsors/Liiipe10BR) · [Ko-fi](https://ko-fi.com/liiipe10br)*
<!-- supporters:end -->

**Root Dev** supporters are listed first, highlighted. Thank you for
keeping dev on the phone possible, with or without a PC.

## ~/license

MIT — use it, change it, share it. See `LICENSE`.
