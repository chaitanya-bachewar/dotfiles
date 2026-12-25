#!/usr/bin/env bash
# One-command installer for chaitanya-bachewar/dotfiles
# Tested on Fedora Linux 45 (Workstation) with niri + DankMaterialShell (DMS).
#
# Usage (on a fresh Fedora install):
#   curl -fsSL https://raw.githubusercontent.com/chaitanya-bachewar/dotfiles/main/install.sh | bash
#
# Or from an existing clone:
#   ./install.sh
# Config-only (no dnf / sudo):
#   ./install.sh --config-only

set -euo pipefail

REPO_URL="https://github.com/chaitanya-bachewar/dotfiles.git"
DEFAULT_DIR="$HOME/dotfiles"

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
log()  { printf "${GREEN}==>${NC} %s\n" "$*"; }
warn() { printf "${YELLOW}!! ${NC}%s\n" "$*" >&2; }

# ---------------------------------------------------------------------------
# If this script was piped from the internet, clone the repo and re-run it
# from there so the bundled config files and cursor archive are available.
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ ! -d "$SCRIPT_DIR/home" ] || [ ! -f "$SCRIPT_DIR/install.sh" ]; then
  log "Downloading dotfiles to $DEFAULT_DIR..."
  if [ -d "$DEFAULT_DIR/.git" ]; then
    git -C "$DEFAULT_DIR" pull --ff-only
  else
    if [ -e "$DEFAULT_DIR" ]; then
      warn "$DEFAULT_DIR already exists but is not a git clone. Move it away and retry."
      exit 1
    fi
    git clone "$REPO_URL" "$DEFAULT_DIR"
  fi
  exec "$DEFAULT_DIR/install.sh" "$@"
fi

DOTFILES="$SCRIPT_DIR"
CONFIG_ONLY=0
[ "${1:-}" = "--config-only" ] && CONFIG_ONLY=1

# ---------------------------------------------------------------------------
# 1. Packages (Fedora)
# ---------------------------------------------------------------------------
install_packages() {
  if ! command -v dnf >/dev/null 2>&1; then
    warn "dnf not found. Skipping package install (this installer targets Fedora)."
    return
  fi

  log "Installing core Fedora packages..."
  sudo dnf install -y \
    git curl gh fish \
    kitty ghostty alacritty \
    matugen fuzzel waybar swaylock xwayland-satellite wtype brightnessctl playerctl \
    btop cava fastfetch oh-my-posh \
    jetbrains-mono-fonts-all material-symbols-fonts \
    fontawesome-7-free-fonts fontawesome-7-brands-fonts rsms-inter-fonts \
    adw-gtk3-theme gnome-tweaks gnome-extensions-app gnome-shell-extension-gsconnect \
    xarchiver speedtest-cli qt6-qtmultimedia \
    || warn "Some core packages failed to install; continuing."

  log "Enabling COPR repositories for niri/DMS and the icon theme..."
  sudo dnf install -y dnf5-plugins dnf-plugins-core >/dev/null 2>&1 || true
  sudo dnf copr enable -y duxlabs/dms || warn "Could not enable duxlabs/dms COPR."
  sudo dnf copr enable -y rivenirvana/morewaita-icon-theme || warn "Could not enable morewaita COPR."

  log "Installing niri / DMS packages..."
  sudo dnf install -y \
    niri dms dms-cli \
    dux-icons dux-gop dux-files dux-edit dux-search dux-greeter dux-qt-runtime \
    morewaita-icon-theme \
    || warn "Some niri/DMS packages failed to install; continuing."

  if ! rpm -q rpmfusion-free-release >/dev/null 2>&1; then
    log "Adding RPM Fusion repositories (for ffmpeg)..."
    FEDORA_VER="$(rpm -E %fedora)"
    sudo dnf install -y \
      "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
      "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm" \
      || warn "Could not add RPM Fusion."
  fi
  sudo dnf install -y ffmpeg || warn "Could not install ffmpeg (optional)."

  if ! rpm -q recoolor >/dev/null 2>&1; then
    log "Installing Recoolor (theme switcher)..."
    sudo dnf install -y \
      "https://github.com/CJTS15/recoolor/releases/download/v1.5.4/recoolor-1.5.4-1.fc44.x86_64.rpm" \
      || warn "Could not install Recoolor (optional)."
  fi
}

# ---------------------------------------------------------------------------
# 2. Copy dotfiles (with backup of anything being replaced)
# ---------------------------------------------------------------------------
install_configs() {
  local backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  local backed_up=0

  log "Copying configuration files to $HOME ..."
  while IFS= read -r -d '' src; do
    local rel="${src#"$DOTFILES/home/"}"
    local dest="$HOME/$rel"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mkdir -p "$backup_dir/$(dirname "$rel")"
      cp -a "$dest" "$backup_dir/$rel"
      backed_up=1
    fi
  done < <(find "$DOTFILES/home" -type f -print0)

  mkdir -p "$HOME/.config" "$HOME/.local/share/icons"
  cp -a "$DOTFILES/home/." "$HOME/"

  if [ "$backed_up" = 1 ]; then
    log "Existing files were backed up to $backup_dir"
  else
    rmdir -p "$backup_dir" 2>/dev/null || true
  fi

  # Bibata cursor theme (bundled archive)
  if [ ! -d "$HOME/.local/share/icons/Bibata-Modern-Classic" ] \
     && [ -f "$DOTFILES/assets/Bibata-Modern-Classic.tar.xz" ]; then
    log "Installing Bibata-Modern-Classic cursor theme..."
    tar -xf "$DOTFILES/assets/Bibata-Modern-Classic.tar.xz" -C "$HOME/.local/share/icons"
  fi

  # GTK/GNOME theme settings
  if command -v dconf >/dev/null 2>&1 && [ -f "$DOTFILES/dconf/gnome-theme.dconf" ]; then
    log "Applying GTK/GNOME theme settings..."
    dconf load / < "$DOTFILES/dconf/gnome-theme.dconf" 2>/dev/null \
      || warn "dconf load skipped/failed (run it again inside the desktop session)."
  fi
}

# ---------------------------------------------------------------------------
# 3. Shell, fish plugins, user service
# ---------------------------------------------------------------------------
install_shell_and_services() {
  if [ -x /usr/bin/fish ]; then
    local current_shell
    current_shell="$(getent passwd "$(id -un)" | cut -d: -f7 || true)"
    if [ "$current_shell" != "/usr/bin/fish" ]; then
      log "Setting login shell to fish..."
      sudo usermod -s /usr/bin/fish "$(id -un)" \
        || warn "Could not change login shell. Run: chsh -s /usr/bin/fish"
    fi

    log "Installing fish plugins (fisher, rose-pine)..."
    fish -c 'type -q fisher; or curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source; fisher install jorgebucaran/fisher rose-pine/fish' >/dev/null 2>&1 \
      || warn "Could not install fish plugins (skipping)."
  fi

  if command -v systemctl >/dev/null 2>&1 && [ -S "/run/user/$(id -u)/bus" ]; then
    systemctl --user daemon-reload 2>/dev/null || true
    if command -v recoolor >/dev/null 2>&1 \
       && [ -f "$HOME/.config/systemd/user/recoolor-watch.service" ]; then
      log "Enabling Recoolor theme watcher..."
      systemctl --user enable --now recoolor-watch.service 2>/dev/null \
        || warn "Could not enable recoolor-watch.service (optional)."
    fi
  fi
}

if [ "$CONFIG_ONLY" = 0 ]; then
  install_packages
else
  log "Skipping package installation (--config-only)."
fi
install_configs
install_shell_and_services

log "Done!"
cat <<'EOF'

Next steps:
  - Log out and back in (or reboot) to start niri with the new configuration.
  - On a laptop with a different display, adjust monitors in DMS / niri (outputs.kdl is intentionally not tracked).
  - Authenticate GitHub if you want to push: gh auth login -h github.com -p https -w
  - Optional third-party apps not included here: Wispr Flow, Blip, Nuvio, Metrolist AppImage,
    Firefox PWA profiles, browser logins, opencode/claude local installs.
EOF
