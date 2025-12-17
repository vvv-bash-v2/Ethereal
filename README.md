# Ethereal V2 🌌

**Professional Linux System Administration Tool**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Version](https://img.shields.io/badge/version-2.0.0-blue.svg)](https://github.com/yourusername/ethereal)
[![Platform](https://img.shields.io/badge/platform-Linux-lightgrey.svg)](https://www.linux.org/)

Ethereal is a comprehensive, multi-distribution Linux system administration tool with an intuitive menu-driven interface. Designed for system administrators, DevOps engineers, and Linux enthusiasts.

## ✨ Features

### 🔍 **System Diagnostics**

- Complete system information (CPU, RAM, Disk, Network)
- Hardware detection and monitoring
- Performance metrics and analysis

### 📊 **Performance Monitoring**

- Real-time CPU, RAM, and disk monitoring
- Process analysis and management
- SWAP management
- Network performance tracking
- I/O statistics

### 🔒 **Security & Hardening**

- Security audit and recommendations
- SSH hardening
- Firewall configuration (UFW/firewalld)
- AppArmor/SELinux management
- File permissions audit

### 💾 **Backup & Recovery**

- System backup and restore
- Incremental backups
- Compression and encryption
- Automated backup scheduling

### 🐳 **Docker Management**

- Container management
- Image operations
- Network and volume management
- Docker Compose support

### 🗄️ **Database Management**

- MySQL/MariaDB administration
- PostgreSQL management
- Redis operations
- Backup and restore

### 📝 **Log Analysis**

- System log viewing and analysis
- Real-time log monitoring
- Log rotation management
- Advanced filtering

### 👥 **User Management**

- User and group administration
- Password policies
- Permission management
- Session monitoring

### 🔄 **Automation**

- Cron job management
- Scheduled task creation
- Script automation
- Task scheduling

### 📈 **Reporting**

- System reports generation
- Performance reports
- Security audit reports
- PDF/HTML export

## 🚀 Quick Start

### One-Line Installation

```bash
curl -fsSL https://raw.githubusercontent.com/yourusername/ethereal/main/install.sh | sudo bash
```

### Manual Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/ethereal.git
cd ethereal

# Run the installer
sudo bash install/install.sh

# Launch Ethereal
sudo ethereal
```

## 💻 Supported Distributions

| Distribution    | Version                 | Package Manager | Status             |
| --------------- | ----------------------- | --------------- | ------------------ |
| **Debian**      | 11, 12                  | APT             | ✅ Fully Supported |
| **Ubuntu**      | 20.04, 22.04, 24.04 LTS | APT             | ✅ Fully Supported |
| **RHEL**        | 8, 9                    | DNF/YUM         | ✅ Fully Supported |
| **CentOS**      | Stream 8, 9             | DNF/YUM         | ✅ Fully Supported |
| **Rocky Linux** | 8, 9                    | DNF/YUM         | ✅ Fully Supported |
| **AlmaLinux**   | 8, 9                    | DNF/YUM         | ✅ Fully Supported |
| **Fedora**      | 38, 39, 40+             | DNF             | ✅ Fully Supported |
| **Arch Linux**  | Latest                  | Pacman          | 🔄 Beta Support    |

## 📋 Requirements

### Minimum Requirements

- Linux distribution (see supported list above)
- Root or sudo access
- 512 MB RAM
- 100 MB disk space

### Recommended

- 1 GB RAM or more
- 500 MB disk space
- Active internet connection for package installation

## 🐳 Docker Support

Run Ethereal in a Docker container:

```bash
# Build the image
docker build -t ethereal:latest .

# Run the container
docker run -it --rm --privileged ethereal:latest

# Inside the container
sudo ethereal
```

**Note:** Some features (systemd, firewall) have limitations in Docker containers.

## 📖 Documentation

- [Installation Guide](docs/INSTALLATION.md)
- [User Guide](docs/USER_GUIDE.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Development Guide](docs/DEVELOPMENT.md)

## 🎯 Main Menu

```
╔═══════════════════════════════════════════════════════════════════════════╗
║                          MENÚ PRINCIPAL                                    ║
╚═══════════════════════════════════════════════════════════════════════════╝

  [1] Diagnóstico del sistema
  [2] Herramientas de monitoreo
  [3] Rendimiento y optimización
  [4] Análisis de logs
  [5] Seguridad y hardening
  [6] Gestión de usuarios
  [7] Mantenimiento del sistema
  [8] Gestión de red
  [9] Backup y restauración
  [10] Docker y contenedores
  [11] Automatización y programación
  [12] Gestión de bases de datos
  [13] Gestión de almacenamiento
  [14] Generación de reportes
  [15] Integración con dominio
  [16] Administración del sistema

  [0] Salir
```

## 🛠️ Development

### Project Structure

```
ethereal/
├── ethereal.sh              # Main entry point
├── lib/                     # Core modules
│   ├── distro.sh           # Distribution detection
│   ├── package.sh          # Package manager abstraction
│   ├── core.sh             # Core utilities
│   ├── ui.sh               # User interface
│   └── ...                 # Feature modules
├── config/                  # Configuration files
├── requirements/            # Distribution-specific packages
└── install/                 # Installation scripts
```

### Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built with ❤️ for the Linux community
- Inspired by various system administration tools
- Thanks to all contributors

## 📧 Contact

- **Author:** Alex
- **Email:** alex25bboy@gmail.com
- **GitHub:** [@yourusername](https://github.com/yourusername)

## 🔄 Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history.

## ⚠️ Disclaimer

This tool requires root/sudo access and can make system-level changes. Always:

- Test in a non-production environment first
- Review changes before applying
- Keep backups of important data
- Use at your own risk

---

**Made with 🌌 Ethereal - Elevate your Linux administration**
