# dotfiles

My Fedora Linux desktop setup: **niri** Wayland compositor + **DankMaterialShell (DMS)**, **fish** shell, **kitty / ghostty / alacritty**, **oh-my-posh**, **fastfetch**, **btop**, **cava**, and the Tokyo Night / Rosé Pine theming produced by Recoolor.

> "Dotfiles" are the files and folders in your home directory whose names start with a dot (`.`), like `~/.bashrc`, `~/.gitconfig`, and everything under `~/.config/`. They hold your app and desktop settings. Sharing your dotfiles means sharing those config files so someone else (or future-you on a new laptop) can reproduce the same setup.

## Install on a new laptop (one command)

Fresh **Fedora Workstation (tested on Fedora 45)** install, logged into a desktop session:

```bash
curl -fsSL https://raw.githubusercontent.com/chaitanya-bachewar/dotfiles/main/install.sh | bash
```

The script will:

1. Install the packages (git, fish, kitty, ghostty, alacritty, niri, DMS/dux apps, fonts, icons, btop, cava, fastfetch, oh-my-posh, etc.) and enable the required COPR + RPM Fusion repos.
2. Back up any existing config files to `~/.dotfiles-backup/<timestamp>/`, then copy this repo's configs into `$HOME`.
3. Install the bundled **Bibata-Modern-Classic** cursor theme.
4. Apply the GTK/GNOME theme settings with `dconf`.
5. Set your login shell to **fish** and install the fish plugins (`fisher`, `rose-pine/fish`).
6. Enable the Recoolor theme watcher service.

Then log out and back in (or reboot) and pick the niri session.

Already cloned the repo? Just run:

```bash
~/dotfiles/install.sh
```

Only want the config files, no package installation?

```bash
~/dotfiles/install.sh --config-only
```

## Repo layout

```
home/                 Mirror of $HOME — copied as-is to your home directory
  .bashrc .bash_profile .Xresources .gitconfig
  .bashrc.d/recoolor.sh
  .config/
    fish/             config.fish, conf.d, themes, functions (no fish_variables)
    niri/             config.kdl + dms/*.kdl (outputs.kdl is machine-specific, not tracked)
    dms/              DankMaterialShell settings + firefox.css
    kitty/ alacritty/ ghostty/
    oh-my-posh/
    fastfetch/        config + logo image
    cava/ btop/
    gtk-3.0/ gtk-4.0/ qt5ct/ qt6ct/ kdeglobals
    dfiles/ recoolor/ systemd/user/
    background        wallpaper
assets/
  Bibata-Modern-Classic.tar.xz   cursor theme
dconf/
  gnome-theme.dconf   GTK/GNOME interface settings
install.sh            one-command installer
```

## Not included (secrets / machine-specific / third-party)

These are intentionally **not** in the repo:

- Secrets and auth: `~/.config/gh`, `~/.claude*`, `~/.config/opencode`, SSH/GPG keys, browser profiles/cookies, `fish_variables`.
- Machine-specific: niri `dms/outputs.kdl` and `monitors.xml` (monitor layout), logs, caches.
- Third-party apps installed outside dnf: **Wispr Flow**, **Blip**, **Nuvio** RPM, **Metrolist** AppImage, Firefox PWA profiles, opencode/claude local binaries. Install these manually if you use them.

After installing, set your Git identity and GitHub login:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
gh auth login -h github.com -p https -w
```

## Changing the setup later

Edit the files in `~/dotfiles/home/...`, then commit and push:

```bash
cd ~/dotfiles
git add -A
git commit -m "update config"
git push
```

(or copy the file you changed from `~/.config/...` back into `~/dotfiles/home/.config/...` first).
