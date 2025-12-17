#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - System Maintenance Module
# Provides system maintenance, updates, and cleanup functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# System maintenance menu and operations
# Globals:
#   CYAN, YELLOW, WHITE, GREEN, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Maintenance menu and results to stdout
#######################################
mantenimiento() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                   MANTENIMIENTO DEL SISTEMA                                ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Limpiar APT (paquetes obsoletos y caché)"
        echo -e "${WHITE}  [2]${NC} Actualizar sistema completo"
        echo -e "${WHITE}  [3]${NC} Limpiar cachés del sistema"
        echo -e "${WHITE}  [4]${NC} Buscar y reparar paquetes rotos"
        echo -e "${WHITE}  [5]${NC} Reiniciar servicios esenciales"
        echo -e "${WHITE}  [6]${NC} Mantenimiento completo automático"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion
        
        case $opcion in
            1)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                        LIMPIEZA DE APT                                     ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                loading_animation "Iniciando limpieza de APT" 0.3
                log_event "MANTENIMIENTO: Iniciando limpieza de APT"
                
                echo ""
                echo -e "${WHITE}→ Limpiando paquetes obsoletos...${NC}"
                sudo apt autoremove -y
                
                echo ""
                echo -e "${WHITE}→ Limpiando caché de paquetes...${NC}"
                sudo apt autoclean -y
                sudo apt clean -y
                
                echo ""
                echo -e "${GREEN}✓ Limpieza de APT completada${NC}"
                log_event "MANTENIMIENTO: Limpieza de APT completada"
                pause
                ;;
            2)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                    ACTUALIZAR SISTEMA COMPLETO                             ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                
                if confirm_action "¿Está seguro de actualizar el sistema?"; then
                    loading_animation "Iniciando actualización del sistema" 0.3
                    log_event "MANTENIMIENTO: Iniciando actualización del sistema"
                    
                    echo ""
                    echo -e "${WHITE}→ Actualizando lista de paquetes...${NC}"
                    sudo apt update
                    
                    echo ""
                    echo -e "${WHITE}→ Actualizando paquetes instalados...${NC}"
                    sudo apt upgrade -y
                    
                    echo ""
                    echo -e "${WHITE}→ Actualizando distribución...${NC}"
                    sudo apt dist-upgrade -y
                    
                    echo ""
                    echo -e "${GREEN}✓ Sistema actualizado correctamente${NC}"
                    log_event "MANTENIMIENTO: Sistema actualizado"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            3)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                   LIMPIAR CACHÉS DEL SISTEMA                               ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                loading_animation "Limpiando cachés del sistema" 0.3
                log_event "MANTENIMIENTO: Limpiando cachés del sistema"
                
                echo ""
                echo -e "${WHITE}→ Limpiando caché de thumbnails...${NC}"
                rm -rf ~/.cache/thumbnails/* 2>/dev/null || true
                
                echo -e "${WHITE}→ Limpiando caché temporal...${NC}"
                sudo rm -rf /tmp/* 2>/dev/null || true
                
                echo -e "${WHITE}→ Sincronizando y liberando memoria caché...${NC}"
                sync
                echo 3 | sudo tee /proc/sys/vm/drop_caches > /dev/null
                
                echo ""
                echo -e "${GREEN}✓ Cachés limpiados correctamente${NC}"
                log_event "MANTENIMIENTO: Cachés limpiados"
                pause
                ;;
            4)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                  BUSCAR Y REPARAR PAQUETES ROTOS                          ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                loading_animation "Buscando paquetes rotos" 0.3
                log_event "MANTENIMIENTO: Buscando paquetes rotos"
                
                echo ""
                echo -e "${WHITE}→ Configurando paquetes pendientes...${NC}"
                sudo dpkg --configure -a
                
                echo ""
                echo -e "${WHITE}→ Reparando dependencias rotas...${NC}"
                sudo apt --fix-broken install -y
                
                echo ""
                echo -e "${WHITE}→ Verificando integridad del sistema...${NC}"
                sudo apt check
                
                echo ""
                echo -e "${GREEN}✓ Reparación completada${NC}"
                log_event "MANTENIMIENTO: Reparación de paquetes completada"
                pause
                ;;
            5)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                  REINICIAR SERVICIOS ESENCIALES                           ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                
                if confirm_action "¿Está seguro de reiniciar los servicios?"; then
                    loading_animation "Reiniciando servicios" 0.3
                    log_event "MANTENIMIENTO: Reiniciando servicios esenciales"
                    
                    echo ""
                    
                    if systemctl is-active --quiet NetworkManager; then
                        echo -e "${WHITE}→ Reiniciando NetworkManager...${NC}"
                        sudo systemctl restart NetworkManager
                        echo -e "${GREEN}  ✓ NetworkManager reiniciado${NC}"
                    fi
                    
                    if systemctl is-active --quiet ssh; then
                        echo -e "${WHITE}→ Reiniciando SSH...${NC}"
                        sudo systemctl restart ssh
                        echo -e "${GREEN}  ✓ SSH reiniciado${NC}"
                    fi
                    
                    if systemctl is-active --quiet systemd-resolved; then
                        echo -e "${WHITE}→ Reiniciando systemd-resolved...${NC}"
                        sudo systemctl restart systemd-resolved
                        echo -e "${GREEN}  ✓ systemd-resolved reiniciado${NC}"
                    fi
                    
                    echo ""
                    echo -e "${GREEN}✓ Servicios reiniciados correctamente${NC}"
                    log_event "MANTENIMIENTO: Servicios esenciales reiniciados"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            6)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                MANTENIMIENTO COMPLETO AUTOMÁTICO                          ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -e "${RED}⚠ ADVERTENCIA: Esta operación realizará:${NC}"
                echo -e "  • Actualización completa del sistema"
                echo -e "  • Limpieza de paquetes y cachés"
                echo -e "  • Reparación de dependencias"
                echo -e "  • Limpieza de logs antiguos"
                echo ""
                
                if confirm_action "¿Está seguro de continuar?"; then
                    log_event "MANTENIMIENTO: Iniciando mantenimiento completo automático"
                    
                    echo ""
                    loading_animation "Iniciando mantenimiento automático" 0.5
                    
                    echo ""
                    echo -e "${CYAN}[1/6]${WHITE} Actualizando lista de paquetes...${NC}"
                    sudo apt update
                    
                    echo ""
                    echo -e "${CYAN}[2/6]${WHITE} Actualizando sistema...${NC}"
                    sudo apt upgrade -y
                    
                    echo ""
                    echo -e "${CYAN}[3/6]${WHITE} Reparando dependencias...${NC}"
                    sudo apt --fix-broken install -y
                    
                    echo ""
                    echo -e "${CYAN}[4/6]${WHITE} Limpiando paquetes obsoletos...${NC}"
                    sudo apt autoremove -y
                    sudo apt autoclean -y
                    
                    echo ""
                    echo -e "${CYAN}[5/6]${WHITE} Limpiando cachés...${NC}"
                    sudo apt clean -y
                    sync
                    echo 3 | sudo tee /proc/sys/vm/drop_caches > /dev/null
                    
                    echo ""
                    echo -e "${CYAN}[6/6]${WHITE} Limpiando logs antiguos...${NC}"
                    sudo journalctl --vacuum-time=7d
                    
                    echo ""
                    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════════════╗${NC}"
                    echo -e "${GREEN}║  ✓ MANTENIMIENTO COMPLETO FINALIZADO EXITOSAMENTE                    ║${NC}"
                    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════════════╝${NC}"
                    log_event "MANTENIMIENTO: Mantenimiento completo automático finalizado"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            0)
                log_event "MANTENIMIENTO: Salida del módulo de mantenimiento"
                return
                ;;
            *)
                echo -e "${RED}✗ Opción no válida${NC}"
                sleep 1
                ;;
        esac
    done
}
