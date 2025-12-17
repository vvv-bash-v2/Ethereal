#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Authentication Module
# Handles user authentication and sudo verification
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Authenticates user with sudo
# Globals:
#   CYAN, YELLOW, GREEN, RED, NC (colors)
#   MAX_AUTH_ATTEMPTS - Maximum authentication attempts
# Arguments:
#   None
# Returns:
#   0 on success, exits on failure
# Outputs:
#   Authentication prompts and status to stdout
#######################################
authenticate() {
    local attempts=0
    
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    AUTENTICACIÓN REQUERIDA                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    while [ $attempts -lt "$MAX_AUTH_ATTEMPTS" ]; do
        echo -ne "${CYAN}» Ingrese la contraseña del sistema: ${NC}"
        
        if sudo -v -p ""; then
            echo ""
            loading_animation "Verificando credenciales" 0.3
            echo -e "${GREEN}✓ Autenticación exitosa${NC}"
            log_event "AUTENTICACIÓN: Usuario autenticado correctamente"
            sleep 1
            return 0
        else
            attempts=$((attempts + 1))
            remaining=$((MAX_AUTH_ATTEMPTS - attempts))
            log_event "AUTENTICACIÓN: Intento fallido ($attempts/$MAX_AUTH_ATTEMPTS)"
            
            if [ $remaining -gt 0 ]; then
                echo -e "${RED}✗ Contraseña incorrecta. Intentos restantes: $remaining${NC}"
                echo ""
            fi
        fi
    done
    
    echo ""
    echo -e "${RED}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  ✗ ACCESO DENEGADO: Número máximo de intentos alcanzado                  ║${NC}"
    echo -e "${RED}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    log_event "AUTENTICACIÓN: Acceso denegado - Intentos máximos alcanzados"
    sleep 2
    exit 1
}
