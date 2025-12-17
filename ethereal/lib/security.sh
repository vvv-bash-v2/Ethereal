#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Security Hardening Module
# Provides security auditing, hardening, and vulnerability management
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Security operations menu
# Globals:
#   CYAN, YELLOW, WHITE, GREEN, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Security menu and results to stdout
#######################################
security_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                    SEGURIDAD Y HARDENING                                   ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Auditoría de seguridad del sistema"
        echo -e "${WHITE}  [2]${NC} Hardening de SSH"
        echo -e "${WHITE}  [3]${NC} Gestión de Fail2ban"
        echo -e "${WHITE}  [4]${NC} Escaneo de puertos abiertos"
        echo -e "${WHITE}  [5]${NC} Gestión avanzada de firewall (UFW)"
        echo -e "${WHITE}  [6]${NC} Análisis de permisos críticos"
        echo -e "${WHITE}  [7]${NC} Gestión de actualizaciones de seguridad"
        echo -e "${WHITE}  [8]${NC} Verificación de integridad del sistema"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) security_audit ;;
            2) ssh_hardening ;;
            3) fail2ban_management ;;
            4) port_scanning ;;
            5) firewall_advanced ;;
            6) permission_analysis ;;
            7) security_updates ;;
            8) integrity_check ;;
            0)
                log_event "SEGURIDAD: Salida del módulo de seguridad"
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
# Performs comprehensive security audit
#######################################
security_audit() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    AUDITORÍA DE SEGURIDAD                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Ejecutando auditoría de seguridad" 0.3
    log_event "SEGURIDAD: Iniciando auditoría de seguridad"
    
    local issues=0
    
    # Check root login
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ CONFIGURACIÓN SSH                                                       │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    if grep -q "^PermitRootLogin yes" /etc/ssh/sshd_config 2>/dev/null; then
        echo -e "${RED}✗ Login root por SSH está habilitado (RIESGO ALTO)${NC}"
        ((issues++))
    else
        echo -e "${GREEN}✓ Login root por SSH está deshabilitado${NC}"
    fi
    
    if grep -q "^PasswordAuthentication yes" /etc/ssh/sshd_config 2>/dev/null; then
        echo -e "${YELLOW}⚠ Autenticación por contraseña habilitada (considere usar solo claves)${NC}"
    else
        echo -e "${GREEN}✓ Autenticación por contraseña deshabilitada${NC}"
    fi
    
    # Check firewall
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ FIREWALL                                                                │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    if command -v ufw &>/dev/null; then
        if sudo ufw status | grep -q "Status: active"; then
            echo -e "${GREEN}✓ UFW está activo${NC}"
        else
            echo -e "${RED}✗ UFW está inactivo (RIESGO ALTO)${NC}"
            ((issues++))
        fi
    else
        echo -e "${YELLOW}⚠ UFW no está instalado${NC}"
    fi
    
    # Check for users with empty passwords
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ USUARIOS Y CONTRASEÑAS                                                  │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local empty_pass=$(sudo awk -F: '($2 == "" ) { print $1 }' /etc/shadow 2>/dev/null | wc -l)
    if [ "$empty_pass" -gt 0 ]; then
        echo -e "${RED}✗ $empty_pass usuario(s) con contraseña vacía (RIESGO CRÍTICO)${NC}"
        ((issues++))
    else
        echo -e "${GREEN}✓ No hay usuarios con contraseña vacía${NC}"
    fi
    
    # Check sudo configuration
    if [ -f /etc/sudoers ]; then
        if sudo grep -q "NOPASSWD" /etc/sudoers /etc/sudoers.d/* 2>/dev/null; then
            echo -e "${YELLOW}⚠ Configuración NOPASSWD encontrada en sudoers${NC}"
        else
            echo -e "${GREEN}✓ No se encontró configuración NOPASSWD${NC}"
        fi
    fi
    
    # Check for world-writable files
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ PERMISOS DE ARCHIVOS                                                    │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${WHITE}Buscando archivos con permisos peligrosos...${NC}"
    local writable=$(find /etc /usr/bin /usr/sbin -type f -perm -002 2>/dev/null | wc -l)
    if [ "$writable" -gt 0 ]; then
        echo -e "${YELLOW}⚠ $writable archivo(s) crítico(s) con permisos de escritura global${NC}"
    else
        echo -e "${GREEN}✓ No se encontraron archivos críticos con permisos peligrosos${NC}"
    fi
    
    # Check for listening services
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ SERVICIOS EN ESCUCHA                                                    │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${WHITE}Puertos abiertos:${NC}"
    sudo ss -tulpn | grep LISTEN | awk '{print "  "$5" - "$7}' | head -10
    
    # Summary
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ RESUMEN                                                                 │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    if [ $issues -eq 0 ]; then
        echo -e "${GREEN}✓ No se encontraron problemas críticos de seguridad${NC}"
    else
        echo -e "${RED}✗ Se encontraron $issues problema(s) crítico(s) de seguridad${NC}"
        echo -e "${YELLOW}  Revise los detalles arriba y tome medidas correctivas${NC}"
    fi
    
    log_event "SEGURIDAD: Auditoría completada - $issues problemas encontrados"
    pause
}

#######################################
# SSH hardening configuration
#######################################
ssh_hardening() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                        HARDENING DE SSH                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Configuraciones de hardening disponibles:${NC}"
    echo ""
    echo -e "${WHITE}  [1]${NC} Deshabilitar login root"
    echo -e "${WHITE}  [2]${NC} Deshabilitar autenticación por contraseña"
    echo -e "${WHITE}  [3]${NC} Cambiar puerto SSH (por defecto 22)"
    echo -e "${WHITE}  [4]${NC} Configurar timeout de sesión"
    echo -e "${WHITE}  [5]${NC} Aplicar todas las configuraciones recomendadas"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            if confirm_action "¿Deshabilitar login root por SSH?"; then
                sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.ethereal.bak
                sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
                sudo systemctl restart sshd || sudo systemctl restart ssh
                echo -e "${GREEN}✓ Login root deshabilitado${NC}"
                log_event "SEGURIDAD: SSH - Login root deshabilitado"
            fi
            ;;
        2)
            if confirm_action "¿Deshabilitar autenticación por contraseña (solo claves SSH)?"; then
                sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.ethereal.bak
                sudo sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
                sudo systemctl restart sshd || sudo systemctl restart ssh
                echo -e "${GREEN}✓ Autenticación por contraseña deshabilitada${NC}"
                echo -e "${YELLOW}⚠ Asegúrese de tener configuradas claves SSH antes de cerrar sesión${NC}"
                log_event "SEGURIDAD: SSH - Autenticación por contraseña deshabilitada"
            fi
            ;;
        3)
            echo -ne "${WHITE}Nuevo puerto SSH [2222]: ${NC}"
            read -r new_port
            new_port=${new_port:-2222}
            
            if [[ "$new_port" =~ ^[0-9]+$ ]] && [ "$new_port" -ge 1024 ] && [ "$new_port" -le 65535 ]; then
                if confirm_action "¿Cambiar puerto SSH a $new_port?"; then
                    sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.ethereal.bak
                    sudo sed -i "s/^#*Port.*/Port $new_port/" /etc/ssh/sshd_config
                    
                    # Update firewall if ufw is active
                    if command -v ufw &>/dev/null && sudo ufw status | grep -q "Status: active"; then
                        sudo ufw allow "$new_port/tcp"
                        echo -e "${GREEN}✓ Regla de firewall añadida para puerto $new_port${NC}"
                    fi
                    
                    sudo systemctl restart sshd || sudo systemctl restart ssh
                    echo -e "${GREEN}✓ Puerto SSH cambiado a $new_port${NC}"
                    echo -e "${YELLOW}⚠ Conecte en la próxima sesión usando: ssh -p $new_port usuario@host${NC}"
                    log_event "SEGURIDAD: SSH - Puerto cambiado a $new_port"
                fi
            else
                echo -e "${RED}✗ Puerto inválido${NC}"
            fi
            ;;
        4)
            echo -ne "${WHITE}Timeout de sesión en minutos [10]: ${NC}"
            read -r timeout
            timeout=${timeout:-10}
            
            if [[ "$timeout" =~ ^[0-9]+$ ]]; then
                sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.ethereal.bak
                sudo sed -i "s/^#*ClientAliveInterval.*/ClientAliveInterval $((timeout * 60))/" /etc/ssh/sshd_config
                sudo sed -i 's/^#*ClientAliveCountMax.*/ClientAliveCountMax 0/' /etc/ssh/sshd_config
                sudo systemctl restart sshd || sudo systemctl restart ssh
                echo -e "${GREEN}✓ Timeout configurado a $timeout minutos${NC}"
                log_event "SEGURIDAD: SSH - Timeout configurado a $timeout minutos"
            fi
            ;;
        5)
            if confirm_action "¿Aplicar TODAS las configuraciones de hardening recomendadas?"; then
                sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.ethereal.bak
                
                # Apply all hardening settings
                sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
                sudo sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
                sudo sed -i 's/^#*PermitEmptyPasswords.*/PermitEmptyPasswords no/' /etc/ssh/sshd_config
                sudo sed -i 's/^#*X11Forwarding.*/X11Forwarding no/' /etc/ssh/sshd_config
                sudo sed -i 's/^#*MaxAuthTries.*/MaxAuthTries 3/' /etc/ssh/sshd_config
                sudo sed -i 's/^#*ClientAliveInterval.*/ClientAliveInterval 600/' /etc/ssh/sshd_config
                sudo sed -i 's/^#*ClientAliveCountMax.*/ClientAliveCountMax 0/' /etc/ssh/sshd_config
                
                sudo systemctl restart sshd || sudo systemctl restart ssh
                echo -e "${GREEN}✓ Todas las configuraciones de hardening aplicadas${NC}"
                echo -e "${YELLOW}⚠ IMPORTANTE: Asegúrese de tener claves SSH configuradas${NC}"
                log_event "SEGURIDAD: SSH - Hardening completo aplicado"
            fi
            ;;
        0) return ;;
        *) echo -e "${RED}✗ Opción no válida${NC}"; sleep 1 ;;
    esac
    
    pause
}

#######################################
# Fail2ban management
#######################################
fail2ban_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      GESTIÓN DE FAIL2BAN                                   ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v fail2ban-client &>/dev/null; then
        echo -e "${YELLOW}ℹ Fail2ban no está instalado${NC}"
        echo -ne "${WHITE}¿Desea instalarlo? (s/n): ${NC}"
        read -r install
        
        if [[ "$install" =~ ^[Ss]$ ]]; then
            sudo apt update
            sudo apt install -y fail2ban
            sudo systemctl enable fail2ban
            sudo systemctl start fail2ban
            echo -e "${GREEN}✓ Fail2ban instalado y activado${NC}"
            log_event "SEGURIDAD: Fail2ban instalado"
        else
            return
        fi
    fi
    
    echo -e "${WHITE}  [1]${NC} Ver estado de Fail2ban"
    echo -e "${WHITE}  [2]${NC} Ver IPs bloqueadas"
    echo -e "${WHITE}  [3]${NC} Desbloquear una IP"
    echo -e "${WHITE}  [4]${NC} Ver logs de Fail2ban"
    echo -e "${WHITE}  [5]${NC} Configurar jail SSH"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            sudo fail2ban-client status
            ;;
        2)
            echo ""
            echo -e "${WHITE}IPs bloqueadas en jail SSH:${NC}"
            sudo fail2ban-client status sshd 2>/dev/null || echo -e "${YELLOW}Jail SSH no activo${NC}"
            ;;
        3)
            echo -ne "${WHITE}IP a desbloquear: ${NC}"
            read -r ip
            if validate_ipv4 "$ip"; then
                sudo fail2ban-client set sshd unbanip "$ip"
                echo -e "${GREEN}✓ IP $ip desbloqueada${NC}"
                log_event "SEGURIDAD: Fail2ban - IP $ip desbloqueada"
            fi
            ;;
        4)
            echo ""
            sudo tail -50 /var/log/fail2ban.log 2>/dev/null || echo -e "${YELLOW}Log no disponible${NC}"
            ;;
        5)
            echo -e "${WHITE}Configurando jail SSH...${NC}"
            sudo mkdir -p /etc/fail2ban/jail.d
            sudo bash -c 'cat > /etc/fail2ban/jail.d/sshd.local <<EOF
[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
findtime = 600
EOF'
            sudo systemctl restart fail2ban
            echo -e "${GREEN}✓ Jail SSH configurado (3 intentos, ban 1 hora)${NC}"
            log_event "SEGURIDAD: Fail2ban - Jail SSH configurado"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Port scanning and management
#######################################
port_scanning() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    ESCANEO DE PUERTOS                                      ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Escaneando puertos abiertos" 0.3
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ PUERTOS TCP EN ESCUCHA                                                  │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    sudo ss -tulpn | grep LISTEN | grep tcp
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ PUERTOS UDP EN ESCUCHA                                                  │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    sudo ss -tulpn | grep -v LISTEN | grep udp
    
    log_event "SEGURIDAD: Escaneo de puertos realizado"
    pause
}

#######################################
# Advanced firewall management
#######################################
firewall_advanced() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  GESTIÓN AVANZADA DE FIREWALL                             ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v ufw &>/dev/null; then
        echo -e "${YELLOW}ℹ UFW no está instalado${NC}"
        if confirm_action "¿Desea instalarlo?"; then
            sudo apt update && sudo apt install -y ufw
            echo -e "${GREEN}✓ UFW instalado${NC}"
        else
            return
        fi
    fi
    
    echo -e "${WHITE}  [1]${NC} Ver reglas actuales"
    echo -e "${WHITE}  [2]${NC} Permitir puerto/servicio"
    echo -e "${WHITE}  [3]${NC} Denegar puerto/servicio"
    echo -e "${WHITE}  [4]${NC} Eliminar regla"
    echo -e "${WHITE}  [5]${NC} Configuración rápida (SSH + Web)"
    echo -e "${WHITE}  [6]${NC} Resetear firewall"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            sudo ufw status numbered
            ;;
        2)
            echo -ne "${WHITE}Puerto o servicio a permitir: ${NC}"
            read -r port
            sudo ufw allow "$port"
            echo -e "${GREEN}✓ Regla añadida${NC}"
            log_event "SEGURIDAD: UFW - Puerto $port permitido"
            ;;
        3)
            echo -ne "${WHITE}Puerto o servicio a denegar: ${NC}"
            read -r port
            sudo ufw deny "$port"
            echo -e "${GREEN}✓ Regla añadida${NC}"
            log_event "SEGURIDAD: UFW - Puerto $port denegado"
            ;;
        4)
            sudo ufw status numbered
            echo -ne "${WHITE}Número de regla a eliminar: ${NC}"
            read -r num
            sudo ufw delete "$num"
            echo -e "${GREEN}✓ Regla eliminada${NC}"
            ;;
        5)
            if confirm_action "¿Configurar firewall para SSH (22) y Web (80,443)?"; then
                sudo ufw default deny incoming
                sudo ufw default allow outgoing
                sudo ufw allow 22/tcp
                sudo ufw allow 80/tcp
                sudo ufw allow 443/tcp
                sudo ufw --force enable
                echo -e "${GREEN}✓ Firewall configurado${NC}"
                log_event "SEGURIDAD: UFW - Configuración rápida aplicada"
            fi
            ;;
        6)
            if confirm_action "¿RESETEAR todas las reglas del firewall?"; then
                sudo ufw --force reset
                echo -e "${GREEN}✓ Firewall reseteado${NC}"
                log_event "SEGURIDAD: UFW - Firewall reseteado"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Permission analysis
#######################################
permission_analysis() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  ANÁLISIS DE PERMISOS CRÍTICOS                            ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Analizando permisos de archivos críticos" 0.5
    
    echo ""
    echo -e "${WHITE}Archivos SUID (ejecutan como propietario):${NC}"
    find / -type f -perm -4000 2>/dev/null | head -20
    
    echo ""
    echo -e "${WHITE}Archivos con permisos de escritura global en /etc:${NC}"
    find /etc -type f -perm -002 2>/dev/null || echo -e "${GREEN}  Ninguno encontrado${NC}"
    
    echo ""
    echo -e "${WHITE}Directorios con sticky bit:${NC}"
    find / -type d -perm -1000 2>/dev/null | head -10
    
    log_event "SEGURIDAD: Análisis de permisos realizado"
    pause
}

#######################################
# Security updates management
#######################################
security_updates() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                ACTUALIZACIONES DE SEGURIDAD                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Verificando actualizaciones de seguridad disponibles...${NC}"
    sudo apt update
    
    echo ""
    local security_updates=$(apt list --upgradable 2>/dev/null | grep -i security | wc -l)
    
    if [ "$security_updates" -gt 0 ]; then
        echo -e "${YELLOW}⚠ $security_updates actualización(es) de seguridad disponible(s)${NC}"
        echo ""
        apt list --upgradable 2>/dev/null | grep -i security
        
        echo ""
        if confirm_action "¿Instalar actualizaciones de seguridad ahora?"; then
            sudo apt upgrade -y
            echo -e "${GREEN}✓ Actualizaciones instaladas${NC}"
            log_event "SEGURIDAD: Actualizaciones de seguridad instaladas"
        fi
    else
        echo -e "${GREEN}✓ El sistema está actualizado${NC}"
    fi
    
    pause
}

#######################################
# System integrity check
#######################################
integrity_check() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}              VERIFICACIÓN DE INTEGRIDAD DEL SISTEMA                        ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Verificando integridad del sistema" 0.5
    
    echo ""
    echo -e "${WHITE}Verificando paquetes instalados...${NC}"
    sudo dpkg --verify 2>&1 | head -20 || echo -e "${GREEN}✓ No se encontraron problemas${NC}"
    
    echo ""
    echo -e "${WHITE}Verificando archivos críticos del sistema...${NC}"
    
    local critical_files=("/etc/passwd" "/etc/shadow" "/etc/group" "/etc/sudoers")
    for file in "${critical_files[@]}"; do
        if [ -f "$file" ]; then
            echo -e "${GREEN}✓ $file existe${NC}"
        else
            echo -e "${RED}✗ $file NO EXISTE (CRÍTICO)${NC}"
        fi
    done
    
    log_event "SEGURIDAD: Verificación de integridad realizada"
    pause
}
