#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - UI Module
# Handles user interface components and menus
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Displays the main menu
# Globals:
#   CYAN, YELLOW, WHITE, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on normal exit, exits on quit
# Outputs:
#   Menu to stdout
#######################################
# Main menu
#######################################
menu_principal() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                          MENÚ PRINCIPAL                                    ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ DIAGNÓSTICO Y MONITOREO                                                 │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo -e "${WHITE}  [1]${NC} Diagnóstico del sistema"
        echo -e "${WHITE}  [2]${NC} Herramientas de monitoreo"
        echo -e "${WHITE}  [3]${NC} Rendimiento y optimización ${GREEN}[NUEVO]${NC}"
        echo -e "${WHITE}  [4]${NC} Análisis de logs ${GREEN}[NUEVO]${NC}"
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ SEGURIDAD                                                               │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo -e "${WHITE}  [5]${NC} Seguridad y hardening ${GREEN}[NUEVO]${NC}"
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ ADMINISTRACIÓN                                                          │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo -e "${WHITE}  [6]${NC} Gestión de usuarios"
        echo -e "${WHITE}  [7]${NC} Mantenimiento del sistema"
        echo -e "${WHITE}  [8]${NC} Operaciones de sysadmin"
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ BACKUP Y CONTENEDORES                                                   │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo -e "${WHITE}  [9]${NC} Backup y restauración ${GREEN}[NUEVO]${NC}"
        echo -e "${WHITE} [10]${NC} Docker y contenedores ${GREEN}[NUEVO]${NC}"
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ AUTOMATIZACIÓN Y DATOS                                                  │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo -e "${WHITE} [11]${NC} Automatización y programación ${GREEN}[NUEVO]${NC}"
        echo -e "${WHITE} [12]${NC} Gestión de bases de datos ${GREEN}[NUEVO]${NC}"
        echo -e "${WHITE} [13]${NC} Dominio (Realm) y almacenamiento compartido"
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ REPORTES                                                                │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo -e "${WHITE} [14]${NC} Generación de reportes ${GREEN}[NUEVO]${NC}"
        echo ""
        echo -e "${WHITE}  [0]${NC} Salir"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) diagnostico_sistema ;;
            2) herramientas_monitoreo ;;
            3) performance_menu ;;
            4) logs_menu ;;
            5) security_menu ;;
            6) gestion_usuarios ;;
            7) mantenimiento ;;
            8) operaciones_sysadmin ;;
            9) backup_menu ;;
            10) docker_menu ;;
            11) automation_menu ;;
            12) database_menu ;;
            13) dominio_y_compartido ;;
            14) reporting_menu ;;
            0)
                clear_screen
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                         CERRANDO ETHEREAL                                  ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                loading_animation "Finalizando sesión" 0.4
                echo ""
                echo -e "${MAGENTA}  Gracias por utilizar Ethereal Linux Support${NC}"
                echo -e "${CYAN}  Sistema de administración v1.0.0${NC}"
                echo ""
                log_event "SISTEMA: Cierre normal del programa"
                exit 0
                ;;
            *)
                echo ""
                echo -e "${RED}✗ Opción no válida. Por favor, seleccione una opción del 0 al 8${NC}"
                sleep 2
                ;;
        esac
    done
}
