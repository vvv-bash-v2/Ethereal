# Ethereal - User Guide

## Quick Start

```bash
# Run Ethereal
sudo ethereal

# Navigate using numbers
# Press 0 to go back
# Press Ctrl+C to exit
```

## Main Menu

```
[1] System Diagnostics       - View system information
[2] Monitoring Tools          - Real-time monitoring
[3] Performance & Optimization - CPU, RAM, SWAP management
[4] Log Analysis             - View and analyze logs
[5] Security & Hardening     - Security audit and configuration
[6] User Management          - Create, modify, delete users
[7] System Maintenance       - Updates, cleanup, repairs
[8] Network Management       - Network configuration
[9] Backup & Restore         - System backups
[10] Docker Management       - Container operations
[11] Automation              - Cron jobs, scheduled tasks
[12] Database Management     - MySQL, PostgreSQL, Redis
[13] Storage Management      - Disks, partitions, filesystems
[14] Report Generation       - System reports
[15] Domain Integration      - Active Directory, LDAP
[16] System Administration   - Hostname, timezone, services
```

## Common Tasks

### View System Information

1. Run `sudo ethereal`
2. Select `[1] System Diagnostics`
3. View CPU, RAM, Disk, Network info

### Monitor System Performance

1. Select `[2] Monitoring Tools`
2. Choose monitoring tool (htop, btop, glances)
3. Press `q` to exit monitoring tool

### Manage Users

1. Select `[6] User Management`
2. Choose action:
   - `[1]` Create user
   - `[2]` Delete user
   - `[3]` Modify user
   - `[4]` Lock/unlock user

### Create Backup

1. Select `[9] Backup & Restore`
2. Choose `[1] Create backup`
3. Select what to backup
4. Choose destination

### Manage Docker Containers

1. Select `[10] Docker Management`
2. Choose action:
   - `[1]` List containers
   - `[2]` Start/stop container
   - `[3]` View logs
   - `[4]` Execute command

## Tips

- **Always use sudo** - Ethereal requires root privileges
- **Read prompts carefully** - Some actions are irreversible
- **Use [0] to go back** - Don't use Ctrl+C mid-operation
- **Check logs** - `/var/log/ethereal/ethereal.log`

## Keyboard Shortcuts

- `0` - Return to previous menu
- `Ctrl+C` - Emergency exit (may leave incomplete operations)
- `Enter` - Confirm selection
- `q` - Quit monitoring tools

## Safety Features

- **Confirmation prompts** for destructive actions
- **Automatic backups** before system changes
- **Logging** of all operations
- **Rollback capability** for some operations

## Limitations

### Docker Containers

- systemd services don't work
- Firewall management limited
- Hardware detection limited

### Remote Systems

- Some features require local access
- Hardware monitoring may be limited

## Getting Help

- **Documentation:** [Installation](INSTALLATION.md) | [Troubleshooting](TROUBLESHOOTING.md)
- **Issues:** https://github.com/yourusername/ethereal/issues
- **Email:** alex25bboy@gmail.com
