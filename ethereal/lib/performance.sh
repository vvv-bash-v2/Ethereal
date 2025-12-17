#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Performance Monitoring and Optimization Module
# Provides real-time monitoring, bottleneck analysis, and system optimization
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Performance operations menu
#######################################
performance_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}              RENDIMIENTO Y OPTIMIZACIÓN                                    ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Monitor en tiempo real (CPU/RAM/Disco/Red)"
        echo -e "${WHITE}  [2]${NC} Análisis de procesos (top consumers)"
        echo -e "${WHITE}  [3]${NC} Test de rendimiento de disco"
        echo -e "${WHITE}  [4]${NC} Análisis de red y ancho de banda"
        echo -e "${WHITE}  [5]${NC} Identificar cuellos de botella"
        echo -e "${WHITE}  [6]${NC} Optimización de parámetros del kernel"
        echo -e "${WHITE}  [7]${NC} Gestión de SWAP"
        echo -e "${WHITE}  [8]${NC} Reporte de rendimiento completo"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) realtime_monitor ;;
            2) process_analysis ;;
            3) disk_performance_test ;;
            4) network_bandwidth ;;
            5) bottleneck_analysis ;;
            6) kernel_tuning ;;
            7) swap_management ;;
            8) performance_report ;;
            0)
                log_event "RENDIMIENTO: Salida del módulo de rendimiento"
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
# Real-time system monitor
#######################################
realtime_monitor() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    MONITOR EN TIEMPO REAL                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Mostrando estadísticas en tiempo real (Ctrl+C para salir)...${NC}"
    echo ""
    
    # Display system stats every 2 seconds
    while true; do
        clear
        show_header
        
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ CPU                                                                     │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print "  Uso: " 100 - $1"%"}'
        
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ MEMORIA                                                                 │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        free -h | grep Mem | awk '{print "  Total: "$2" | Usado: "$3" ("$3/$2*100"%) | Libre: "$4}'
        
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ DISCO                                                                   │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        df -h / | tail -1 | awk '{print "  /: "$3"/"$2" ("$5" usado)"}'
        
        echo ""
        echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
        echo -e "${MAGENTA}│ PROCESOS TOP 5                                                          │${NC}"
        echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
        ps aux --sort=-%cpu | head -6 | tail -5 | awk '{printf "  %-10s %5s%% %5s%% %s\n", $1, $3, $4, $11}'
        
        echo ""
        echo -e "${YELLOW}Presione Ctrl+C para salir${NC}"
        
        sleep 2
    done
}

#######################################
# Process analysis
#######################################
process_analysis() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      ANÁLISIS DE PROCESOS                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ TOP 10 PROCESOS POR USO DE CPU                                         │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    ps aux --sort=-%cpu | head -11 | tail -10 | awk '{printf "  %-10s %5s%% %5s%% %s\n", $1, $3, $4, $11}'
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ TOP 10 PROCESOS POR USO DE MEMORIA                                     │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    ps aux --sort=-%mem | head -11 | tail -10 | awk '{printf "  %-10s %5s%% %5s%% %s\n", $1, $3, $4, $11}'
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ PROCESOS ZOMBIE                                                         │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    local zombies=$(ps aux | awk '{if($8=="Z") print $0}' | wc -l)
    if [ "$zombies" -gt 0 ]; then
        echo -e "${RED}  ✗ $zombies proceso(s) zombie encontrado(s)${NC}"
        ps aux | awk '{if($8=="Z") print "    "$2" "$11}'
    else
        echo -e "${GREEN}  ✓ No hay procesos zombie${NC}"
    fi
    
    echo ""
    echo -e "${WHITE}Total de procesos: $(ps aux | wc -l)${NC}"
    
    log_event "RENDIMIENTO: Análisis de procesos realizado"
    pause
}

#######################################
# Disk performance test
#######################################
disk_performance_test() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  TEST DE RENDIMIENTO DE DISCO                             ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${YELLOW}⚠ Este test escribirá datos temporales en disco${NC}"
    if ! confirm_action "¿Continuar con el test de rendimiento?"; then
        return
    fi
    
    local test_file="/tmp/ethereal_disk_test.tmp"
    
    echo ""
    echo -e "${WHITE}Test de escritura (1GB)...${NC}"
    local write_speed=$(dd if=/dev/zero of="$test_file" bs=1M count=1024 2>&1 | grep -o '[0-9.]* MB/s' || echo "N/A")
    echo -e "  Velocidad de escritura: ${GREEN}$write_speed${NC}"
    
    echo ""
    echo -e "${WHITE}Test de lectura (1GB)...${NC}"
    sync && echo 3 | sudo tee /proc/sys/vm/drop_caches > /dev/null
    local read_speed=$(dd if="$test_file" of=/dev/null bs=1M 2>&1 | grep -o '[0-9.]* MB/s' || echo "N/A")
    echo -e "  Velocidad de lectura: ${GREEN}$read_speed${NC}"
    
    rm -f "$test_file"
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ INFORMACIÓN DE DISCOS                                                   │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,FSTYPE,MODEL | grep -E "disk|part"
    
    log_event "RENDIMIENTO: Test de disco completado - Write: $write_speed, Read: $read_speed"
    pause
}

#######################################
# Network bandwidth analysis
#######################################
network_bandwidth() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  ANÁLISIS DE ANCHO DE BANDA                               ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Interfaces de red y estadísticas:${NC}"
    echo ""
    
    for iface in $(ls /sys/class/net/ | grep -v lo); do
        if [ -d "/sys/class/net/$iface" ]; then
            local rx_bytes=$(cat /sys/class/net/$iface/statistics/rx_bytes 2>/dev/null || echo 0)
            local tx_bytes=$(cat /sys/class/net/$iface/statistics/tx_bytes 2>/dev/null || echo 0)
            local rx_mb=$((rx_bytes / 1024 / 1024))
            local tx_mb=$((tx_bytes / 1024 / 1024))
            
            echo -e "${MAGENTA}$iface:${NC}"
            echo -e "  Recibido: ${GREEN}${rx_mb} MB${NC}"
            echo -e "  Enviado: ${GREEN}${tx_mb} MB${NC}"
            echo ""
        fi
    done
    
    echo -e "${WHITE}Conexiones activas:${NC}"
    ss -s
    
    log_event "RENDIMIENTO: Análisis de red realizado"
    pause
}

#######################################
# Bottleneck analysis
#######################################
bottleneck_analysis() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}              IDENTIFICACIÓN DE CUELLOS DE BOTELLA                          ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Analizando sistema" 0.5
    
    local issues=0
    
    # CPU Analysis
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ CPU                                                                     │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
    if (( $(echo "$cpu_usage > 80" | bc -l) )); then
        echo -e "${RED}✗ Uso de CPU alto: ${cpu_usage}%${NC}"
        ((issues++))
    else
        echo -e "${GREEN}✓ Uso de CPU normal: ${cpu_usage}%${NC}"
    fi
    
    # Memory Analysis
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ MEMORIA                                                                 │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local mem_usage=$(free | grep Mem | awk '{print ($3/$2) * 100.0}')
    if (( $(echo "$mem_usage > 90" | bc -l) )); then
        echo -e "${RED}✗ Uso de memoria alto: ${mem_usage}%${NC}"
        ((issues++))
    else
        echo -e "${GREEN}✓ Uso de memoria normal: ${mem_usage}%${NC}"
    fi
    
    # Disk I/O
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ DISCO                                                                   │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local disk_usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
    if [ "$disk_usage" -gt 90 ]; then
        echo -e "${RED}✗ Uso de disco alto: ${disk_usage}%${NC}"
        ((issues++))
    else
        echo -e "${GREEN}✓ Uso de disco normal: ${disk_usage}%${NC}"
    fi
    
    # Load Average
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ CARGA DEL SISTEMA                                                       │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    local load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
    local cores=$(nproc)
    echo -e "  Load average: $load (Cores: $cores)"
    
    if (( $(echo "$load > $cores" | bc -l) )); then
        echo -e "${YELLOW}⚠ Carga del sistema por encima del número de cores${NC}"
    else
        echo -e "${GREEN}✓ Carga del sistema normal${NC}"
    fi
    
    # Summary
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ RESUMEN                                                                 │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    if [ $issues -eq 0 ]; then
        echo -e "${GREEN}✓ No se detectaron cuellos de botella significativos${NC}"
    else
        echo -e "${RED}✗ Se detectaron $issues posible(s) cuello(s) de botella${NC}"
        echo -e "${YELLOW}  Revise los detalles arriba para optimizar el sistema${NC}"
    fi
    
    log_event "RENDIMIENTO: Análisis de cuellos de botella - $issues problemas"
    pause
}

#######################################
# Kernel parameter tuning
#######################################
kernel_tuning() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}              OPTIMIZACIÓN DE PARÁMETROS DEL KERNEL                         ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Ver parámetros actuales"
    echo -e "${WHITE}  [2]${NC} Optimizar para servidor web"
    echo -e "${WHITE}  [3]${NC} Optimizar para base de datos"
    echo -e "${WHITE}  [4]${NC} Optimizar swappiness"
    echo -e "${WHITE}  [5]${NC} Restaurar valores por defecto"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            echo -e "${WHITE}Parámetros clave del kernel:${NC}"
            echo -e "  vm.swappiness = $(sysctl vm.swappiness | awk '{print $3}')"
            echo -e "  net.core.somaxconn = $(sysctl net.core.somaxconn | awk '{print $3}')"
            echo -e "  fs.file-max = $(sysctl fs.file-max | awk '{print $3}')"
            ;;
        2)
            if confirm_action "¿Aplicar optimizaciones para servidor web?"; then
                sudo sysctl -w net.core.somaxconn=65535
                sudo sysctl -w net.ipv4.tcp_max_syn_backlog=8192
                sudo sysctl -w net.ipv4.ip_local_port_range="1024 65535"
                echo -e "${GREEN}✓ Optimizaciones aplicadas${NC}"
                log_event "RENDIMIENTO: Kernel optimizado para servidor web"
            fi
            ;;
        3)
            if confirm_action "¿Aplicar optimizaciones para base de datos?"; then
                sudo sysctl -w vm.swappiness=10
                sudo sysctl -w vm.dirty_ratio=15
                sudo sysctl -w vm.dirty_background_ratio=5
                echo -e "${GREEN}✓ Optimizaciones aplicadas${NC}"
                log_event "RENDIMIENTO: Kernel optimizado para base de datos"
            fi
            ;;
        4)
            echo -ne "${WHITE}Valor de swappiness (0-100) [10]: ${NC}"
            read -r swap
            swap=${swap:-10}
            if [[ "$swap" =~ ^[0-9]+$ ]] && [ "$swap" -ge 0 ] && [ "$swap" -le 100 ]; then
                sudo sysctl -w vm.swappiness=$swap
                echo -e "${GREEN}✓ Swappiness configurado a $swap${NC}"
                log_event "RENDIMIENTO: Swappiness configurado a $swap"
            fi
            ;;
        5)
            if confirm_action "¿Restaurar valores por defecto?"; then
                sudo sysctl -w vm.swappiness=60
                echo -e "${GREEN}✓ Valores restaurados${NC}"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# SWAP management
#######################################
swap_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      GESTIÓN DE SWAP                                       ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Estado actual de SWAP:${NC}"
    free -h | grep Swap
    swapon --show
    
    echo ""
    echo -e "${WHITE}  [1]${NC} Crear archivo SWAP"
    echo -e "${WHITE}  [2]${NC} Eliminar SWAP"
    echo -e "${WHITE}  [3]${NC} Limpiar caché de SWAP"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo -ne "${WHITE}Tamaño en GB [2]: ${NC}"
            read -r size
            size=${size:-2}
            
            if confirm_action "¿Crear archivo SWAP de ${size}GB?"; then
                sudo fallocate -l ${size}G /swapfile
                sudo chmod 600 /swapfile
                sudo mkswap /swapfile
                sudo swapon /swapfile
                echo "/swapfile none swap sw 0 0" | sudo tee -a /etc/fstab
                echo -e "${GREEN}✓ SWAP creado y activado${NC}"
                log_event "RENDIMIENTO: SWAP de ${size}GB creado"
            fi
            ;;
        2)
            if confirm_action "¿Eliminar archivo SWAP?"; then
                sudo swapoff /swapfile
                sudo rm /swapfile
                sudo sed -i '/swapfile/d' /etc/fstab
                echo -e "${GREEN}✓ SWAP eliminado${NC}"
                log_event "RENDIMIENTO: SWAP eliminado"
            fi
            ;;
        3)
            if confirm_action "¿Limpiar caché de SWAP?"; then
                sudo swapoff -a && sudo swapon -a
                echo -e "${GREEN}✓ Caché de SWAP limpiado${NC}"
                log_event "RENDIMIENTO: Caché de SWAP limpiado"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Performance report
#######################################
performance_report() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  REPORTE DE RENDIMIENTO COMPLETO                          ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    loading_animation "Generando reporte" 0.5
    
    local report_file="/tmp/ethereal_performance_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "═══════════════════════════════════════════════════════════════"
        echo "ETHEREAL - REPORTE DE RENDIMIENTO"
        echo "Generado: $(date)"
        echo "═══════════════════════════════════════════════════════════════"
        echo ""
        
        echo "SISTEMA"
        echo "-------"
        uname -a
        uptime
        echo ""
        
        echo "CPU"
        echo "---"
        lscpu | grep -E "Model name|CPU\(s\)|Thread"
        echo ""
        
        echo "MEMORIA"
        echo "-------"
        free -h
        echo ""
        
        echo "DISCO"
        echo "-----"
        df -h
        echo ""
        
        echo "PROCESOS TOP 10 (CPU)"
        echo "--------------------"
        ps aux --sort=-%cpu | head -11
        echo ""
        
        echo "PROCESOS TOP 10 (MEM)"
        echo "--------------------"
        ps aux --sort=-%mem | head -11
        echo ""
        
        echo "RED"
        echo "---"
        ip -s link
        
    } > "$report_file"
    
    echo -e "${GREEN}✓ Reporte generado: $report_file${NC}"
    echo ""
    echo -ne "${WHITE}¿Mostrar reporte? (s/n): ${NC}"
    read -r show
    
    if [[ "$show" =~ ^[Ss]$ ]]; then
        less "$report_file"
    fi
    
    log_event "RENDIMIENTO: Reporte generado en $report_file"
    pause
}
