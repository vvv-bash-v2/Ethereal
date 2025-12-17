#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Package Manager Abstraction Module
# Provides unified interface for different package managers
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Installs one or more packages
# Globals:
#   PKG_MANAGER, PKG_INSTALL_CMD
# Arguments:
#   $@ - Package names to install
# Returns:
#   0 on success, 1 on failure
#######################################
pkg_install() {
    local packages=("$@")
    
    if [ ${#packages[@]} -eq 0 ]; then
        echo "ERROR: No packages specified" >&2
        return 1
    fi
    
    echo "Installing packages: ${packages[*]}"
    
    case "$PKG_MANAGER" in
        apt)
            DEBIAN_FRONTEND=noninteractive apt-get install -y "${packages[@]}"
            ;;
        dnf|yum)
            $PKG_MANAGER install -y "${packages[@]}"
            ;;
        pacman)
            pacman -S --noconfirm "${packages[@]}"
            ;;
        zypper)
            zypper install -y "${packages[@]}"
            ;;
        *)
            echo "ERROR: Unknown package manager: $PKG_MANAGER" >&2
            return 1
            ;;
    esac
}

#######################################
# Updates package lists/cache
# Globals:
#   PKG_MANAGER
# Arguments:
#   None
# Returns:
#   0 on success
#######################################
pkg_update() {
    echo "Updating package lists..."
    
    case "$PKG_MANAGER" in
        apt)
            apt-get update -qq
            ;;
        dnf|yum)
            $PKG_MANAGER check-update || true
            ;;
        pacman)
            pacman -Sy
            ;;
        zypper)
            zypper refresh
            ;;
        *)
            echo "WARNING: Unknown package manager: $PKG_MANAGER" >&2
            ;;
    esac
}

#######################################
# Upgrades all installed packages
# Globals:
#   PKG_MANAGER
# Arguments:
#   None
# Returns:
#   0 on success
#######################################
pkg_upgrade() {
    echo "Upgrading packages..."
    
    case "$PKG_MANAGER" in
        apt)
            DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
            ;;
        dnf|yum)
            $PKG_MANAGER upgrade -y
            ;;
        pacman)
            pacman -Syu --noconfirm
            ;;
        zypper)
            zypper update -y
            ;;
        *)
            echo "WARNING: Unknown package manager: $PKG_MANAGER" >&2
            ;;
    esac
}

#######################################
# Searches for packages
# Globals:
#   PKG_MANAGER
# Arguments:
#   $1 - Search term
# Returns:
#   0 on success
#######################################
pkg_search() {
    local search_term="$1"
    
    case "$PKG_MANAGER" in
        apt)
            apt-cache search "$search_term"
            ;;
        dnf|yum)
            $PKG_MANAGER search "$search_term"
            ;;
        pacman)
            pacman -Ss "$search_term"
            ;;
        zypper)
            zypper search "$search_term"
            ;;
        *)
            echo "ERROR: Unknown package manager: $PKG_MANAGER" >&2
            return 1
            ;;
    esac
}

#######################################
# Checks if a package is installed
# Globals:
#   PKG_MANAGER
# Arguments:
#   $1 - Package name
# Returns:
#   0 if installed, 1 if not
#######################################
pkg_is_installed() {
    local package="$1"
    
    case "$PKG_MANAGER" in
        apt)
            dpkg -l "$package" 2>/dev/null | grep -q "^ii"
            ;;
        dnf|yum)
            rpm -q "$package" &>/dev/null
            ;;
        pacman)
            pacman -Q "$package" &>/dev/null
            ;;
        zypper)
            rpm -q "$package" &>/dev/null
            ;;
        *)
            return 1
            ;;
    esac
}

#######################################
# Removes a package
# Globals:
#   PKG_MANAGER
# Arguments:
#   $@ - Package names to remove
# Returns:
#   0 on success
#######################################
pkg_remove() {
    local packages=("$@")
    
    case "$PKG_MANAGER" in
        apt)
            apt-get remove -y "${packages[@]}"
            ;;
        dnf|yum)
            $PKG_MANAGER remove -y "${packages[@]}"
            ;;
        pacman)
            pacman -R --noconfirm "${packages[@]}"
            ;;
        zypper)
            zypper remove -y "${packages[@]}"
            ;;
        *)
            echo "ERROR: Unknown package manager: $PKG_MANAGER" >&2
            return 1
            ;;
    esac
}

#######################################
# Cleans package cache
# Globals:
#   PKG_MANAGER
# Arguments:
#   None
# Returns:
#   0 on success
#######################################
pkg_clean() {
    echo "Cleaning package cache..."
    
    case "$PKG_MANAGER" in
        apt)
            apt-get clean
            apt-get autoclean
            apt-get autoremove -y
            ;;
        dnf|yum)
            $PKG_MANAGER clean all
            $PKG_MANAGER autoremove -y
            ;;
        pacman)
            pacman -Sc --noconfirm
            ;;
        zypper)
            zypper clean
            ;;
        *)
            echo "WARNING: Unknown package manager: $PKG_MANAGER" >&2
            ;;
    esac
}

#######################################
# Gets package information
# Globals:
#   PKG_MANAGER
# Arguments:
#   $1 - Package name
# Returns:
#   0 on success
#######################################
pkg_info() {
    local package="$1"
    
    case "$PKG_MANAGER" in
        apt)
            apt-cache show "$package"
            ;;
        dnf|yum)
            $PKG_MANAGER info "$package"
            ;;
        pacman)
            pacman -Si "$package"
            ;;
        zypper)
            zypper info "$package"
            ;;
        *)
            echo "ERROR: Unknown package manager: $PKG_MANAGER" >&2
            return 1
            ;;
    esac
}
