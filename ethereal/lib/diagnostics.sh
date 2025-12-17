#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - System Diagnostics Module
# Provides system hardware and OS diagnostic functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Performs comprehensive system diagnostics
# Globals:
#   CYAN, YELLOW, MAGENTA, WHITE, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   System diagnostic information to stdout
#######################################
diagnostico_sistema() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    DIAGNÓSTICO COMPLETO DEL SISTEMA                       ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Recopilando información del sistema" 0.2
    log_event "DIAGNÓSTICO: Iniciando diagnóstico completo del sistema"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ INFORMACIÓN DE HARDWARE                                                 │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    # CPU
    echo -e "${WHITE}Procesador:${NC}"
    lscpu | grep "Model name" | cut -d':' -f2 | sed 's/^[ \t]*/  /'
    echo -e "${WHITE}Núcleos:${NC} $(nproc) núcleos"
    echo -e "${WHITE}Arquitectura:${NC} $(uname -m)"
    
    echo ""
    
    # RAM
    echo -e "${WHITE}Memoria RAM:${NC}"
    free -h | grep "Mem:" | awk '{print "  Total: "$2" | Usado: "$3" | Disponible: "$7}'
    
    echo ""
    
    # Temperatura (si está disponible)
    if command -v sensors &> /dev/null; then
        echo -e "${WHITE}Temperatura del sistema:${NC}"
        sensors | grep -E "Core|temp" | head -n 5 | sed 's/^/  /'
    else
        echo -e "${YELLOW}  ℹ Sensores de temperatura no disponibles (instalar: lm-sensors)${NC}"
    fi
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ INFORMACIÓN DEL SISTEMA                                                 │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${WHITE}Kernel:${NC} $(uname -r)"
    echo -e "${WHITE}Sistema Operativo:${NC} $(lsb_release -d | cut -f2)"
    echo -e "${WHITE}Hostname:${NC} $(hostname)"
    echo -e "${WHITE}Uptime:${NC} $(uptime -p)"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ ALMACENAMIENTO                                                          │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${WHITE}Uso de disco:${NC}"
    df -h | grep -E "^/dev/" | awk '{print "  "$1" → "$5" usado ("$3"/"$2")"}'
    
    echo ""
    echo -e "${WHITE}Particiones:${NC}"
    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT | grep -E "disk|part" | sed 's/^/  /'
    
    log_event "DIAGNÓSTICO: Diagnóstico de sistema completado"
    pause
}
