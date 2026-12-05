# paperwork

One repo for my personal dotfiles/configs, meant to work across Linux and macOS.

The idea: clone once, run `./install.sh` once, then configs are **symlinked** into place. After that, updating another machine is just one command:

```sh
cd ~/paperwork && git pull
```

Repo: `https://github.com/deadb4nd/paperwork.git`

## What's included

### `config/` (symlinked into `~/.config/`)

- `nvim/` -> `~/.config/nvim`
- `alacritty/` -> `~/.config/alacritty`
- `starship.toml` -> `~/.config/starship.toml`
- `btop/` -> `~/.config/btop`
- `bat/` -> `~/.config/bat`
- `fastfetch/` -> `~/.config/fastfetch`
- `tmux/` -> `~/.config/tmux`

### `dotfiles/` (symlinked into `~/`)

- `.zshrc` -> `~/.zshrc`
- `.tmux.conf` -> `~/.tmux.conf`
- `.zprofile` -> `~/.zprofile`
- `.profile` -> `~/.profile`
- `.gitconfig` -> `~/.gitconfig`

## First-time setup (new machine)

```sh
git clone https://github.com/deadb4nd/paperwork.git ~/paperwork
cd ~/paperwork
./install.sh
```

What `install.sh` does:

- creates symlinks from this repo into `~/.config/` and `~/`
- if a real file/folder already exists at the destination, it moves it to a backup folder: `~/.config-backups/paperwork-<timestamp>/`
- is safe to re-run (idempotent) — if a symlink already points to the repo, it leaves it alone
- supports preview mode:

```sh
./install.sh --dry-run
```

Requirements: `bash`, `git`, and standard coreutils (`ln`, `mv`, `readlink`, etc.). `rsync` is not required for install.

## Day-to-day workflow

### Update another machine (one command)

Because files are symlinked into this repo, pulling is enough:

```sh
cd ~/paperwork && git pull
```

Or use the helper:

```sh
./sync.sh            # same as: git pull --rebase origin main
./sync.sh --install  # pull + re-run install (safe/idempotent, useful after adding new config entries)
```

### Push changes from the machine you edited on

Edit configs as usual (they point into `~/paperwork`), then:

```sh
cd ~/paperwork
./sync.sh --push "chore: update dotfiles"
```

Manual equivalent:

```sh
cd ~/paperwork
git add -A
git commit -m "chore: update dotfiles"
git push
```

## Adding more configs later

1. Copy the config into the repo (example): `cp -r ~/.config/kitty ~/paperwork/config/kitty`
2. Add the name to the `config` loop in `install.sh` (and optionally to this README).
3. Run `./install.sh` to create the symlink.
4. Commit and push:

```sh
cd ~/paperwork
git add -A
git commit -m "feat: add kitty config"
git push
```

## Notes

- **Secrets are not included** (tokens, cookies, credentials, app caches, browser profiles, etc.).
- `.gitignore` excludes common junk (`.DS_Store`, swap files, backup files).
- This is a curated config set (not a blind copy of all `~/.config`), to avoid machine-specific bloat and sensitive data.
- `nvim` is stored as plain files in this repo (no embedded `.git` history).
- Some shell settings may be OS-specific (Linux/macOS). If needed, guard platform-specific bits in `.zshrc` with OS checks.
- Existing files are never deleted without backup; backups go to `~/.config-backups/`.
