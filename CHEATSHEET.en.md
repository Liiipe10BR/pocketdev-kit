# PocketDev — shortcuts for a small screen

## Central menu
- `pocketdev` (or `pd`) — menu with session, Doctor, install/update, restore, language and uninstall; Enter opens the session (before installing, the menu is lean: install, restore if a backup exists, help, language)
- `pocketdev doctor` · `pocketdev session ~/project` · `pocketdev restore` — direct shortcuts, no menu
- `pocketdev lang en|pt` — change the interface language (saved in `~/.config/pocketdev/language`)
- `pocketdev update` — check for a new version now (the menu already checks by itself in the background at most once a week on open, without freezing; the question appears on the next open; Enter = later, no nagging) · `pocketdev update off|on` turns the weekly check off/on
- In the repo, before installing: `sh pocketdev.sh`

## Session (tmux)
- `dev ~/project` — opens/reattaches to that project's session (one per folder; home = `pocketdev`); menu item 1 in `pd` lists open sessions, changes the preset, sets an extra window, restarts and closes
- `Ctrl-a` then `1`–`5` — switch window (your preset: full agent/editor/files/dev/git, lean agent/editor/dev, no AI editor/files/dev/git, code only editor/dev — change it in Customize, applies to the next new session)
- `Ctrl-a` then `|` — split vertically; `-` horizontally
- `Ctrl-a` then `h/j/k/l` — move between panes
- `Ctrl-a` then `d` — detach: back to the shell without closing Termux or killing the session (reattach with `dev` or by reopening Termux)
- Tapping the bottom bar also switches windows (mouse is on)

## Shell (fish or zsh — same shortcuts)
- `pd` central menu · `ai` OpenCode · `v` chosen editor · `rr` ranger · `yy` yazi · `doctor` simple colored diagnostic (`pocketdev doctor --full` detailed)
- `gs` git status · `gl` pretty git log · `ga/gc/gp/gpl` add/commit/push/pull
- `ll` detailed list · `lt` folder tree
- `z <name>` jump to a known folder (zoxide) · `zi`/`proj` pick with fuzzy search
- `mkcd folder` create and enter · `..` / `...` go up folders
- In fish, right arrow accepts the gray suggestion; the kit's zsh is lean, no plugins

## Neovim (leader = Space)
- `Space f f` find file · `Space f g` search text in the project
- `Space f b` open buffers · `Space f r` recent files
- `Space w` save · `Space q` quit · `Space e` explorer
- `Space |` / `Space -` split screen · `Ctrl-h/j/k/l` switch pane
- `gcc` comment line · `Space` alone shows the shortcuts (which-key)

## ranger
- Arrows or `h/j/k/l` navigate · `Enter` opens · `e` opens in Neovim
- `zh` show/hide hidden files
- `gh` home · `gc` ~/.config · `gd` Downloads
- `q` quits (with `rr`, you stay in the folder where you stopped)

## Backup and restore
- `pd-restore --list` — list config backups
- `pocketdev restore` in a terminal opens an interactive menu: pick the backup by number (Enter = newest), `p` prunes old ones, `q` quits
- `pd-restore` — in a terminal opens the menu; outside one, shows the plan (dry-run, changes nothing)
- `pd-restore --yes` — restores the newest backup (saves the current one first)
- `pd-restore --prune` — shows backups beyond the newest 3 (`--yes` deletes)

## yazi (if you chose it at install)
- `yy` opens · arrows or `h/j/k/l` navigate · `Enter` opens in your chosen editor
- `.` shows/hides hidden files · `gh` home · `gc` ~/.config · `gd` Downloads
- `q` quits and your shell stays in that folder · `Q` quits without moving
- Chose both? `rr` ranger and `yy` yazi live side by side

## Vim (if you chose it at install)
- `Space w` save · `Space q` quit · `Space e` explorer (leader = Space, same as Neovim)

## Termux mirror down
- `pkg update` failing with a mirror/repository error? Run `termux-change-repo`
- Choose **Mirror group** (arrows + space + Enter), then **All mirrors** — it tests them and picks one that answers
- Run `pkg update && pkg upgrade` again; the kit installer offers this path itself when it detects the failure

## GitHub CLI (`gh`)
- `gh auth login` — connect your GitHub account (once per device)
- `gh repo clone owner/repository` — clone a repository
- `gh repo create my-project --public --source=. --push` — create and publish the current folder
- `gh repo view --web` — open the current repository in the browser
- `gh pr status` — PRs related to you
- `gh issue list` — issues of the current repository

## OpenCode on Termux
- The virtual keyboard cannot send `Shift+Tab`: use `Ctrl-x` then `a`
  to switch agent (build/plan)
- Always run inside tmux (`dev`) so the session does not die when you switch apps
- Big task? Ask for a plan first, approve it, then let it execute

## Dev (full profile)
- `g` git · `py` python · `pip` python -m pip · `venv` create/activate .venv
- `nr` npm run · `ni` npm install
- `gitea-start` / `gitea-stop` / `gitea-backup` — local Gitea (if installed)
