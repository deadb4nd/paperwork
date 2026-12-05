# paperwork

Personal dotfiles/configs in one repo, synced across Linux/macOS with symlinks.

## What's included

- `config/nvim` -> `~/.config/nvim`
- `config/alacritty` -> `~/.config/alacritty`
- `config/starship.toml` -> `~/.config/starship.toml`
- `config/btop` -> `~/.config/btop`
- `config/bat` -> `~/.config/bat`
- `config/fastfetch` -> `~/.config/fastfetch`
- `config/tmux` -> `~/.config/tmux`
- `dotfiles/.zshrc` -> `~/.zshrc`
- `dotfiles/.tmux.conf` -> `~/.tmux.conf`
- `dotfiles/.zprofile` -> `~/.zprofile`
- `dotfiles/.profile` -> `~/.profile`
- `dotfiles/.gitconfig` -> `~/.gitconfig`

## First-time setup (new machine)

```sh
git clone https://github.com/deadb4nd/paperwork.git ~/paperwork
cd ~/paperwork
./install.sh
```

`install.sh` creates symlinks into `~/.config` / `~`. Existing files are backed up to `~/.config-backups/paperwork-<timestamp>/`.

Preview without changes:

```sh
./install.sh --dry-run
```

## Day-to-day sync (one command)

After the first install, configs are symlinked into this repo, so pulling is enough:

```sh
cd ~/paperwork && git pull
```

Or use the helper:

```sh
./sync.sh            # pull latest
./sync.sh --install  # pull + re-run install (safe/idempotent)
```

## Push changes from the current machine

```sh
./sync.sh --push "chore: update nvim config"
```

## Notes

- Secrets/tokens/app caches are intentionally not included.
- `nvim` is stored as plain files here (its original `.git` history is not vendored).
- Some shell aliases/settings in `.zshrc` are Linux-specific; macOS-only tweaks can be guarded with OS checks in the shell config.
