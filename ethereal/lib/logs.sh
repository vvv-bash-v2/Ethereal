#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Log Analysis Module
# Provides comprehensive log viewing, analysis, and monitoring
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Log analysis operations menu
#######################################
logs_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                    ANÁLISIS DE LOGS                                        ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Ver logs del sistema (journalctl)"
        echo -e "${WHITE}  [2]${NC} Analizar logs de autenticación"
        echo -e "${WHITE}  [3]${NC} Analizar logs de Apache/Nginx"
        echo -e "${WHITE}  [4]${NC} Buscar en logs"
        echo -e "${WHITE}  [5]${NC} Ver logs en tiempo real"
        echo -e "${WHITE}  [6]${NC} Analizar errores críticos"
        echo -e "${WHITE}  [7]${NC} Estadísticas de logs"
        echo -e "${WHITE}  [8]${NC} Limpiar logs antiguos"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) view_system_logs ;;
            2) analyze_auth_logs ;;
            3) analyze_web_logs ;;
            4) search_logs ;;
            5) realtime_logs ;;
            6) analyze_critical_errors ;;
            7) log_statistics ;;
            8) cleanup_old_logs ;;
            0)
                log_event "LOGS: Salida del módulo de logs"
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
# View system logs
#######################################
view_system_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      LOGS DEL SISTEMA                                      ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Últimos 50 logs"
    echo -e "${WHITE}  [2]${NC} Logs de hoy"
    echo -e "${WHITE}  [3]${NC} Logs desde el último boot"
    echo -e "${WHITE}  [4]${NC} Logs de un servicio específico"
    echo -e "${WHITE}  [5]${NC} Logs con prioridad error o superior"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            sudo journalctl -n 50 --no-pager
            ;;
        2)
            sudo journalctl --since today --no-pager
            ;;
        3)
            sudo journalctl -b --no-pager
            ;;
        4)
            echo -ne "${WHITE}Nombre del servicio: ${NC}"
            read -r service
            sudo journalctl -u "$service" --no-pager
            ;;
        5)
            sudo journalctl -p err --no-pager
            ;;
        0) return ;;
    esac
    
    log_event "LOGS: Logs del sistema consultados"
    pause
}

#######################################
# Analyze authentication logs
#######################################
analyze_auth_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  ANÁLISIS DE LOGS DE AUTENTICACIÓN                        ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ INTENTOS FALLIDOS DE LOGIN                                             │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local failed_logins=$(sudo grep "Failed password" /var/log/auth.log 2>/dev/null | wc -l)
    echo -e "${WHITE}Total de intentos fallidos: ${RED}$failed_logins${NC}"
    echo ""
    echo -e "${WHITE}Últimos 10 intentos fallidos:${NC}"
    sudo grep "Failed password" /var/log/auth.log 2>/dev/null | tail -10 || echo -e "${YELLOW}  No disponible${NC}"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ IPS CON MÁS INTENTOS FALLIDOS                                          │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    sudo grep "Failed password" /var/log/auth.log 2>/dev/null | grep -oP '(?<=from )\d+\.\d+\.\d+\.\d+' | sort | uniq -c | sort -rn | head -10 || echo -e "${YELLOW}  No disponible${NC}"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ LOGINS EXITOSOS                                                         │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    sudo grep "Accepted" /var/log/auth.log 2>/dev/null | tail -10 || echo -e "${YELLOW}  No disponible${NC}"
    
    log_event "LOGS: Análisis de autenticación realizado"
    pause
}

#######################################
# Analyze web server logs
#######################################
analyze_web_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  ANÁLISIS DE LOGS WEB                                     ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Apache access log"
    echo -e "${WHITE}  [2]${NC} Apache error log"
    echo -e "${WHITE}  [3]${NC} Nginx access log"
    echo -e "${WHITE}  [4]${NC} Nginx error log"
    echo -e "${WHITE}  [5]${NC} Top 10 IPs visitantes"
    echo -e "${WHITE}  [6]${NC} Top 10 páginas más visitadas"
    echo -e "${WHITE}  [7]${NC} Códigos de error HTTP"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            sudo tail -50 /var/log/apache2/access.log 2>/dev/null || echo -e "${YELLOW}Log no disponible${NC}"
            ;;
        2)
            sudo tail -50 /var/log/apache2/error.log 2>/dev/null || echo -e "${YELLOW}Log no disponible${NC}"
            ;;
        3)
            sudo tail -50 /var/log/nginx/access.log 2>/dev/null || echo -e "${YELLOW}Log no disponible${NC}"
            ;;
        4)
            sudo tail -50 /var/log/nginx/error.log 2>/dev/null || echo -e "${YELLOW}Log no disponible${NC}"
            ;;
        5)
            echo -e "${WHITE}Top 10 IPs visitantes:${NC}"
            sudo awk '{print $1}' /var/log/apache2/access.log /var/log/nginx/access.log 2>/dev/null | sort | uniq -c | sort -rn | head -10 || echo -e "${YELLOW}No disponible${NC}"
            ;;
        6)
            echo -e "${WHITE}Top 10 páginas más visitadas:${NC}"
            sudo awk '{print $7}' /var/log/apache2/access.log /var/log/nginx/access.log 2>/dev/null | sort | uniq -c | sort -rn | head -10 || echo -e "${YELLOW}No disponible${NC}"
            ;;
        7)
            echo -e "${WHITE}Códigos de error HTTP (4xx, 5xx):${NC}"
            sudo awk '{print $9}' /var/log/apache2/access.log /var/log/nginx/access.log 2>/dev/null | grep -E "^[45]" | sort | uniq -c | sort -rn || echo -e "${YELLOW}No disponible${NC}"
            ;;
        0) return ;;
    esac
    
    log_event "LOGS: Análisis de logs web realizado"
    pause
}

#######################################
# Search in logs
#######################################
search_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      BUSCAR EN LOGS                                        ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -ne "${WHITE}Término a buscar: ${NC}"
    read -r search_term
    
    echo -ne "${WHITE}Archivo de log [/var/log/syslog]: ${NC}"
    read -r log_file
    log_file=${log_file:-/var/log/syslog}
    
    if [ ! -f "$log_file" ]; then
        echo -e "${RED}✗ Archivo no encontrado${NC}"
        pause
        return
    fi
    
    echo ""
    echo -e "${WHITE}Resultados de búsqueda para '$search_term':${NC}"
    echo ""
    
    sudo grep -i "$search_term" "$log_file" | tail -50
    
    local count=$(sudo grep -i "$search_term" "$log_file" | wc -l)
    echo ""
    echo -e "${GREEN}Total de coincidencias: $count${NC}"
    
    log_event "LOGS: Búsqueda en logs - $search_term"
    pause
}

#######################################
# Real-time log viewing
#######################################
realtime_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    LOGS EN TIEMPO REAL                                     ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Todos los logs del sistema"
    echo -e "${WHITE}  [2]${NC} Logs de autenticación"
    echo -e "${WHITE}  [3]${NC} Logs de un servicio específico"
    echo -e "${WHITE}  [4]${NC} Archivo de log personalizado"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo -e "${YELLOW}Presione Ctrl+C para salir${NC}"
            sleep 2
            sudo journalctl -f
            ;;
        2)
            echo -e "${YELLOW}Presione Ctrl+C para salir${NC}"
            sleep 2
            sudo tail -f /var/log/auth.log
            ;;
        3)
            echo -ne "${WHITE}Nombre del servicio: ${NC}"
            read -r service
            echo -e "${YELLOW}Presione Ctrl+C para salir${NC}"
            sleep 2
            sudo journalctl -u "$service" -f
            ;;
        4)
            echo -ne "${WHITE}Ruta del archivo de log: ${NC}"
            read -r log_file
            if [ -f "$log_file" ]; then
                echo -e "${YELLOW}Presione Ctrl+C para salir${NC}"
                sleep 2
                sudo tail -f "$log_file"
            else
                echo -e "${RED}✗ Archivo no encontrado${NC}"
            fi
            ;;
        0) return ;;
    esac
    
    log_event "LOGS: Visualización en tiempo real"
    pause
}

#######################################
# Analyze critical errors
#######################################
analyze_critical_errors() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  ANÁLISIS DE ERRORES CRÍTICOS                             ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Analizando errores críticos" 0.5
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ ERRORES CRÍTICOS (journalctl)                                          │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    sudo journalctl -p crit --since "24 hours ago" --no-pager | tail -20
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ ERRORES DE KERNEL                                                       │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    sudo dmesg -l err,crit,alert,emerg | tail -20 || echo -e "${YELLOW}  No disponible${NC}"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ SERVICIOS FALLIDOS                                                      │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    systemctl --failed --no-pager
    
    log_event "LOGS: Análisis de errores críticos"
    pause
}

#######################################
# Log statistics
#######################################
log_statistics() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    ESTADÍSTICAS DE LOGS                                   ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Calculando estadísticas" 0.3
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ TAMAÑO DE LOGS                                                          │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    du -sh /var/log/* 2>/dev/null | sort -rh | head -10
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ ESPACIO TOTAL USADO POR LOGS                                            │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local total_size=$(du -sh /var/log 2>/dev/null | awk '{print $1}')
    echo -e "  ${WHITE}Total: ${GREEN}$total_size${NC}"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ LOGS POR PRIORIDAD (últimas 24h)                                       │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -e "  ${RED}Critical:${NC} $(sudo journalctl -p crit --since "24 hours ago" --no-pager | wc -l)"
    echo -e "  ${YELLOW}Error:${NC} $(sudo journalctl -p err --since "24 hours ago" --no-pager | wc -l)"
    echo -e "  ${WHITE}Warning:${NC} $(sudo journalctl -p warning --since "24 hours ago" --no-pager | wc -l)"
    echo -e "  ${GREEN}Info:${NC} $(sudo journalctl -p info --since "24 hours ago" --no-pager | wc -l)"
    
    log_event "LOGS: Estadísticas de logs consultadas"
    pause
}

#######################################
# Cleanup old logs
#######################################
cleanup_old_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    LIMPIAR LOGS ANTIGUOS                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Limpiar logs de journalctl (mantener últimos 7 días)"
    echo -e "${WHITE}  [2]${NC} Limpiar logs de journalctl (mantener últimos 30 días)"
    echo -e "${WHITE}  [3]${NC} Limpiar logs rotados (.gz, .1, etc.)"
    echo -e "${WHITE}  [4]${NC} Vaciar logs específicos"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            if confirm_action "¿Limpiar logs de journalctl (mantener 7 días)?"; then
                sudo journalctl --vacuum-time=7d
                echo -e "${GREEN}✓ Logs limpiados${NC}"
                log_event "LOGS: Journalctl limpiado (7 días)"
            fi
            ;;
        2)
            if confirm_action "¿Limpiar logs de journalctl (mantener 30 días)?"; then
                sudo journalctl --vacuum-time=30d
                echo -e "${GREEN}✓ Logs limpiados${NC}"
                log_event "LOGS: Journalctl limpiado (30 días)"
            fi
            ;;
        3)
            if confirm_action "¿Eliminar logs rotados antiguos?"; then
                sudo find /var/log -type f \( -name "*.gz" -o -name "*.1" -o -name "*.old" \) -mtime +30 -delete
                echo -e "${GREEN}✓ Logs rotados eliminados${NC}"
                log_event "LOGS: Logs rotados eliminados"
            fi
            ;;
        4)
            echo -ne "${WHITE}Ruta del archivo de log a vaciar: ${NC}"
            read -r log_file
            
            if [ -f "$log_file" ]; then
                if confirm_action "¿Vaciar $log_file?"; then
                    sudo truncate -s 0 "$log_file"
                    echo -e "${GREEN}✓ Log vaciado${NC}"
                    log_event "LOGS: Log $log_file vaciado"
                fi
            else
                echo -e "${RED}✗ Archivo no encontrado${NC}"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}
