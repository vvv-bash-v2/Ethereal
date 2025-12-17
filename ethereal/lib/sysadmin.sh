#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Sysadmin Operations Module
# Provides system administration functions (hostname, timezone, firewall, services)
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Sysadmin operations menu
# Globals:
#   CYAN, YELLOW, WHITE, GREEN, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Sysadmin menu and results to stdout
#######################################
operaciones_sysadmin() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                        OPERACIONES DE SYSADMIN                             ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Cambiar hostname"
        echo -e "${WHITE}  [2]${NC} Cambiar zona horaria"
        echo -e "${WHITE}  [3]${NC} Firewall (ufw) - estado/enable/disable"
        echo -e "${WHITE}  [4]${NC} Habilitar/Deshabilitar servicio (systemctl)"
        echo -e "${WHITE}  [5]${NC} Ver últimos logs del sistema (journalctl)"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1)
                show_header
                echo -e "${YELLOW}Cambiar hostname${NC}"
                echo -ne "Nuevo hostname: ${NC}"
                read -r newhost
                
                # Validate hostname
                if ! validate_hostname "$newhost"; then
                    pause
                    continue
                fi
                
                if confirm_action "¿Aplicar cambio de hostname a '$newhost'?"; then
                    sudo hostnamectl set-hostname "$newhost" && echo -e "${GREEN}✓ Hostname cambiado a $newhost${NC}" || echo -e "${RED}✗ Error cambiando hostname${NC}"
                    log_event "SYSADMIN: Hostname cambiado a $newhost"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            2)
                show_header
                echo -e "${YELLOW}Cambiar zona horaria${NC}"
                echo -ne "Zona horaria (ej: Europe/Madrid): ${NC}"
                read -r tz
                
                # Validate timezone
                if ! validate_timezone "$tz"; then
                    pause
                    continue
                fi
                
                if confirm_action "¿Aplicar zona horaria '$tz'?"; then
                    sudo timedatectl set-timezone "$tz" && echo -e "${GREEN}✓ Zona horaria cambiada a $tz${NC}" || echo -e "${RED}✗ Error cambiando zona horaria${NC}"
                    log_event "SYSADMIN: Zona horaria cambiada a $tz"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            3)
                show_header
                echo -e "${YELLOW}Firewall (ufw) - estado / enable / disable${NC}"
                if ! command -v ufw &>/dev/null; then
                    echo -e "${YELLOW}ℹ 'ufw' no está instalado. Para instalar: sudo apt install ufw${NC}"
                    pause
                    continue
                fi
                echo -e "${WHITE}  [1] Estado${NC}  [2] Habilitar${NC}  [3] Deshabilitar${NC}"
                echo -ne "Opción: ${NC}"
                read -r opt
                case $opt in
                    1) sudo ufw status verbose;;
                    2) sudo ufw enable; echo -e "${GREEN}✓ UFW habilitado${NC}"; log_event "SYSADMIN: UFW habilitado";;
                    3) sudo ufw disable; echo -e "${GREEN}✓ UFW deshabilitado${NC}"; log_event "SYSADMIN: UFW deshabilitado";;
                    *) echo -e "${RED}✗ Opción no válida${NC}";;
                esac
                pause
                ;;
            4)
                show_header
                echo -e "${YELLOW}Habilitar/Deshabilitar servicio (systemctl)${NC}"
                echo -ne "Nombre del servicio (ej: ssh): ${NC}"
                read -r svc
                
                # Validate service name
                if ! validate_service_name "$svc"; then
                    pause
                    continue
                fi
                
                echo -e "${WHITE}  [1] Status${NC}  [2] Start${NC}  [3] Stop${NC}  [4] Restart${NC}"
                echo -ne "Opción: ${NC}"
                read -r act
                case $act in
                    1) sudo systemctl status "$svc" --no-pager;;
                    2) sudo systemctl start "$svc" && echo -e "${GREEN}✓ Servicio iniciado${NC}"; log_event "SYSADMIN: servicio $svc iniciado";;
                    3) sudo systemctl stop "$svc" && echo -e "${GREEN}✓ Servicio detenido${NC}"; log_event "SYSADMIN: servicio $svc detenido";;
                    4) sudo systemctl restart "$svc" && echo -e "${GREEN}✓ Servicio reiniciado${NC}"; log_event "SYSADMIN: servicio $svc reiniciado";;
                    *) echo -e "${RED}✗ Opción no válida${NC}";;
                esac
                pause
                ;;
            5)
                show_header
                echo -e "${YELLOW}Ver últimos logs del sistema (journalctl)${NC}"
                echo -ne "Líneas a mostrar [50]: ${NC}"
                read -r lines
                lines=${lines:-50}
                
                # Validate numeric input
                if ! [[ "$lines" =~ ^[0-9]+$ ]]; then
                    echo -e "${RED}✗ Debe ser un número${NC}"
                    pause
                    continue
                fi
                
                sudo journalctl -n "$lines" --no-pager
                log_event "SYSADMIN: Consulta de últimos $lines logs" 
                pause
                ;;
            0)
                log_event "SYSADMIN: Salida del módulo"
                return
                ;;
            *)
                echo -e "${RED}✗ Opción no válida${NC}"
                sleep 1
                ;;
        esac
    done
}
