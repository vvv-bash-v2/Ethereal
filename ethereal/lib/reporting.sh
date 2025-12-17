#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - System Reporting Module
# Generates comprehensive system reports in multiple formats
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

REPORT_DIR="${REPORT_DIR:-/var/log/ethereal/reports}"

#######################################
# Reporting operations menu
#######################################
reporting_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                    GENERACIÓN DE REPORTES                                  ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Reporte completo del sistema"
        echo -e "${WHITE}  [2]${NC} Reporte de seguridad"
        echo -e "${WHITE}  [3]${NC} Reporte de rendimiento"
        echo -e "${WHITE}  [4]${NC} Reporte de inventario de hardware"
        echo -e "${WHITE}  [5]${NC} Reporte de red"
        echo -e "${WHITE}  [6]${NC} Reporte de usuarios y permisos"
        echo -e "${WHITE}  [7]${NC} Ver reportes generados"
        echo -e "${WHITE}  [8]${NC} Exportar reporte (HTML/PDF)"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) generate_full_report ;;
            2) generate_security_report ;;
            3) generate_performance_report ;;
            4) generate_hardware_report ;;
            5) generate_network_report ;;
            6) generate_users_report ;;
            7) view_reports ;;
            8) export_report ;;
            0)
                log_event "REPORTES: Salida del módulo de reportes"
                return
                ;;
            *)
                echo -e "${RED}✗ Opción no válida${NC}"
                sleep 1
                ;;
        esac
    done
}

#######################################
# Generate full system report
#######################################
generate_full_report() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  REPORTE COMPLETO DEL SISTEMA                             ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Generando reporte completo" 0.5
    
    sudo mkdir -p "$REPORT_DIR"
    local report_file="$REPORT_DIR/full_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "═══════════════════════════════════════════════════════════════════════════"
        echo "ETHEREAL - REPORTE COMPLETO DEL SISTEMA"
        echo "Generado: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Hostname: $(hostname)"
        echo "═══════════════════════════════════════════════════════════════════════════"
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "1. INFORMACIÓN DEL SISTEMA"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "Sistema Operativo:"
        cat /etc/os-release 2>/dev/null || echo "No disponible"
        echo ""
        echo "Kernel:"
        uname -a
        echo ""
        echo "Uptime:"
        uptime
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "2. HARDWARE"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "CPU:"
        lscpu | grep -E "Model name|CPU\(s\)|Thread|Core|Socket"
        echo ""
        echo "Memoria:"
        free -h
        echo ""
        echo "Discos:"
        lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,FSTYPE
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "3. RED"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "Interfaces:"
        ip -br addr
        echo ""
        echo "Rutas:"
        ip route
        echo ""
        echo "Puertos en escucha:"
        sudo ss -tulpn | grep LISTEN
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "4. ALMACENAMIENTO"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        df -h
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "5. USUARIOS"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        echo "Usuarios del sistema:"
        awk -F: '$3 >= 1000 {print $1" (UID: "$3")"}' /etc/passwd
        echo ""
        echo "Usuarios conectados:"
        who
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "6. SERVICIOS"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        systemctl list-units --type=service --state=running --no-pager
        echo ""
        
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "7. PROCESOS TOP 10"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo ""
        ps aux --sort=-%cpu | head -11
        echo ""
        
        echo "═══════════════════════════════════════════════════════════════════════════"
        echo "FIN DEL REPORTE"
        echo "═══════════════════════════════════════════════════════════════════════════"
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte generado: $report_file${NC}"
    echo ""
    echo -ne "${WHITE}¿Mostrar reporte? (s/n): ${NC}"
    read -r show
    
    if [[ "$show" =~ ^[Ss]$ ]]; then
        less "$report_file"
    fi
    
    log_event "REPORTES: Reporte completo generado"
    pause
}

#######################################
# Generate security report
#######################################
generate_security_report() {
    show_header
    echo -e "${CYAN}Generando reporte de seguridad...${NC}"
    
    sudo mkdir -p "$REPORT_DIR"
    local report_file="$REPORT_DIR/security_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "REPORTE DE SEGURIDAD - $(date)"
        echo "═══════════════════════════════════════════════════════════════"
        echo ""
        
        echo "SSH Configuration:"
        grep -E "PermitRootLogin|PasswordAuthentication|Port" /etc/ssh/sshd_config 2>/dev/null || echo "N/A"
        echo ""
        
        echo "Firewall Status:"
        sudo ufw status verbose 2>/dev/null || echo "UFW not installed"
        echo ""
        
        echo "Open Ports:"
        sudo ss -tulpn | grep LISTEN
        echo ""
        
        echo "Failed Login Attempts (last 20):"
        sudo grep "Failed password" /var/log/auth.log 2>/dev/null | tail -20 || echo "N/A"
        echo ""
        
        echo "SUID Files:"
        find / -type f -perm -4000 2>/dev/null | head -20
        echo ""
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte de seguridad generado: $report_file${NC}"
    log_event "REPORTES: Reporte de seguridad generado"
    pause
}

#######################################
# Generate performance report
#######################################
generate_performance_report() {
    show_header
    echo -e "${CYAN}Generando reporte de rendimiento...${NC}"
    
    sudo mkdir -p "$REPORT_DIR"
    local report_file="$REPORT_DIR/performance_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "REPORTE DE RENDIMIENTO - $(date)"
        echo "═══════════════════════════════════════════════════════════════"
        echo ""
        
        echo "CPU Usage:"
        top -bn1 | grep "Cpu(s)"
        echo ""
        
        echo "Memory Usage:"
        free -h
        echo ""
        
        echo "Disk I/O:"
        iostat 2>/dev/null || echo "iostat not available"
        echo ""
        
        echo "Load Average:"
        uptime
        echo ""
        
        echo "Top 10 CPU Consumers:"
        ps aux --sort=-%cpu | head -11
        echo ""
        
        echo "Top 10 Memory Consumers:"
        ps aux --sort=-%mem | head -11
        echo ""
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte de rendimiento generado: $report_file${NC}"
    log_event "REPORTES: Reporte de rendimiento generado"
    pause
}

#######################################
# Generate hardware report
#######################################
generate_hardware_report() {
    show_header
    echo -e "${CYAN}Generando reporte de hardware...${NC}"
    
    sudo mkdir -p "$REPORT_DIR"
    local report_file="$REPORT_DIR/hardware_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "REPORTE DE HARDWARE - $(date)"
        echo "═══════════════════════════════════════════════════════════════"
        echo ""
        
        echo "System Information:"
        sudo dmidecode -t system 2>/dev/null || echo "dmidecode not available"
        echo ""
        
        echo "CPU Information:"
        lscpu
        echo ""
        
        echo "Memory Information:"
        sudo dmidecode -t memory 2>/dev/null | grep -E "Size|Speed|Type:" || free -h
        echo ""
        
        echo "Disk Information:"
        lsblk -o NAME,SIZE,TYPE,MODEL,SERIAL
        echo ""
        
        echo "PCI Devices:"
        lspci
        echo ""
        
        echo "USB Devices:"
        lsusb
        echo ""
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte de hardware generado: $report_file${NC}"
    log_event "REPORTES: Reporte de hardware generado"
    pause
}

#######################################
# Generate network report
#######################################
generate_network_report() {
    show_header
    echo -e "${CYAN}Generando reporte de red...${NC}"
    
    sudo mkdir -p "$REPORT_DIR"
    local report_file="$REPORT_DIR/network_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "REPORTE DE RED - $(date)"
        echo "═══════════════════════════════════════════════════════════════"
        echo ""
        
        echo "Network Interfaces:"
        ip addr
        echo ""
        
        echo "Routing Table:"
        ip route
        echo ""
        
        echo "DNS Configuration:"
        cat /etc/resolv.conf
        echo ""
        
        echo "Active Connections:"
        ss -s
        echo ""
        
        echo "Listening Ports:"
        sudo ss -tulpn | grep LISTEN
        echo ""
        
        echo "Network Statistics:"
        netstat -i 2>/dev/null || ip -s link
        echo ""
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte de red generado: $report_file${NC}"
    log_event "REPORTES: Reporte de red generado"
    pause
}

#######################################
# Generate users report
#######################################
generate_users_report() {
    show_header
    echo -e "${CYAN}Generando reporte de usuarios...${NC}"
    
    sudo mkdir -p "$REPORT_DIR"
    local report_file="$REPORT_DIR/users_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "REPORTE DE USUARIOS Y PERMISOS - $(date)"
        echo "═══════════════════════════════════════════════════════════════"
        echo ""
        
        echo "System Users:"
        awk -F: '{print $1" (UID: "$3", GID: "$4", Home: "$6")"}' /etc/passwd
        echo ""
        
        echo "Groups:"
        cat /etc/group
        echo ""
        
        echo "Sudo Users:"
        grep -E "^sudo|^wheel" /etc/group
        echo ""
        
        echo "Last Logins:"
        last -20
        echo ""
        
        echo "Currently Logged In:"
        who
        echo ""
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte de usuarios generado: $report_file${NC}"
    log_event "REPORTES: Reporte de usuarios generado"
    pause
}

#######################################
# View generated reports
#######################################
view_reports() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    REPORTES GENERADOS                                      ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if [ ! -d "$REPORT_DIR" ] || [ -z "$(ls -A "$REPORT_DIR" 2>/dev/null)" ]; then
        echo -e "${YELLOW}ℹ No hay reportes disponibles${NC}"
        pause
        return
    fi
    
    echo -e "${WHITE}Reportes disponibles:${NC}"
    echo ""
    
    local reports=($(find "$REPORT_DIR" -type f -name "*.txt" 2>/dev/null | sort -r))
    
    if [ ${#reports[@]} -eq 0 ]; then
        echo -e "${YELLOW}ℹ No se encontraron reportes${NC}"
        pause
        return
    fi
    
    local i=1
    for report in "${reports[@]}"; do
        local size=$(du -h "$report" | awk '{print $1}')
        local date=$(stat -c %y "$report" 2>/dev/null | cut -d' ' -f1,2 | cut -d'.' -f1)
        echo -e "  [$i] $(basename "$report") ($size) - $date"
        ((i++))
    done
    
    echo ""
    echo -ne "${CYAN}» Seleccione reporte a ver [1-${#reports[@]}] o 0 para volver: ${NC}"
    read -r selection
    
    if [[ "$selection" =~ ^[0-9]+$ ]] && [ "$selection" -ge 1 ] && [ "$selection" -le "${#reports[@]}" ]; then
        less "${reports[$((selection-1))]}"
    fi
    
    log_event "REPORTES: Reportes consultados"
}

#######################################
# Export report
#######################################
export_report() {
    show_header
    echo -e "${CYAN}Exportar reporte${NC}"
    echo ""
    echo -e "${YELLOW}Funcionalidad de exportación HTML/PDF requiere herramientas adicionales${NC}"
    echo -e "${WHITE}Los reportes se generan en formato texto en: $REPORT_DIR${NC}"
    pause
}
