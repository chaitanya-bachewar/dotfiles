<div align="center">

# dotfiles

**Fedora Linux 45 · niri + DankMaterialShell · fish · Tokyo Night**

A complete, reproducible daily-driver desktop: scrollable tiling Wayland compositor, a modular shell, themed terminals, fish + prompt, and one command to put it all on a fresh laptop.

[![Fedora 45](https://img.shields.io/badge/Fedora-45-51A2DA?style=flat-square&logo=fedora&logoColor=white)](https://fedoraproject.org/)
[![Wayland](https://img.shields.io/badge/Wayland-niri%2026.04-FFA500?style=flat-square&logo=wayland&logoColor=white)](https://github.com/YaLTeR/niri)
[![Shell](https://img.shields.io/badge/shell-fish%204-8A2BE2?style=flat-square&logo=gnu-bash&logoColor=white)](https://fishshell.com/)
[![Theme](https://img.shields.io/badge/theme-Tokyo%20Night-1A1B26?style=flat-square)](https://github.com/folke/tokyonight.nvim)

<br>

<a href="assets/overview.mp4">
  <img src="assets/screenshots/video-poster.png" alt="Watch the 45 second setup overview" width="100%">
</a>

**▶ Watch the 45-second overview** ([MP4](assets/overview.mp4))

</div>

## Screenshots

<table>
  <tr>
    <td width="50%" align="center">
      <a href="assets/screenshots/launcher.png"><img src="assets/screenshots/launcher.png" alt="DMS launcher over a fish + fastfetch desktop" width="100%"></a>
      <sub><b>DankMaterialShell launcher</b> — search apps, settings and plugins</sub>
    </td>
    <td width="50%" align="center">
      <a href="assets/screenshots/workflow.png"><img src="assets/screenshots/workflow.png" alt="fish + fastfetch and btop tiled side by side in niri" width="100%"></a>
      <sub><b>Terminal workflow</b> — fish + fastfetch and btop tiled side by side</sub>
    </td>
  </tr>
</table>

## What's inside

- **Compositor** — [niri](https://github.com/YaLTeR/niri) 26.04, a scrollable-tiling Wayland compositor: columns and workspaces, overview, rounded corners, custom wallpaper. Config in `~/.config/niri/config.kdl` and `~/.config/niri/dms/*.kdl` (bar, binds, layout).
- **Desktop shell** — [DankMaterialShell](https://github.com/DuckingLabs/dms) (DMS) from the `duxlabs/dms` COPR: top bar with media pill, workspaces, clock, weather and status; launcher; control center; notification center; dashboard; lock screen.
- **Terminals** — kitty, ghostty and alacritty sharing the same Dank/Tokyo Night palette.
- **Shell & prompt** — fish 4 with oh-my-posh, `fisher` plugins (including `rose-pine/fish`), and a themed prompt.
- **System info & eye candy** — fastfetch with custom theme and logo, btop, cava.
- **Theming** — Tokyo Night / Rosé Pine colours, GTK 3/4 + Qt (qt5ct/qt6ct), Dux icon theme, **Bibata-Modern-Classic** cursor, JetBrains Mono + Inter fonts, and the **Recoolor** watcher service for theme switching.
- **Apps & utilities** — Dux apps (`dfiles`, etc.), `wl-clipboard`, and the rest of the package list managed by `install.sh`.

## Install on a new laptop

Fresh **Fedora Workstation 45** install, logged into a desktop session, then run **one command**:

```bash
curl -fsSL https://raw.githubusercontent.com/chaitanya-bachewar/dotfiles/main/install.sh | bash
```

The installer will:

1. Enable the required repos (COPR + RPM Fusion) and install packages — git, fish, kitty, ghostty, alacritty, niri, DMS / Dux apps, fonts, icons, btop, cava, fastfetch, oh-my-posh, and more.
2. Back up any existing config files to `~/.dotfiles-backup/<timestamp>/`, then copy this repo's `home/` files into `$HOME`.
3. Install the bundled **Bibata-Modern-Classic** cursor theme.
4. Apply the GTK/GNOME theme settings with `dconf`.
5. Set your login shell to **fish** and install the fish plugins (`fisher`, `rose-pine/fish`).
6. Enable the Recoolor theme watcher service.

Then log out and back in (or reboot) and pick the **niri** session.

<details>
<summary><b>Already cloned the repo?</b></summary>

<br>

```bash
~/dotfiles/install.sh
```

Only want the config files and no package installation?

```bash
~/dotfiles/install.sh --config-only
```

</details>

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
  overview.mp4                  45-second overview video
  screenshots/                  README screenshots + video poster
dconf/
  gnome-theme.dconf   GTK/GNOME interface settings
install.sh            one-command installer
```

## Not included (secrets / machine-specific / third-party)

These are intentionally **not** in the repo:

- **Secrets and auth** — `~/.config/gh`, `~/.claude*`, `~/.config/opencode`, SSH/GPG keys, browser profiles/cookies, `fish_variables`.
- **Machine-specific** — niri `dms/outputs.kdl` and `monitors.xml` (monitor layout), logs, caches. Set up your monitor layout once after installing.
- **Third-party apps installed outside dnf** — **Wispr Flow**, **Blip**, **Nuvio** RPM, **Metrolist** AppImage, Firefox PWA profiles, opencode/claude local binaries. Install these manually if you use them.

## After installing

Set your Git identity and GitHub login:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
gh auth login -h github.com -p https -w
```

## Changing the setup later

Edit the files in `~/dotfiles/home/...` (copy a file back from `~/.config/...` into `~/dotfiles/home/.config/...` if you changed it live), then:

```bash
cd ~/dotfiles
git add -A
git commit -m "update config"
git push
```

## What does "dotfiles" mean?

The files and folders in your home directory whose names start with a dot (`.`) — like `~/.bashrc`, `~/.gitconfig`, and everything under `~/.config/`. They hold your app and desktop settings. Sharing them lets someone else (or future-you on a new laptop) reproduce the same setup with one command.
