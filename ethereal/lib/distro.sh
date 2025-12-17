#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Distribution Detection Module
# Detects Linux distribution and sets appropriate variables
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

# Global variables set by this module
DISTRO_ID=""
DISTRO_VERSION=""
DISTRO_NAME=""
DISTRO_FAMILY=""
PKG_MANAGER=""
PKG_INSTALL_CMD=""
PKG_UPDATE_CMD=""
PKG_SEARCH_CMD=""

#######################################
# Detects the Linux distribution
# Globals:
#   Sets DISTRO_ID, DISTRO_VERSION, DISTRO_NAME, DISTRO_FAMILY, PKG_MANAGER
# Arguments:
#   None
# Returns:
#   0 on success, 1 if detection fails
#######################################
detect_distro() {
    # Try /etc/os-release first (standard)
    if [ -f /etc/os-release ]; then
        # shellcheck source=/dev/null
        . /etc/os-release
        DISTRO_ID="${ID:-unknown}"
        DISTRO_VERSION="${VERSION_ID:-unknown}"
        DISTRO_NAME="${NAME:-unknown}"
    # Fallback to lsb_release
    elif command -v lsb_release &>/dev/null; then
        DISTRO_ID=$(lsb_release -si | tr '[:upper:]' '[:lower:]')
        DISTRO_VERSION=$(lsb_release -sr)
        DISTRO_NAME=$(lsb_release -sd)
    # Last resort: check specific files
    elif [ -f /etc/debian_version ]; then
        DISTRO_ID="debian"
        DISTRO_VERSION=$(cat /etc/debian_version)
        DISTRO_NAME="Debian"
    elif [ -f /etc/redhat-release ]; then
        DISTRO_ID="rhel"
        DISTRO_VERSION=$(cat /etc/redhat-release | grep -oP '\d+\.\d+' | head -1)
        DISTRO_NAME=$(cat /etc/redhat-release)
    else
        echo "ERROR: Unable to detect distribution" >&2
        return 1
    fi
    
    # Determine distribution family and package manager
    case "$DISTRO_ID" in
        debian|ubuntu|linuxmint|pop|elementary)
            DISTRO_FAMILY="debian"
            PKG_MANAGER="apt"
            PKG_INSTALL_CMD="apt-get install -y"
            PKG_UPDATE_CMD="apt-get update"
            PKG_SEARCH_CMD="apt-cache search"
            ;;
        rhel|centos|rocky|almalinux|ol)
            DISTRO_FAMILY="rhel"
            if command -v dnf &>/dev/null; then
                PKG_MANAGER="dnf"
                PKG_INSTALL_CMD="dnf install -y"
                PKG_UPDATE_CMD="dnf check-update"
                PKG_SEARCH_CMD="dnf search"
            else
                PKG_MANAGER="yum"
                PKG_INSTALL_CMD="yum install -y"
                PKG_UPDATE_CMD="yum check-update"
                PKG_SEARCH_CMD="yum search"
            fi
            ;;
        fedora)
            DISTRO_FAMILY="fedora"
            PKG_MANAGER="dnf"
            PKG_INSTALL_CMD="dnf install -y"
            PKG_UPDATE_CMD="dnf check-update"
            PKG_SEARCH_CMD="dnf search"
            ;;
        arch|manjaro|endeavouros)
            DISTRO_FAMILY="arch"
            PKG_MANAGER="pacman"
            PKG_INSTALL_CMD="pacman -S --noconfirm"
            PKG_UPDATE_CMD="pacman -Sy"
            PKG_SEARCH_CMD="pacman -Ss"
            ;;
        opensuse*|sles)
            DISTRO_FAMILY="suse"
            PKG_MANAGER="zypper"
            PKG_INSTALL_CMD="zypper install -y"
            PKG_UPDATE_CMD="zypper refresh"
            PKG_SEARCH_CMD="zypper search"
            ;;
        *)
            echo "WARNING: Unknown distribution: $DISTRO_ID" >&2
            echo "Attempting to detect package manager..." >&2
            if command -v apt-get &>/dev/null; then
                DISTRO_FAMILY="debian"
                PKG_MANAGER="apt"
            elif command -v dnf &>/dev/null; then
                DISTRO_FAMILY="rhel"
                PKG_MANAGER="dnf"
            elif command -v yum &>/dev/null; then
                DISTRO_FAMILY="rhel"
                PKG_MANAGER="yum"
            elif command -v pacman &>/dev/null; then
                DISTRO_FAMILY="arch"
                PKG_MANAGER="pacman"
            elif command -v zypper &>/dev/null; then
                DISTRO_FAMILY="suse"
                PKG_MANAGER="zypper"
            else
                echo "ERROR: Unable to detect package manager" >&2
                return 1
            fi
            ;;
    esac
    
    return 0
}

#######################################
# Displays distribution information
# Globals:
#   DISTRO_NAME, DISTRO_VERSION, DISTRO_FAMILY, PKG_MANAGER
# Arguments:
#   None
# Returns:
#   0 on success
#######################################
show_distro_info() {
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    INFORMACIÓN DEL SISTEMA                                 ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${WHITE}  Distribución:${NC} $DISTRO_NAME"
    echo -e "${WHITE}  Versión:${NC} $DISTRO_VERSION"
    echo -e "${WHITE}  Familia:${NC} $DISTRO_FAMILY"
    echo -e "${WHITE}  Gestor de paquetes:${NC} $PKG_MANAGER"
    echo ""
}

#######################################
# Checks if current distro is supported
# Globals:
#   DISTRO_FAMILY
# Arguments:
#   None
# Returns:
#   0 if supported, 1 if not
#######################################
is_distro_supported() {
    case "$DISTRO_FAMILY" in
        debian|rhel|fedora|arch|suse)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# Auto-detect on module load
detect_distro || {
    echo "ERROR: Distribution detection failed" >&2
    exit 1
}
