#!/usr/bin/env bash

# --------------------------------------------------------------
# nwg-displays
# --------------------------------------------------------------

if rpm -q nwg-displays &>/dev/null; then
    sudo zypper rm -y nwg-displays
fi
info "Building and deploying latest nwg-displays..."
NWG_DISPLAYS_BUILD_DIR=$(mktemp -d)
git clone https://github.com/nwg-piotr/nwg-displays.git "$NWG_DISPLAYS_BUILD_DIR"
python3 -m pip install --user --break-system-packages "$NWG_DISPLAYS_BUILD_DIR"
info "nwg-displays installed to ~/.local/bin/"
rm -rf "$NWG_DISPLAYS_BUILD_DIR"

# --------------------------------------------------------------
# awww
# --------------------------------------------------------------

sudo zypper --non-interactive --gpg-auto-import-keys install awww

# --------------------------------------------------------------
# Quickshell
# --------------------------------------------------------------

# Add dux-repo repository (replacing legacy DankLinux repository if present)
if zypper lr -u 2>/dev/null | grep -q "AvengeMedia.*danklinux"; then
    info "Removing legacy repo: home:AvengeMedia:danklinux"
    sudo zypper --non-interactive removerepo https://download.opensuse.org/repositories/home:AvengeMedia:danklinux/openSUSE_Tumbleweed/home:AvengeMedia:danklinux.repo || true
fi
if ! zypper lr -u 2>/dev/null | grep -q "duxlabs-dev.*dux-repo"; then
    info "Adding repo: home:duxlabs-dev:dux-repo"
    sudo zypper --non-interactive --gpg-auto-import-keys addrepo https://download.opensuse.org/repositories/home:duxlabs-dev:dux-repo/openSUSE_Tumbleweed/home:duxlabs-dev:dux-repo.repo
fi
sudo zypper --non-interactive --gpg-auto-import-keys refresh
sudo zypper --non-interactive --gpg-auto-import-keys install quickshell

# --------------------------------------------------------------
# Cargo
# --------------------------------------------------------------

TARGET_VERSION="4.0.0"

force_install_matugen() {
    info "Running: cargo install matugen --force"
    cargo install matugen --force
    info "matugen installed."
}

if ! command -v matugen &>/dev/null; then
    echo "'matugen' is not currently installed."
    force_install_matugen
else
    CURRENT_VERSION=$(matugen --version | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
    LOWEST_VERSION=$(printf "%s\n%s" "$TARGET_VERSION" "$CURRENT_VERSION" | sort -V | head -n1)
    if [ "$LOWEST_VERSION" = "$CURRENT_VERSION" ] && [ "$CURRENT_VERSION" != "$TARGET_VERSION" ]; then
        info "Current version ($CURRENT_VERSION) is lower than $TARGET_VERSION. Updating..."
        force_install_matugen
    else
        info "matugen is already up to date! (Current version: $CURRENT_VERSION)"
    fi
fi

# --------------------------------------------------------------
# JetBrains Mono Font
# --------------------------------------------------------------

/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/JetBrains/JetBrainsMono/master/install_manual.sh)"

# --------------------------------------------------------------
# Pip
# --------------------------------------------------------------

echo ":: Installing packages with pip"
pipx install pywalfox
pywalfox-install

# --------------------------------------------------------------
# Grimblast
# --------------------------------------------------------------

# shellcheck disable=SC2154,SC1091
source "$repo_path"/setup/clean-install-grimblast.sh
