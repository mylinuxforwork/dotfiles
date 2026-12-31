#!/usr/bin/env bash

# --------------------------------------------------------------
# Oh My Posh
# --------------------------------------------------------------

curl -s https://ohmyposh.dev/install.sh | bash -s -- -d ~/.local/bin

# --------------------------------------------------------------
# Repositories
# --------------------------------------------------------------

sudo zypper addrepo https://download.opensuse.org/tumbleweed/repo/oss/ factory-oss
sudo zypper addrepo https://download.opensuse.org/repositories/X11:Wayland/openSUSE_Tumbleweed/X11:Wayland.repo
sudo zypper addrepo https://download.opensuse.org/repositories/X11:fonts/openSUSE_Factory/X11:fonts.repo
sudo zypper addrepo https://download.opensuse.org/repositories/home:/Alxhr0/openSUSE_Tumbleweed/ home_Alxhr0
sudo zypper addrepo https://download.opensuse.org/repositories/KDE:Qt6/openSUSE_Tumbleweed/KDE:Qt6
if zypper lr -u 2>/dev/null | grep -q "AvengeMedia.*danklinux"; then
    info "Removing legacy repo: home:AvengeMedia:danklinux"
    sudo zypper --non-interactive removerepo https://download.opensuse.org/repositories/home:AvengeMedia:danklinux/openSUSE_Tumbleweed/home:AvengeMedia:danklinux.repo || true
fi
if ! zypper lr -u 2>/dev/null | grep -q "duxlabs-dev.*dux-repo"; then
    info "Adding repo: home:duxlabs-dev:dux-repo"
    sudo zypper --non-interactive --gpg-auto-import-keys addrepo https://download.opensuse.org/repositories/home:duxlabs-dev:dux-repo/openSUSE_Tumbleweed/home:duxlabs-dev:dux-repo.repo
else
    info "dux-repo already present"
fi
sudo zypper addrepo --refresh --name 'Noctalia Project' https://download.opensuse.org/repositories/home:neifua:Noctalia/openSUSE_Tumbleweed/home:neifua:Noctalia.repo

sudo zypper refresh

# --------------------------------------------------------------
# Uninstall swww if exists. To be replaced with awww in the next steps
# --------------------------------------------------------------

if command -v swww &> /dev/null || rpm -q swww &> /dev/null; then
    sudo zypper remove -y swww
fi