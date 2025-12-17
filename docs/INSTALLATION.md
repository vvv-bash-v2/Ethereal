# Ethereal - Installation Guide

## Table of Contents

- [System Requirements](#system-requirements)
- [Supported Distributions](#supported-distributions)
- [Installation Methods](#installation-methods)
  - [Quick Installation](#quick-installation)
  - [Manual Installation](#manual-installation)
  - [Docker Installation](#docker-installation)
- [Distribution-Specific Notes](#distribution-specific-notes)
- [Post-Installation](#post-installation)
- [Troubleshooting](#troubleshooting)

## System Requirements

### Minimum Requirements
- **CPU:** 1 core
- **RAM:** 512 MB
- **Disk:** 100 MB free space
- **OS:** Linux (see supported distributions)
- **Access:** Root or sudo privileges

### Recommended
- **CPU:** 2+ cores
- **RAM:** 1 GB or more
- **Disk:** 500 MB free space
- **Network:** Active internet connection

## Supported Distributions

| Distribution | Versions | Package Manager | Status |
|--------------|----------|-----------------|--------|
| **Debian** | 11 (Bullseye), 12 (Bookworm) | APT | ✅ Fully Supported |
| **Ubuntu** | 20.04 LTS, 22.04 LTS, 24.04 LTS | APT | ✅ Fully Supported |
| **RHEL** | 8, 9 | DNF/YUM | ✅ Fully Supported |
| **CentOS** | Stream 8, 9 | DNF/YUM | ✅ Fully Supported |
| **Rocky Linux** | 8, 9 | DNF/YUM | ✅ Fully Supported |
| **AlmaLinux** | 8, 9 | DNF/YUM | ✅ Fully Supported |
| **Fedora** | 38, 39, 40+ | DNF | ✅ Fully Supported |
| **Arch Linux** | Latest | Pacman | 🔄 Beta Support |

## Installation Methods

### Quick Installation

**One-line installation (recommended):**

```bash
curl -fsSL https://raw.githubusercontent.com/yourusername/ethereal/main/install.sh | sudo bash
```

Or with wget:

```bash
wget -qO- https://raw.githubusercontent.com/yourusername/ethereal/main/install.sh | sudo bash
```

### Manual Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/ethereal.git
cd ethereal
```

#### 2. Run the Installer

```bash
sudo bash install/install.sh
```

The installer will:
- Automatically detect your Linux distribution
- Select the appropriate package requirements
- Install all necessary packages
- Copy Ethereal files to system directories
- Configure permissions

#### 3. Verify Installation

```bash
which ethereal
# Should output: /usr/local/bin/ethereal

ethereal --version
# Should output: Ethereal v2.0.0
```

### Docker Installation

#### Using Pre-built Image (when available)

```bash
docker pull yourusername/ethereal:latest
docker run -it --rm --privileged yourusername/ethereal:latest
```

#### Building from Source

```bash
# Clone repository
git clone https://github.com/yourusername/ethereal.git
cd ethereal

# Build image
docker build -t ethereal:latest .

# Run container
docker run -it --rm --privileged --name ethereal ethereal:latest

# Inside container
sudo ethereal
```

**Docker Limitations:**
- systemd services (systemctl, journalctl) don't work in standard containers
- Firewall management (iptables, ufw) requires --privileged flag
- Some hardware detection features may be limited

## Distribution-Specific Notes

### Debian/Ubuntu

**Additional repositories** may be needed for some packages:

```bash
# Enable contrib and non-free (Debian)
sudo sed -i 's/main$/main contrib non-free non-free-firmware/' /etc/apt/sources.list
sudo apt update
```

### RHEL/CentOS/Rocky/Alma

**Enable EPEL repository** for additional packages:

```bash
# RHEL 8/9, CentOS Stream, Rocky, Alma
sudo dnf install epel-release -y
sudo dnf update
```

### Fedora

Most packages are available in default repositories. No additional setup needed.

### Arch Linux

**Beta support** - some packages may need manual installation from AUR:

```bash
# Install yay (AUR helper)
sudo pacman -S --needed git base-devel
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
```

## Post-Installation

### 1. Run Ethereal

```bash
sudo ethereal
```

### 2. Initial Configuration

On first run, Ethereal will:
- Create configuration files in `/etc/ethereal/`
- Initialize log directory in `/var/log/ethereal/`
- Perform system detection

### 3. Verify Features

Test each menu option to ensure all features work:
- [1] System Diagnostics
- [2] Monitoring Tools
- [3] Performance & Optimization

## Troubleshooting

### Installation Fails

**Problem:** Package installation errors

**Solution:**
```bash
# Update package lists
sudo apt update  # Debian/Ubuntu
sudo dnf update  # RHEL/Fedora

# Try installing critical packages manually
sudo apt install procps util-linux less lsof  # Debian/Ubuntu
sudo dnf install procps-ng util-linux less lsof  # RHEL/Fedora
```

### Command Not Found

**Problem:** `ethereal: command not found`

**Solution:**
```bash
# Check if installed
ls -la /usr/local/bin/ethereal

# If not found, reinstall
cd ethereal
sudo bash install/install.sh
```

### Permission Denied

**Problem:** Permission errors when running

**Solution:**
```bash
# Ethereal requires root/sudo
sudo ethereal

# Check file permissions
ls -la /usr/local/bin/ethereal
# Should show: -rwxr-xr-x
```

### Missing Features

**Problem:** Some menu options don't work

**Solution:**
```bash
# Install missing packages
sudo ethereal
# Navigate to the failing feature
# Note the error message
# Install the required package manually
```

## Uninstallation

To remove Ethereal:

```bash
sudo rm /usr/local/bin/ethereal
sudo rm -rf /usr/local/lib/ethereal
sudo rm -rf /etc/ethereal
sudo rm -rf /var/log/ethereal
```

## Getting Help

- **Documentation:** [User Guide](USER_GUIDE.md)
- **Troubleshooting:** [Troubleshooting Guide](TROUBLESHOOTING.md)
- **Issues:** [GitHub Issues](https://github.com/yourusername/ethereal/issues)
- **Email:** alex25bboy@gmail.com

---

**Next:** [User Guide](USER_GUIDE.md) | [Troubleshooting](TROUBLESHOOTING.md)
