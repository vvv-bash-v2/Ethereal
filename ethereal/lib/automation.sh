#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Automation and Task Scheduling Module
# Provides cron job management, systemd timers, and automated task workflows
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Automation operations menu
#######################################
automation_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                  AUTOMATIZACIÓN Y PROGRAMACIÓN                            ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Gestión de tareas Cron"
        echo -e "${WHITE}  [2]${NC} Gestión de Systemd Timers"
        echo -e "${WHITE}  [3]${NC} Plantillas de automatización"
        echo -e "${WHITE}  [4]${NC} Historial de tareas"
        echo -e "${WHITE}  [5]${NC} Configurar notificaciones"
        echo -e "${WHITE}  [6]${NC} Operaciones por lotes"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) cron_management ;;
            2) systemd_timer_management ;;
            3) automation_templates ;;
            4) task_history ;;
            5) notification_config ;;
            6) batch_operations ;;
            0)
                log_event "AUTOMATIZACIÓN: Salida del módulo de automatización"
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
# Cron job management
#######################################
cron_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      GESTIÓN DE TAREAS CRON                               ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Listar tareas cron actuales"
    echo -e "${WHITE}  [2]${NC} Añadir nueva tarea cron"
    echo -e "${WHITE}  [3]${NC} Editar crontab"
    echo -e "${WHITE}  [4]${NC} Eliminar tarea cron"
    echo -e "${WHITE}  [5]${NC} Ejemplos de sintaxis cron"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            echo -e "${WHITE}Tareas cron del usuario actual:${NC}"
            crontab -l 2>/dev/null || echo -e "${YELLOW}  No hay tareas programadas${NC}"
            echo ""
            echo -e "${WHITE}Tareas cron del sistema:${NC}"
            sudo cat /etc/crontab 2>/dev/null || true
            ;;
        2)
            echo ""
            echo -e "${WHITE}Añadir nueva tarea cron${NC}"
            echo -e "${YELLOW}Formato: minuto hora día mes día_semana comando${NC}"
            echo ""
            echo -ne "${WHITE}Minuto (0-59): ${NC}"
            read -r minute
            echo -ne "${WHITE}Hora (0-23): ${NC}"
            read -r hour
            echo -ne "${WHITE}Día del mes (1-31) [*]: ${NC}"
            read -r day
            day=${day:-*}
            echo -ne "${WHITE}Mes (1-12) [*]: ${NC}"
            read -r month
            month=${month:-*}
            echo -ne "${WHITE}Día de la semana (0-7, 0=Domingo) [*]: ${NC}"
            read -r weekday
            weekday=${weekday:-*}
            echo -ne "${WHITE}Comando a ejecutar: ${NC}"
            read -r command
            
            local cron_entry="$minute $hour $day $month $weekday $command"
            
            if confirm_action "¿Añadir tarea: $cron_entry?"; then
                (crontab -l 2>/dev/null; echo "$cron_entry") | crontab -
                echo -e "${GREEN}✓ Tarea cron añadida${NC}"
                log_event "AUTOMATIZACIÓN: Tarea cron añadida - $cron_entry"
            fi
            ;;
        3)
            crontab -e
            log_event "AUTOMATIZACIÓN: Crontab editado"
            ;;
        4)
            echo ""
            crontab -l 2>/dev/null | nl
            echo ""
            echo -ne "${WHITE}Número de línea a eliminar: ${NC}"
            read -r line_num
            
            if [[ "$line_num" =~ ^[0-9]+$ ]]; then
                crontab -l 2>/dev/null | sed "${line_num}d" | crontab -
                echo -e "${GREEN}✓ Tarea eliminada${NC}"
                log_event "AUTOMATIZACIÓN: Tarea cron eliminada (línea $line_num)"
            fi
            ;;
        5)
            echo ""
            echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
            echo -e "${MAGENTA}│ EJEMPLOS DE SINTAXIS CRON                                              │${NC}"
            echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
            echo ""
            echo -e "${WHITE}  0 2 * * *${NC}     - Todos los días a las 2:00 AM"
            echo -e "${WHITE}  */15 * * * *${NC}  - Cada 15 minutos"
            echo -e "${WHITE}  0 0 * * 0${NC}     - Todos los domingos a medianoche"
            echo -e "${WHITE}  0 0 1 * *${NC}     - El primer día de cada mes a medianoche"
            echo -e "${WHITE}  0 9-17 * * 1-5${NC} - De lunes a viernes, cada hora de 9 AM a 5 PM"
            echo ""
            echo -e "${YELLOW}Caracteres especiales:${NC}"
            echo -e "  ${WHITE}*${NC}  - Cualquier valor"
            echo -e "  ${WHITE},${NC}  - Lista de valores (ej: 1,15,30)"
            echo -e "  ${WHITE}-${NC}  - Rango de valores (ej: 1-5)"
            echo -e "  ${WHITE}/${NC}  - Incremento (ej: */10)"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Systemd timer management
#######################################
systemd_timer_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    GESTIÓN DE SYSTEMD TIMERS                              ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Listar timers activos"
    echo -e "${WHITE}  [2]${NC} Crear nuevo timer"
    echo -e "${WHITE}  [3]${NC} Habilitar/Deshabilitar timer"
    echo -e "${WHITE}  [4]${NC} Ver logs de timer"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            systemctl list-timers --all
            ;;
        2)
            echo ""
            echo -e "${WHITE}Crear nuevo systemd timer${NC}"
            echo -ne "${WHITE}Nombre del timer: ${NC}"
            read -r timer_name
            echo -ne "${WHITE}Descripción: ${NC}"
            read -r description
            echo -ne "${WHITE}Comando a ejecutar: ${NC}"
            read -r command
            echo -ne "${WHITE}Intervalo (ej: daily, hourly, weekly): ${NC}"
            read -r interval
            
            # Create service file
            local service_file="/etc/systemd/system/${timer_name}.service"
            sudo bash -c "cat > $service_file <<EOF
[Unit]
Description=$description

[Service]
Type=oneshot
ExecStart=$command
EOF"
            
            # Create timer file
            local timer_file="/etc/systemd/system/${timer_name}.timer"
            sudo bash -c "cat > $timer_file <<EOF
[Unit]
Description=$description Timer

[Timer]
OnCalendar=$interval
Persistent=true

[Install]
WantedBy=timers.target
EOF"
            
            sudo systemctl daemon-reload
            sudo systemctl enable "${timer_name}.timer"
            sudo systemctl start "${timer_name}.timer"
            
            echo -e "${GREEN}✓ Timer creado y activado${NC}"
            log_event "AUTOMATIZACIÓN: Timer $timer_name creado"
            ;;
        3)
            echo -ne "${WHITE}Nombre del timer: ${NC}"
            read -r timer_name
            echo -e "${WHITE}  [1] Habilitar  [2] Deshabilitar${NC}"
            echo -ne "Opción: "
            read -r action
            
            case $action in
                1)
                    sudo systemctl enable --now "${timer_name}.timer"
                    echo -e "${GREEN}✓ Timer habilitado${NC}"
                    ;;
                2)
                    sudo systemctl disable --now "${timer_name}.timer"
                    echo -e "${GREEN}✓ Timer deshabilitado${NC}"
                    ;;
            esac
            ;;
        4)
            echo -ne "${WHITE}Nombre del timer: ${NC}"
            read -r timer_name
            sudo journalctl -u "${timer_name}.service" -n 50
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Automation templates
#######################################
automation_templates() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  PLANTILLAS DE AUTOMATIZACIÓN                             ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Plantillas disponibles:${NC}"
    echo ""
    echo -e "${WHITE}  [1]${NC} Backup automático diario"
    echo -e "${WHITE}  [2]${NC} Limpieza de logs semanal"
    echo -e "${WHITE}  [3]${NC} Actualización de sistema mensual"
    echo -e "${WHITE}  [4]${NC} Monitoreo de espacio en disco"
    echo -e "${WHITE}  [5]${NC} Reinicio programado"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione plantilla: ${NC}"
    read -r template
    
    case $template in
        1)
            if confirm_action "¿Configurar backup automático diario a las 2 AM?"; then
                local backup_cmd="tar -czpf /var/backups/auto_\$(date +\%Y\%m\%d).tar.gz /home /etc 2>/dev/null"
                (crontab -l 2>/dev/null; echo "0 2 * * * $backup_cmd") | crontab -
                echo -e "${GREEN}✓ Backup automático configurado${NC}"
                log_event "AUTOMATIZACIÓN: Plantilla backup diario aplicada"
            fi
            ;;
        2)
            if confirm_action "¿Configurar limpieza de logs semanal (Domingos 3 AM)?"; then
                local cleanup_cmd="find /var/log -name '*.log' -mtime +30 -delete"
                (crontab -l 2>/dev/null; echo "0 3 * * 0 $cleanup_cmd") | crontab -
                echo -e "${GREEN}✓ Limpieza de logs configurada${NC}"
                log_event "AUTOMATIZACIÓN: Plantilla limpieza logs aplicada"
            fi
            ;;
        3)
            if confirm_action "¿Configurar actualización mensual (Día 1, 4 AM)?"; then
                local update_cmd="apt update && apt upgrade -y"
                (crontab -l 2>/dev/null; echo "0 4 1 * * sudo $update_cmd") | crontab -
                echo -e "${GREEN}✓ Actualización mensual configurada${NC}"
                log_event "AUTOMATIZACIÓN: Plantilla actualización mensual aplicada"
            fi
            ;;
        4)
            if confirm_action "¿Configurar monitoreo de espacio en disco (cada hora)?"; then
                local monitor_cmd="df -h / | tail -1 | awk '{if(\$5+0 > 90) print \"Disco lleno: \"\$5}' | mail -s 'Alerta de disco' root"
                (crontab -l 2>/dev/null; echo "0 * * * * $monitor_cmd") | crontab -
                echo -e "${GREEN}✓ Monitoreo de disco configurado${NC}"
                log_event "AUTOMATIZACIÓN: Plantilla monitoreo disco aplicada"
            fi
            ;;
        5)
            echo -ne "${WHITE}Día de la semana para reinicio (0-6, 0=Domingo): ${NC}"
            read -r day
            echo -ne "${WHITE}Hora (0-23): ${NC}"
            read -r hour
            
            if confirm_action "¿Programar reinicio semanal?"; then
                local reboot_cmd="shutdown -r now"
                (crontab -l 2>/dev/null; echo "0 $hour * * $day sudo $reboot_cmd") | crontab -
                echo -e "${GREEN}✓ Reinicio programado configurado${NC}"
                log_event "AUTOMATIZACIÓN: Plantilla reinicio programado aplicada"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Task history
#######################################
task_history() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    HISTORIAL DE TAREAS                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Últimas ejecuciones de cron:${NC}"
    echo ""
    sudo grep CRON /var/log/syslog 2>/dev/null | tail -20 || \
    sudo journalctl -u cron -n 20 --no-pager
    
    log_event "AUTOMATIZACIÓN: Historial de tareas consultado"
    pause
}

#######################################
# Notification configuration
#######################################
notification_config() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  CONFIGURAR NOTIFICACIONES                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Configurar email para notificaciones"
    echo -e "${WHITE}  [2]${NC} Test de notificación"
    echo -e "${WHITE}  [3]${NC} Ver configuración actual"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo -ne "${WHITE}Email para notificaciones: ${NC}"
            read -r email
            
            # Configure mail
            if ! command -v mail &>/dev/null; then
                echo -e "${YELLOW}ℹ Instalando mailutils...${NC}"
                sudo apt update && sudo apt install -y mailutils
            fi
            
            # Set MAILTO in crontab
            (crontab -l 2>/dev/null | grep -v "^MAILTO="; echo "MAILTO=$email") | crontab -
            
            echo -e "${GREEN}✓ Email configurado: $email${NC}"
            log_event "AUTOMATIZACIÓN: Email de notificaciones configurado"
            ;;
        2)
            echo -ne "${WHITE}Email de destino: ${NC}"
            read -r email
            echo "Test de notificación desde Ethereal" | mail -s "Test Ethereal" "$email"
            echo -e "${GREEN}✓ Notificación de test enviada${NC}"
            ;;
        3)
            echo ""
            echo -e "${WHITE}Configuración actual:${NC}"
            crontab -l 2>/dev/null | grep "^MAILTO=" || echo -e "${YELLOW}  No configurado${NC}"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Batch operations
#######################################
batch_operations() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    OPERACIONES POR LOTES                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Ejecutar comando en múltiples servidores (SSH)"
    echo -e "${WHITE}  [2]${NC} Procesar múltiples archivos"
    echo -e "${WHITE}  [3]${NC} Operación personalizada"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo -ne "${WHITE}Lista de servidores (separados por espacio): ${NC}"
            read -r servers
            echo -ne "${WHITE}Comando a ejecutar: ${NC}"
            read -r command
            
            for server in $servers; do
                echo -e "${WHITE}Ejecutando en $server...${NC}"
                ssh "$server" "$command" || echo -e "${RED}✗ Error en $server${NC}"
            done
            
            echo -e "${GREEN}✓ Operación por lotes completada${NC}"
            log_event "AUTOMATIZACIÓN: Operación por lotes en servidores"
            ;;
        2)
            echo -ne "${WHITE}Patrón de archivos (ej: *.txt): ${NC}"
            read -r pattern
            echo -ne "${WHITE}Comando a ejecutar (use {} para el archivo): ${NC}"
            read -r command
            
            find . -name "$pattern" -exec bash -c "$command" {} \;
            
            echo -e "${GREEN}✓ Procesamiento completado${NC}"
            log_event "AUTOMATIZACIÓN: Procesamiento por lotes de archivos"
            ;;
        3)
            echo -ne "${WHITE}Script o comando: ${NC}"
            read -r custom_cmd
            
            if confirm_action "¿Ejecutar: $custom_cmd?"; then
                eval "$custom_cmd"
                echo -e "${GREEN}✓ Comando ejecutado${NC}"
                log_event "AUTOMATIZACIÓN: Comando personalizado ejecutado"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}
