#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Network Diagnostics Module
# Provides network diagnostic and connectivity testing functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Performs comprehensive network diagnostics
# Globals:
#   CYAN, YELLOW, MAGENTA, WHITE, GREEN, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Network diagnostic information to stdout
#######################################
diagnostico_red() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      DIAGNÓSTICO DE RED                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Analizando configuración de red" 0.2
    log_event "DIAGNÓSTICO: Iniciando diagnóstico de red"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ INTERFACES DE RED                                                       │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    ip -brief addr show | sed 's/^/  /'
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ DIRECCIONES IP                                                          │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -e "${WHITE}IP Privada:${NC}"
    hostname -I | awk '{print "  "$1}'
    
    echo -e "${WHITE}IP Pública:${NC}"
    public_ip=$(curl -s ifconfig.me 2>/dev/null || echo "No disponible")
    echo "  $public_ip"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ PRUEBA DE CONECTIVIDAD                                                  │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    echo -ne "${WHITE}Probando conexión a Google DNS (8.8.8.8)...${NC} "
    if ping -c 3 8.8.8.8 &> /dev/null; then
        echo -e "${GREEN}✓ Conectado${NC}"
    else
        echo -e "${RED}✗ Sin conexión${NC}"
    fi
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ TABLA ARP (Dispositivos en la red local)                               │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    arp -n | sed 's/^/  /'
    
    echo ""
    
    # Prueba de velocidad (si speedtest-cli está disponible)
    if command -v speedtest-cli &> /dev/null; then
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ PRUEBA DE VELOCIDAD                                                     │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        echo ""
        echo -e "${YELLOW}Ejecutando test de velocidad (esto puede tardar)...${NC}"
        speedtest-cli --simple | sed 's/^/  /'
    else
        echo -e "${YELLOW}ℹ speedtest-cli no está instalado. Para pruebas de velocidad: sudo apt install speedtest-cli${NC}"
    fi
    
    log_event "DIAGNÓSTICO: Diagnóstico de red completado"
    pause
}
