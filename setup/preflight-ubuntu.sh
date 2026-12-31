#!/usr/bin/env bash

mkdir -p "$HOME/.local/bin"

# --------------------------------------------------------------
# Repositories
# --------------------------------------------------------------

sudo apt-get install -y software-properties-common
sudo add-apt-repository -y universe
sudo add-apt-repository -y restricted

# Hyprland core
if ! grep -Rq "cppiber.*hyprland" /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
    info "Adding PPA: ppa:cppiber/hyprland"
    sudo add-apt-repository -y ppa:cppiber/hyprland
else
    info "Hyprland PPA already present"
fi

# cliphist (quickshell itself is built from source in post-ubuntu.sh)
if grep -Rq "avengemedia.*danklinux" /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
    info "Removing legacy PPA: ppa:avengemedia/danklinux"
    yes | sudo add-apt-repository -r -y ppa:avengemedia/danklinux
fi

if ! grep -Rq "duxlabs.*dux-repo" /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
    info "Adding PPA: ppa:duxlabs/dux-repo"
    yes | sudo add-apt-repository -y ppa:duxlabs/dux-repo
else
    info "dux-repo PPA already present"
fi

# gum (not in Ubuntu main/universe). -s, not -f: a failed curl leaves a
# 0-byte keyring that -f would treat as present.
if [ ! -s /etc/apt/keyrings/charm.gpg ]; then
    info "Adding Charm apt repo for gum"
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL --retry 3 --retry-delay 2 --retry-all-errors https://repo.charm.sh/apt/gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/charm.gpg
    echo "deb [signed-by=/etc/apt/keyrings/charm.gpg] https://repo.charm.sh/apt/ * *" | sudo tee /etc/apt/sources.list.d/charm.list >/dev/null
else
    info "Charm apt repo already present"
fi

# Firefox: apt-get install firefox on 22.04+ installs a snap wrapper,
# not a .deb. Pin the Mozilla Team PPA so packages' `firefox` resolves
# to a real .deb.
if ! grep -Rq "mozillateam.*ppa" /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
    info "Adding PPA: ppa:mozillateam/ppa (native Firefox .deb, not the snap)"
    sudo add-apt-repository -y ppa:mozillateam/ppa
fi
sudo tee /etc/apt/preferences.d/mozilla-firefox >/dev/null <<-'EOF'
	Package: *
	Pin: release o=LP-PPA-mozillateam
	Pin-Priority: 1001
	EOF
sudo tee /etc/apt/apt.conf.d/51unattended-upgrades-firefox >/dev/null <<-'EOF'
	Unattended-Upgrade::Allowed-Origins:: "LP-PPA-mozillateam:${distro_codename}";
	EOF

sudo apt-get update

if ! command -v gum &>/dev/null; then
    sudo apt-get install -y gum
fi

# --------------------------------------------------------------
# Prepare luciole
# --------------------------------------------------------------

# Return the noctalia .sources filename for the current Ubuntu release.
get_noctalia_sources_name() {
    local version_id="" codename=""
    if [ -r /etc/os-release ]; then
        # shellcheck source=/dev/null
        version_id=$(. /etc/os-release && printf '%s' "${VERSION_ID:-}")
        # shellcheck source=/dev/null
        codename=$(. /etc/os-release && printf '%s' "${VERSION_CODENAME:-}")
    fi

    if [ "$version_id" = "26.04" ] || [ "$codename" = "resolute" ]; then
        printf 'noctalia-resolute.sources\n'
    else
        printf 'noctalia-stonking.sources\n'
    fi
}

noctalia_sources=$(get_noctalia_sources_name)
wget https://pkg.noctalia.dev/deb/nickh-archive-keyring.deb
sudo dpkg -i nickh-archive-keyring.deb
sudo wget -O "/etc/apt/sources.list.d/${noctalia_sources}" "https://pkg.noctalia.dev/deb/${noctalia_sources}"

# --------------------------------------------------------------
# Uninstall swww if exists. To be replaced with awww in the next steps
# --------------------------------------------------------------

if dpkg -l 2>/dev/null | grep -q "^ii  swww "; then
    sudo apt-get remove -y swww
fi
