# Ethereal - Troubleshooting Guide

## Common Issues and Solutions

### Installation Issues

#### Package Installation Fails

**Symptoms:**

```
E: Unable to locate package <package-name>
E: Package <package-name> has no installation candidate
```

**Solutions:**

1. **Update package lists:**

```bash
# Debian/Ubuntu
sudo apt update

# RHEL/Fedora
sudo dnf update
```

2. **Enable additional repositories:**

```bash
# Debian - enable contrib and non-free
sudo sed -i 's/main$/main contrib non-free non-free-firmware/' /etc/apt/sources.list
sudo apt update

# RHEL/CentOS - enable EPEL
sudo dnf install epel-release -y
```

3. **Install critical packages manually:**

```bash
# Debian/Ubuntu
sudo apt install procps util-linux less lsof iproute2 systemd

# RHEL/Fedora
sudo dnf install procps-ng util-linux less lsof iproute systemd
```

#### Dependency Conflicts

**Symptoms:**

```
The following packages have unmet dependencies:
 package-name : Depends: other-package but it is not going to be installed
```

**Solutions:**

1. **Fix broken dependencies:**

```bash
# Debian/Ubuntu
sudo apt --fix-broken install
sudo dpkg --configure -a

# RHEL/Fedora
sudo dnf check
sudo dnf distro-sync
```

2. **Use minimal requirements:**

```bash
cd ethereal
# Edit install.sh to use requirements-minimal.txt
sudo bash install/install.sh
```

---

### Runtime Issues

#### Command Not Found Errors

**Symptoms:**

```
/home/admin/ethereal/lib/performance.sh: line 75: top: command not found
```

**Solutions:**

1. **Install missing package:**

```bash
# Identify which package provides the command
# Debian/Ubuntu
apt-file search top
# or
dpkg -S /usr/bin/top

# RHEL/Fedora
dnf provides top

# Install the package
sudo apt install procps  # Debian/Ubuntu
sudo dnf install procps-ng  # RHEL/Fedora
```

2. **Common command-to-package mappings:**

| Command       | Debian/Ubuntu Package | RHEL/Fedora Package |
| ------------- | --------------------- | ------------------- |
| top, ps, free | procps                | procps-ng           |
| lsblk, mount  | util-linux            | util-linux          |
| ip, ss        | iproute2              | iproute             |
| systemctl     | systemd               | systemd             |
| bc            | bc                    | bc                  |
| lsusb         | usbutils              | usbutils            |

#### Permission Denied

**Symptoms:**

```
Permission denied
bash: /usr/local/bin/ethereal: Permission denied
```

**Solutions:**

1. **Run with sudo:**

```bash
sudo ethereal
```

2. **Fix permissions:**

```bash
sudo chmod +x /usr/local/bin/ethereal
sudo chmod -R 755 /usr/local/lib/ethereal
```

#### systemd Not Available

**Symptoms:**

```
System has not been booted with systemd as init system (PID 1). Can't operate.
Failed to connect to bus: Host is down
```

**Cause:** Running in Docker container or system without systemd

**Solutions:**

1. **Skip systemd-dependent features** - This is normal in Docker
2. **Use a VM instead of Docker** for full functionality
3. **Run Docker with systemd:**

```bash
docker run -d --privileged \
  -v /sys/fs/cgroup:/sys/fs/cgroup:ro \
  --name ethereal \
  ethereal:latest /lib/systemd/systemd
```

#### iptables Permission Denied

**Symptoms:**

```
ERROR: problem running iptables: iptables v1.8.11 (nf_tables):
Could not fetch rule set generation id: Permission denied (you must be root)
```

**Cause:** Docker container without NET_ADMIN capability

**Solutions:**

1. **Run Docker with privileges:**

```bash
docker run --privileged --cap-add=NET_ADMIN ethereal:latest
```

2. **Skip firewall features** in Docker (they won't work anyway)

---

### Feature-Specific Issues

#### Docker Management Not Working

**Problem:** Docker commands fail

**Solutions:**

1. **Install Docker:**

```bash
# Debian/Ubuntu
curl -fsSL https://get.docker.com | sudo bash

# RHEL/Fedora
sudo dnf install docker -y
sudo systemctl start docker
sudo systemctl enable docker
```

2. **Add user to docker group:**

```bash
sudo usermod -aG docker $USER
# Logout and login again
```

#### Database Clients Not Found

**Problem:** mysql, psql, redis-cli not found

**Solutions:**

```bash
# Debian/Ubuntu
sudo apt install mariadb-client postgresql-client redis-tools

# RHEL/Fedora
sudo dnf install mariadb postgresql redis
```

#### Monitoring Tools Missing

**Problem:** htop, btop, glances not available

**Solutions:**

```bash
# Debian/Ubuntu
sudo apt install htop btop glances nmon iotop

# RHEL/Fedora
sudo dnf install htop glances nmon iotop
# btop may need EPEL or manual installation
```

---

### Performance Issues

#### Slow Menu Navigation

**Cause:** System resource constraints

**Solutions:**

1. **Check system resources:**

```bash
free -h
df -h
top
```

2. **Close unnecessary programs**

3. **Increase VM/container resources** if applicable

#### High Memory Usage

**Cause:** Multiple monitoring tools running

**Solutions:**

1. **Exit monitoring tools** when not in use
2. **Use lightweight alternatives:**
   - Use `top` instead of `htop`
   - Use `ps` instead of `glances`

---

### Distribution-Specific Issues

#### Debian Testing/Unstable

**Problem:** Package dependency conflicts

**Solution:** Use Debian Stable (Bookworm) instead

#### Ubuntu Snap Conflicts

**Problem:** Snap packages interfering

**Solution:**

```bash
# Remove snap versions
sudo snap remove <package>

# Install from apt
sudo apt install <package>
```

#### RHEL Subscription Required

**Problem:** Some packages require active subscription

**Solutions:**

1. **Use Rocky Linux or AlmaLinux** (free RHEL clones)
2. **Enable free developer subscription:**

```bash
sudo subscription-manager register
sudo subscription-manager attach --auto
```

#### Arch AUR Packages

**Problem:** Some packages only in AUR

**Solution:**

```bash
# Install yay
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si

# Install AUR packages
yay -S <package-name>
```

---

### Docker-Specific Issues

#### Container Exits Immediately

**Problem:** Container stops after starting

**Solution:**

```bash
# Run with interactive terminal
docker run -it ethereal:latest bash

# Or keep container running
docker run -d ethereal:latest tail -f /dev/null
```

#### Cannot Access Container

**Problem:** `docker exec` fails

**Solution:**

```bash
# Check if container is running
docker ps -a

# Start container if stopped
docker start <container-id>

# Then exec
docker exec -it <container-id> bash
```

#### Volume Permissions

**Problem:** Permission denied in mounted volumes

**Solution:**

```bash
# Run container with user mapping
docker run -u $(id -u):$(id -g) ethereal:latest

# Or fix permissions
sudo chown -R $(id -u):$(id -g) /path/to/volume
```

---

## Getting More Help

### Check Logs

```bash
# Ethereal logs
sudo tail -f /var/log/ethereal/ethereal.log

# System logs
sudo journalctl -xe
sudo tail -f /var/log/syslog  # Debian/Ubuntu
sudo tail -f /var/log/messages  # RHEL/Fedora
```

### Enable Debug Mode

```bash
# Run with verbose output
sudo bash -x /usr/local/bin/ethereal
```

### Report an Issue

If you can't resolve the issue:

1. **Gather information:**

```bash
# System info
uname -a
cat /etc/os-release
ethereal --version

# Error messages
sudo ethereal 2>&1 | tee ethereal-error.log
```

2. **Create GitHub issue:**

   - Go to: https://github.com/yourusername/ethereal/issues
   - Click "New Issue"
   - Include:
     - Distribution and version
     - Ethereal version
     - Error messages
     - Steps to reproduce

3. **Contact maintainer:**
   - Email: alex25bboy@gmail.com
   - Include the same information as above

---

**Related:** [Installation Guide](INSTALLATION.md) | [User Guide](USER_GUIDE.md)
