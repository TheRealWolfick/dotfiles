#!/bin/bash
# Bootstraps this machine from the dotfiles repo: packages, then symlinks
# every tracked config into place. Safe to re-run — existing real files
# are backed up once (to *.bak) rather than clobbered, and re-running
# just re-verifies symlinks/packages are already correct.
#
# Meant to be run as root on a bare Arch install (e.g. straight off the
# ISO, before any real user exists yet): it asks for a username, creates
# it if needed (and asks for a password while doing so), grants it sudo,
# then re-execs itself as that user for everything else — yay/makepkg
# refuse to run as root anyway, and every config here belongs to a user,
# not root.
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
  read -rp "Username to set up: " TARGET_USER

  if ! id "$TARGET_USER" &>/dev/null; then
    echo "user '$TARGET_USER' doesn't exist — creating it (you'll be asked to set a password)"
    useradd -m -G wheel -s /bin/bash "$TARGET_USER"
    passwd "$TARGET_USER"
  fi

  if ! grep -qr '^%wheel ALL=(ALL:ALL) ALL' /etc/sudoers /etc/sudoers.d/ 2>/dev/null; then
    echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/10-wheel
    chmod 440 /etc/sudoers.d/10-wheel
  fi

  TARGET_HOME=$(eval echo "~$TARGET_USER")
  DEST="$TARGET_HOME/dotfiles"
  SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [ "$SELF" != "$DEST" ]; then
    echo "copying dotfiles to $DEST"
    cp -a "$SELF" "$DEST"
    chown -R "$TARGET_USER:$TARGET_USER" "$DEST"
  fi

  echo "==> handing off to $TARGET_USER"
  exec su - "$TARGET_USER" -c "$DEST/install.sh"
fi

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES"

link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
    return # already correct
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "backing up existing $dest -> $dest.bak"
    mv -f "$dest" "$dest.bak"
  fi
  ln -s "$src" "$dest"
  echo "linked $dest -> $src"
}

echo "==> packages"
if ! command -v yay >/dev/null; then
  echo "yay not found — bootstrapping it from the AUR first (needs base-devel + git)"
  sudo pacman -S --needed --noconfirm base-devel git
  tmp=$(mktemp -d)
  git clone https://aur.archlinux.org/yay.git "$tmp/yay"
  (cd "$tmp/yay" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi

mapfile -t pacman_pkgs < <(grep -v '^#' packages-pacman.txt | grep -v '^$')
sudo pacman -S --needed --noconfirm "${pacman_pkgs[@]}"

mapfile -t aur_pkgs < <(grep -v '^#' packages-aur.txt | grep -v '^$')
yay -S --needed --noconfirm "${aur_pkgs[@]}"

echo "==> config symlinks"
link "$DOTFILES/config/hypr" "$HOME/.config/hypr"
link "$DOTFILES/config/waybar" "$HOME/.config/waybar"
link "$DOTFILES/config/wal/templates" "$HOME/.config/wal/templates"
link "$DOTFILES/config/rofi" "$HOME/.config/rofi"
link "$DOTFILES/config/mako" "$HOME/.config/mako"
# wufufu-powermenu's layout (pages, panes, backgrounds). The menu rewrites
# layout.json when you press Done in its configure mode, so linking the
# directory means those edits land here, ready to commit.
link "$DOTFILES/config/wufufu" "$HOME/.config/wufufu"
link "$DOTFILES/config/alacritty" "$HOME/.config/alacritty"
link "$DOTFILES/config/nvim" "$HOME/.config/nvim"
link "$DOTFILES/config/mpv" "$HOME/.config/mpv"
link "$DOTFILES/config/mimeapps.list" "$HOME/.config/mimeapps.list"
link "$DOTFILES/systemd/waybar.service" "$HOME/.config/systemd/user/waybar.service"
# hyprland.lua starts hyprland-session.target, which pulls in
# graphical-session.target, which is what waybar is WantedBy. The .wants
# link is what `systemctl --user enable waybar` would make — done by hand
# so this also works from the root-bootstrap path, where there's no user
# systemd instance to talk to yet.
link "$DOTFILES/systemd/hyprland-session.target" "$HOME/.config/systemd/user/hyprland-session.target"
link "$HOME/.config/systemd/user/waybar.service" "$HOME/.config/systemd/user/graphical-session.target.wants/waybar.service"
link "$DOTFILES/zsh/zshrc" "$HOME/.zshrc"

# current_wallpaper is next-wallpaper's runtime state, not a dotfile — an
# empty one just tells the script "nothing picked yet, start from the top".
touch -a "$HOME/.config/hypr/scripts/current_wallpaper"

echo "==> wallpapers"
link "$DOTFILES/backgrounds" "$HOME/Pictures/backgrounds"

echo "==> fonts"
# Hand-installed fonts not available as packages in this exact form:
# waybar's icons need JetBrainsMono Nerd Font, rofi's themes need
# Iosevka Nerd Font, feather and Grape Nuts.
link "$DOTFILES/fonts" "$HOME/.local/share/fonts"
fc-cache -f "$HOME/.local/share/fonts"

echo "==> next-wallpaper and swww-init on PATH"
sudo ln -sf "$DOTFILES/config/hypr/scripts/next_wallpaper.sh" /usr/bin/next-wallpaper
sudo ln -sf "$DOTFILES/config/hypr/scripts/swww-init.sh" /usr/bin/swww-init

echo "==> claude code"
# Native installer, not the AUR package — installs to ~/.local/bin (on PATH
# via zshrc) and keeps itself updated. Needed by nvim's claude-code plugin.
if [ ! -x "$HOME/.local/bin/claude" ]; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

echo "==> bun"
# Official installer, not the pacman package — installs to ~/.bun (on PATH
# via zshrc) and updates itself with `bun upgrade`. ~/.bun/bin goes on PATH
# for the installer only because it appends a duplicate PATH block to
# ~/.zshrc (i.e. zsh/zshrc in this repo) unless bun is already found.
if [ ! -x "$HOME/.bun/bin/bun" ]; then
  curl -fsSL https://bun.sh/install | BUN_INSTALL="$HOME/.bun" PATH="$HOME/.bun/bin:$PATH" bash
fi

echo "==> wufufu-powermenu"
if [ ! -e "$HOME/Git/wufufu-powermenu" ]; then
  mkdir -p "$HOME/Git"
  link "$DOTFILES/projects/wufufu-powermenu" "$HOME/Git/wufufu-powermenu"
fi

echo "==> novel craft"
# Cloned, then installed as a local Arch package built by the project's own
# packaging/arch/build.sh: the app goes to /usr/lib/world-builder and runs on
# the system's Electron (pacman pulls that in as a dependency). The package
# is still named world-builder, after the project's old name. Only built
# when the package isn't installed yet; to update later, pull in the checkout
# and run `npm run package:arch` there.
NC_DIR="$HOME/Projects/novel-craft"
if [ ! -d "$NC_DIR/.git" ]; then
  mkdir -p "$HOME/Projects"
  git clone https://github.com/TheRealWolfick/novel-craft.git "$NC_DIR"
fi
if ! pacman -Q world-builder &>/dev/null; then
  sudo pacman -S --needed --noconfirm base-devel # makepkg
  # Runtime dependencies only: the package copies them from node_modules.
  (cd "$NC_DIR" && npm ci --omit=dev --no-audit --no-fund)
  # --no-install: build.sh's own `pacman -U` would stop to ask.
  sh "$NC_DIR/packaging/arch/build.sh" --no-install
  nc_pkg=$(ls -t "$NC_DIR"/packaging/arch/world-builder-*.pkg.tar.* | head -1)
  sudo pacman -U --needed --noconfirm "$nc_pkg"
fi

echo "==> sddm"
# Copied rather than symlinked: sddm runs as its own user and can't read
# into a 700 home dir. Re-run install.sh after editing anything in sddm/.
# DisplayServer=wayland matters — sddm defaults to X11, which isn't
# installed; weston (in packages-pacman.txt) is its Wayland compositor.
sudo install -Dm644 -t /etc/sddm.conf.d "$DOTFILES"/sddm/sddm.conf.d/*.conf
sudo rm -rf /usr/share/sddm/themes/pixie
sudo mkdir -p /usr/share/sddm/themes
sudo cp -r "$DOTFILES/sddm/themes/pixie" /usr/share/sddm/themes/pixie
sudo systemctl enable sddm

echo "==> nvim config for root"
# Same config under `sudo nvim` (sudo sets HOME=/root). Root's plugins
# are its own copy — lazy.nvim downloads them into /root/.local/share/nvim
# on root's first launch. Root can read through the 700 home dir.
if sudo test -e /root/.config/nvim && ! sudo test -L /root/.config/nvim; then
  echo "backing up existing /root/.config/nvim -> /root/.config/nvim.bak"
  sudo mv -f /root/.config/nvim /root/.config/nvim.bak
fi
sudo mkdir -p /root/.config
sudo ln -sfn "$DOTFILES/config/nvim" /root/.config/nvim

# zsh wasn't necessarily installed yet when the user account was created
# above (root-bootstrap path creates it with /bin/bash, since zsh isn't
# guaranteed to exist that early) — now that packages are in, make it
# the actual login shell to match .zshrc being symlinked in.
if command -v zsh >/dev/null && [ "$SHELL" != "$(command -v zsh)" ]; then
  sudo chsh -s "$(command -v zsh)" "$USER"
fi

echo "==> done. Log out/in (or reboot) for the systemd unit and shell to pick everything up."
