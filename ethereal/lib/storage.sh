#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Storage Diagnostics Module
# Provides storage and disk diagnostic functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Performs comprehensive storage diagnostics
# Globals:
#   CYAN, YELLOW, MAGENTA, WHITE, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Storage diagnostic information to stdout
#######################################
diagnostico_almacenamiento() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  DIAGNÓSTICO DE ALMACENAMIENTO                            ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Analizando dispositivos de almacenamiento" 0.2
    log_event "DIAGNÓSTICO: Iniciando diagnóstico de almacenamiento"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ USO DE DISCO                                                            │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    df -h | grep -E "Filesystem|^/dev/" | sed 's/^/  /'
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ USO DE INODOS                                                           │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    df -i | grep -E "Filesystem|^/dev/" | sed 's/^/  /'
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ DISPOSITIVOS DE BLOQUES                                                 │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL | sed 's/^/  /'
    
    echo ""
    
    # Estado SMART (si smartctl está disponible)
    if command -v smartctl &> /dev/null; then
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ ESTADO SMART DE DISCOS                                                  │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo ""
        
        for disk in $(lsblk -d -n -o NAME | grep -E "^sd|^nvme"); do
            echo -e "${WHITE}Disco /dev/$disk:${NC}"
            sudo smartctl -H /dev/$disk 2>/dev/null | grep "SMART overall-health" | sed 's/^/  /'
            echo ""
        done
    else
        echo -e "${YELLOW}ℹ smartctl no está instalado. Para diagnóstico SMART: sudo apt install smartmontools${NC}"
    fi
    
    log_event "DIAGNÓSTICO: Diagnóstico de almacenamiento completado"
    pause
}
