# Ethereal - Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2025-12-17

### 🎉 Major Release - Multi-Distribution Support

### Added

- **Multi-distribution support**
  - Debian/Ubuntu (APT)
  - RHEL/CentOS/Rocky/Alma (DNF/YUM)
  - Fedora (DNF)
  - Arch Linux (Pacman) - Beta
- **Distribution detection module** (`lib/distro.sh`)
  - Automatic OS detection
  - Package manager identification
  - Version detection
- **Package manager abstraction** (`lib/package.sh`)
  - Unified interface for all package managers
  - Cross-distribution package installation
  - Automatic package name mapping
- **Distribution-specific requirements**
  - Separate requirements files per distro
  - Optimized package lists
- **Comprehensive documentation**
  - README.md with full feature list
  - Installation guide
  - User guide
  - Troubleshooting guide
- **GitHub repository preparation**
  - .gitignore
  - CONTRIBUTING.md
  - LICENSE (MIT)
  - Proper project structure

### Changed

- **Installer rewritten** for multi-distro support
  - Detects distribution automatically
  - Uses appropriate package manager
  - Handles distro-specific configurations
- **Improved error handling**
  - Better error messages
  - Graceful degradation for missing packages
  - Docker-aware (detects container limitations)
- **Module organization**
  - Cleaner separation of concerns
  - Better code reusability
  - Improved maintainability

### Fixed

- Missing critical packages (procps, util-linux, less, lsof)
- Command not found errors for top, ps, free, lsblk, etc.
- Menu navigation issues
- Return to main menu functionality
- Package dependency conflicts in Debian Testing/Unstable
- Repository configuration issues

### Removed

- Debian-only assumptions
- Hardcoded APT commands
- Unnecessary development files
- Old backup files

## [1.0.0] - 2024-XX-XX

### Initial Release

### Added

- Basic system administration menu
- Debian/Ubuntu support only
- Core features:
  - System diagnostics
  - User management
  - Network tools
  - Storage management
  - Basic monitoring

---

## Version History

- **v2.0.0** - Multi-distribution support, major refactor
- **v1.0.0** - Initial Debian-only release

## Upgrade Guide

### From v1.x to v2.0

1. Backup your current installation
2. Remove old version: `sudo rm -rf /usr/local/lib/ethereal`
3. Install v2.0: `sudo bash install/install.sh`
4. Configuration files are compatible (no changes needed)

## Future Releases

### Planned for v2.1

- [ ] Web interface (optional)
- [ ] Remote management support
- [ ] Plugin system
- [ ] Configuration profiles
- [ ] Multi-language support

### Planned for v2.2

- [ ] Ansible integration
- [ ] Terraform support
- [ ] Cloud provider integrations (AWS, Azure, GCP)
- [ ] Kubernetes management

---

For detailed information about each release, see the [GitHub Releases](https://github.com/yourusername/ethereal/releases) page.
