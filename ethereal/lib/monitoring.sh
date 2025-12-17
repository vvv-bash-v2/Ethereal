#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Monitoring Tools Module
# Provides access to system monitoring tools
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Monitoring tools menu
# Globals:
#   CYAN, YELLOW, WHITE, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Monitoring tools menu to stdout
#######################################
herramientas_monitoreo() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  HERRAMIENTAS DE MONITOREO                                 ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${WHITE}  [1]${NC} htop - Monitor de procesos interactivo"
    echo -e "${WHITE}  [2]${NC} btop - Monitor de recursos avanzado"
    echo -e "${WHITE}  [3]${NC} neofetch - Información del sistema"
    echo -e "${WHITE}  [0]${NC} Volver al menú principal"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opcion
    
    case $opcion in
        1)
            if command -v htop &> /dev/null; then
                log_event "MONITOREO: Ejecutando htop"
                clear
                htop
            else
                echo ""
                echo -e "${YELLOW}ℹ htop no está instalado${NC}"
                echo -e "${WHITE}Para instalar: ${CYAN}sudo apt install htop${NC}"
                pause
            fi
            ;;
        2)
            if command -v btop &> /dev/null; then
                log_event "MONITOREO: Ejecutando btop"
                clear
                btop
            else
                echo ""
                echo -e "${YELLOW}ℹ btop no está instalado${NC}"
                echo -e "${WHITE}Para instalar: ${CYAN}sudo apt install btop${NC}"
                pause
            fi
            ;;
        3)
            if command -v neofetch &> /dev/null; then
                log_event "MONITOREO: Ejecutando neofetch"
                echo ""
                neofetch
                pause
            else
                echo ""
                echo -e "${YELLOW}ℹ neofetch no está instalado${NC}"
                echo -e "${WHITE}Para instalar: ${CYAN}sudo apt install neofetch${NC}"
                pause
            fi
            ;;
        0)
            log_event "MONITOREO: Salida del módulo de monitoreo"
            return
            ;;
        *)
            echo -e "${RED}✗ Opción no válida${NC}"
            sleep 1
            ;;
    esac
}
