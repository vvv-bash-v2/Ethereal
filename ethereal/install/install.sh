#!/usr/bin/env bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal V2 - Multi-Distribution Installer
# Automatically detects Linux distribution and installs required packages
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

# Directories
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LIB_DIR="$REPO_DIR/lib"
REQ_DIR="$REPO_DIR/requirements"
CONFIG_DIR="$REPO_DIR/config"
MAIN_SCRIPT="$REPO_DIR/ethereal.sh"

# Installation paths
DEST_BIN="/usr/local/bin/ethereal"
DEST_LIB="/usr/local/lib/ethereal"
ETC_DIR="/etc/ethereal"
LOG_DIR="/var/log/ethereal"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  ETHEREAL V2 - MULTI-DISTRIBUTION INSTALLER${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}ERROR: This script must be run as root${NC}"
    echo "Please run: sudo bash $0"
    exit 1
fi

# Source distribution detection module
if [ ! -f "$LIB_DIR/distro.sh" ]; then
    echo -e "${RED}ERROR: Distribution detection module not found${NC}"
    exit 1
fi

# Temporarily define colors for distro.sh
export CYAN RED GREEN YELLOW NC

source "$LIB_DIR/distro.sh"

# Display detected distribution
echo -e "${GREEN}✓ Distribution detected${NC}"
echo -e "  ${CYAN}Distribution:${NC} $DISTRO_NAME"
echo -e "  ${CYAN}Version:${NC} $DISTRO_VERSION"
echo -e "  ${CYAN}Family:${NC} $DISTRO_FAMILY"
echo -e "  ${CYAN}Package Manager:${NC} $PKG_MANAGER"
echo ""

# Check if distribution is supported
if ! is_distro_supported; then
    echo -e "${YELLOW}WARNING: Your distribution ($DISTRO_ID) may not be fully supported${NC}"
    echo -e "${YELLOW}Ethereal will attempt to install using $PKG_MANAGER${NC}"
    echo ""
    read -p "Continue anyway? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Determine requirements file
REQ_FILE=""
case "$DISTRO_FAMILY" in
    debian)
        if [ "$DISTRO_ID" = "ubuntu" ]; then
            REQ_FILE="$REQ_DIR/ubuntu.txt"
            # Fallback to debian if ubuntu-specific doesn't exist
            [ ! -f "$REQ_FILE" ] && REQ_FILE="$REQ_DIR/debian.txt"
        else
            REQ_FILE="$REQ_DIR/debian.txt"
        fi
        ;;
    rhel)
        REQ_FILE="$REQ_DIR/rhel.txt"
        ;;
    fedora)
        REQ_FILE="$REQ_DIR/fedora.txt"
        # Fallback to rhel if fedora-specific doesn't exist
        [ ! -f "$REQ_FILE" ] && REQ_FILE="$REQ_DIR/rhel.txt"
        ;;
    arch)
        REQ_FILE="$REQ_DIR/arch.txt"
        ;;
    suse)
        REQ_FILE="$REQ_DIR/suse.txt"
        ;;
    *)
        echo -e "${RED}ERROR: No requirements file found for $DISTRO_FAMILY${NC}"
        exit 1
        ;;
esac

# Fallback to old requirements.txt if distro-specific not found
if [ ! -f "$REQ_FILE" ]; then
    echo -e "${YELLOW}WARNING: Distribution-specific requirements not found${NC}"
    REQ_FILE="$REPO_DIR/requirements.txt"
    if [ ! -f "$REQ_FILE" ]; then
        echo -e "${RED}ERROR: No requirements file found${NC}"
        exit 1
    fi
fi

echo -e "${CYAN}Using requirements file:${NC} $(basename "$REQ_FILE")"
echo ""

# Read package list (ignore comments and blank lines)
readarray -t PKGS < <(grep -E '^[^#[:space:]]' "$REQ_FILE" | tr -d '\r')

if [ ${#PKGS[@]} -eq 0 ]; then
    echo -e "${RED}ERROR: No packages listed in requirements file${NC}"
    exit 1
fi

echo -e "${CYAN}Packages to install:${NC} ${#PKGS[@]}"
echo ""

# Update package lists
echo -e "${CYAN}→ Updating package lists...${NC}"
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
esac

echo ""
echo -e "${CYAN}→ Installing packages...${NC}"
echo -e "${YELLOW}  (This may take 10-15 minutes)${NC}"
echo ""

# Install packages individually with error handling
INSTALLED=0
FAILED=0
SKIPPED=0

for pkg in "${PKGS[@]}"; do
    # Check if package is already installed
    case "$PKG_MANAGER" in
        apt)
            if dpkg -l "$pkg" 2>/dev/null | grep -q "^ii"; then
                echo -e "  ${GREEN}✓${NC} $pkg ${YELLOW}(already installed)${NC}"
                ((INSTALLED++))
                continue
            fi
            ;;
        dnf|yum)
            if rpm -q "$pkg" &>/dev/null; then
                echo -e "  ${GREEN}✓${NC} $pkg ${YELLOW}(already installed)${NC}"
                ((INSTALLED++))
                continue
            fi
            ;;
        pacman)
            if pacman -Q "$pkg" &>/dev/null; then
                echo -e "  ${GREEN}✓${NC} $pkg ${YELLOW}(already installed)${NC}"
                ((INSTALLED++))
                continue
            fi
            ;;
    esac
    
    # Try to install the package
    if case "$PKG_MANAGER" in
        apt)
            DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$pkg" 2>/dev/null
            ;;
        dnf|yum)
            $PKG_MANAGER install -y "$pkg" 2>/dev/null
            ;;
        pacman)
            pacman -S --noconfirm "$pkg" 2>/dev/null
            ;;
        zypper)
            zypper install -y "$pkg" 2>/dev/null
            ;;
    esac; then
        echo -e "  ${GREEN}✓${NC} $pkg"
        ((INSTALLED++))
    else
        # Package failed, check if it's critical
        case "$pkg" in
            bash|sudo|curl|wget|git|coreutils|grep|sed|gawk|procps*|util-linux|less|lsof)
                echo -e "  ${RED}✗${NC} $pkg ${RED}(CRITICAL - installation failed)${NC}"
                ((FAILED++))
                ;;
            *)
                echo -e "  ${YELLOW}⊘${NC} $pkg ${YELLOW}(skipped - not available)${NC}"
                ((SKIPPED++))
                ;;
        esac
    fi
done

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  PACKAGE INSTALLATION SUMMARY${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "  ${GREEN}✓ Installed:${NC} $INSTALLED packages"
echo -e "  ${YELLOW}⊘ Skipped:${NC} $SKIPPED packages (optional or unavailable)"
echo -e "  ${RED}✗ Failed:${NC} $FAILED packages (critical)"
echo ""

if [ $FAILED -gt 0 ]; then
    echo -e "${RED}⚠ WARNING: Some critical packages failed to install${NC}"
    echo -e "${RED}  The system may not function correctly${NC}"
    echo ""
fi

# Install Ethereal files
echo -e "${CYAN}→ Installing Ethereal files...${NC}"

# Create directories
mkdir -p "$DEST_LIB"
mkdir -p "$ETC_DIR"
mkdir -p "$LOG_DIR"

# Copy library files
echo -e "  ${GREEN}✓${NC} Copying library modules to $DEST_LIB"
cp -r "$LIB_DIR"/*.sh "$DEST_LIB/"

# Copy configuration files
if [ -d "$CONFIG_DIR" ]; then
    echo -e "  ${GREEN}✓${NC} Copying configuration files to $ETC_DIR"
    cp -r "$CONFIG_DIR"/* "$ETC_DIR/" 2>/dev/null || true
fi

# Install main script
if [ -f "$MAIN_SCRIPT" ]; then
    echo -e "  ${GREEN}✓${NC} Installing main script to $DEST_BIN"
    cp "$MAIN_SCRIPT" "$DEST_BIN"
    chmod +x "$DEST_BIN"
else
    echo -e "  ${YELLOW}⚠${NC} Main script not found, creating wrapper"
    cat > "$DEST_BIN" << 'EOF'
#!/bin/bash
cd /usr/local/lib/ethereal
bash ethereal.sh "$@"
EOF
    chmod +x "$DEST_BIN"
fi

# Set permissions
chmod -R 755 "$DEST_LIB"
chmod 755 "$LOG_DIR"

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ✓ INSTALLATION COMPLETE${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${CYAN}Ethereal has been installed successfully!${NC}"
echo ""
echo -e "${YELLOW}To run Ethereal:${NC}"
echo -e "  ${GREEN}sudo ethereal${NC}"
echo ""
echo -e "${YELLOW}Installation paths:${NC}"
echo -e "  Binary: $DEST_BIN"
echo -e "  Libraries: $DEST_LIB"
echo -e "  Configuration: $ETC_DIR"
echo -e "  Logs: $LOG_DIR"
echo ""
echo -e "${CYAN}For documentation, visit:${NC}"
echo -e "  https://github.com/yourusername/ethereal"
echo ""
