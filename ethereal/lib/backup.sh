#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Backup and Restore Module
# Provides comprehensive backup, restore, and disaster recovery operations
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

# Default backup directory
BACKUP_DIR="${BACKUP_DIR:-/var/backups/ethereal}"

#######################################
# Backup operations menu
#######################################
backup_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                    BACKUP Y RESTAURACIÓN                                   ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Backup completo del sistema"
        echo -e "${WHITE}  [2]${NC} Backup incremental"
        echo -e "${WHITE}  [3]${NC} Backup de configuraciones (/etc)"
        echo -e "${WHITE}  [4]${NC} Backup de bases de datos"
        echo -e "${WHITE}  [5]${NC} Listar backups disponibles"
        echo -e "${WHITE}  [6]${NC} Restaurar desde backup"
        echo -e "${WHITE}  [7]${NC} Programar backup automático"
        echo -e "${WHITE}  [8]${NC} Configuración de backup"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) full_system_backup ;;
            2) incremental_backup ;;
            3) config_backup ;;
            4) database_backup ;;
            5) list_backups ;;
            6) restore_backup ;;
            7) schedule_backup ;;
            8) backup_config ;;
            0)
                log_event "BACKUP: Salida del módulo de backup"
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
# Full system backup
#######################################
full_system_backup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    BACKUP COMPLETO DEL SISTEMA                            ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Ensure backup directory exists
    sudo mkdir -p "$BACKUP_DIR"
    
    local backup_name="full_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
    local backup_path="$BACKUP_DIR/$backup_name"
    
    echo -e "${WHITE}Destino: $backup_path${NC}"
    echo -e "${YELLOW}⚠ Este proceso puede tardar varios minutos${NC}"
    echo ""
    
    if ! confirm_action "¿Iniciar backup completo del sistema?"; then
        return
    fi
    
    loading_animation "Preparando backup" 0.3
    log_event "BACKUP: Iniciando backup completo"
    
    echo ""
    echo -e "${WHITE}Creando backup (excluyendo /proc, /sys, /dev, /tmp)...${NC}"
    
    # Create backup excluding system directories
    sudo tar -czpf "$backup_path" \
        --exclude=/proc \
        --exclude=/sys \
        --exclude=/dev \
        --exclude=/tmp \
        --exclude=/run \
        --exclude=/mnt \
        --exclude=/media \
        --exclude="$BACKUP_DIR" \
        --exclude=/lost+found \
        / 2>/dev/null || true
    
    if [ -f "$backup_path" ]; then
        local size=$(du -h "$backup_path" | awk '{print $1}')
        echo -e "${GREEN}✓ Backup completado: $backup_path ($size)${NC}"
        
        # Create checksum
        echo -e "${WHITE}Generando checksum...${NC}"
        sudo sha256sum "$backup_path" > "${backup_path}.sha256"
        echo -e "${GREEN}✓ Checksum creado${NC}"
        
        log_event "BACKUP: Backup completo creado - $backup_name ($size)"
    else
        echo -e "${RED}✗ Error al crear backup${NC}"
    fi
    
    pause
}

#######################################
# Incremental backup
#######################################
incremental_backup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      BACKUP INCREMENTAL                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    sudo mkdir -p "$BACKUP_DIR/incremental"
    
    local backup_name="incremental_$(date +%Y%m%d_%H%M%S).tar.gz"
    local backup_path="$BACKUP_DIR/incremental/$backup_name"
    local snapshot_file="$BACKUP_DIR/incremental/snapshot.snar"
    
    echo -e "${WHITE}Directorio a respaldar:${NC}"
    echo -ne "Ruta [/home]: "
    read -r source_dir
    source_dir=${source_dir:-/home}
    
    if [ ! -d "$source_dir" ]; then
        echo -e "${RED}✗ Directorio no existe${NC}"
        pause
        return
    fi
    
    if confirm_action "¿Crear backup incremental de $source_dir?"; then
        echo ""
        echo -e "${WHITE}Creando backup incremental...${NC}"
        
        sudo tar -czpf "$backup_path" \
            --listed-incremental="$snapshot_file" \
            "$source_dir" 2>/dev/null || true
        
        if [ -f "$backup_path" ]; then
            local size=$(du -h "$backup_path" | awk '{print $1}')
            echo -e "${GREEN}✓ Backup incremental completado: $backup_name ($size)${NC}"
            log_event "BACKUP: Backup incremental creado - $backup_name"
        else
            echo -e "${RED}✗ Error al crear backup${NC}"
        fi
    fi
    
    pause
}

#######################################
# Configuration backup
#######################################
config_backup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  BACKUP DE CONFIGURACIONES                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    sudo mkdir -p "$BACKUP_DIR/config"
    
    local backup_name="config_$(date +%Y%m%d_%H%M%S).tar.gz"
    local backup_path="$BACKUP_DIR/config/$backup_name"
    
    if confirm_action "¿Crear backup de /etc y configuraciones de usuario?"; then
        loading_animation "Creando backup de configuraciones" 0.3
        
        echo ""
        echo -e "${WHITE}Respaldando /etc...${NC}"
        sudo tar -czf "$backup_path" /etc 2>/dev/null || true
        
        echo -e "${WHITE}Respaldando configuraciones de usuario...${NC}"
        local user_config="$BACKUP_DIR/config/user_config_$(date +%Y%m%d_%H%M%S).tar.gz"
        tar -czf "$user_config" \
            ~/.bashrc \
            ~/.bash_profile \
            ~/.profile \
            ~/.ssh \
            ~/.config 2>/dev/null || true
        
        if [ -f "$backup_path" ]; then
            local size=$(du -h "$backup_path" | awk '{print $1}')
            echo -e "${GREEN}✓ Backup de configuraciones completado ($size)${NC}"
            log_event "BACKUP: Backup de configuraciones creado"
        fi
    fi
    
    pause
}

#######################################
# Database backup
#######################################
database_backup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    BACKUP DE BASES DE DATOS                               ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    sudo mkdir -p "$BACKUP_DIR/database"
    
    echo -e "${WHITE}  [1]${NC} MySQL/MariaDB"
    echo -e "${WHITE}  [2]${NC} PostgreSQL"
    echo -e "${WHITE}  [3]${NC} MongoDB"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Tipo de base de datos: ${NC}"
    read -r db_type
    
    case $db_type in
        1)
            if ! command -v mysqldump &>/dev/null; then
                echo -e "${YELLOW}ℹ mysqldump no está disponible${NC}"
                pause
                return
            fi
            
            echo -ne "${WHITE}Usuario MySQL: ${NC}"
            read -r db_user
            echo -ne "${WHITE}Nombre de la base de datos (o 'all' para todas): ${NC}"
            read -r db_name
            
            local backup_file="$BACKUP_DIR/database/mysql_${db_name}_$(date +%Y%m%d_%H%M%S).sql.gz"
            
            if [ "$db_name" = "all" ]; then
                mysqldump -u "$db_user" -p --all-databases | gzip > "$backup_file"
            else
                mysqldump -u "$db_user" -p "$db_name" | gzip > "$backup_file"
            fi
            
            echo -e "${GREEN}✓ Backup de MySQL completado: $backup_file${NC}"
            log_event "BACKUP: Backup de MySQL ($db_name) creado"
            ;;
        2)
            if ! command -v pg_dump &>/dev/null; then
                echo -e "${YELLOW}ℹ pg_dump no está disponible${NC}"
                pause
                return
            fi
            
            echo -ne "${WHITE}Usuario PostgreSQL: ${NC}"
            read -r db_user
            echo -ne "${WHITE}Nombre de la base de datos: ${NC}"
            read -r db_name
            
            local backup_file="$BACKUP_DIR/database/postgres_${db_name}_$(date +%Y%m%d_%H%M%S).sql.gz"
            
            sudo -u postgres pg_dump "$db_name" | gzip > "$backup_file"
            
            echo -e "${GREEN}✓ Backup de PostgreSQL completado: $backup_file${NC}"
            log_event "BACKUP: Backup de PostgreSQL ($db_name) creado"
            ;;
        3)
            if ! command -v mongodump &>/dev/null; then
                echo -e "${YELLOW}ℹ mongodump no está disponible${NC}"
                pause
                return
            fi
            
            local backup_dir="$BACKUP_DIR/database/mongodb_$(date +%Y%m%d_%H%M%S)"
            
            mongodump --out="$backup_dir"
            
            echo -e "${GREEN}✓ Backup de MongoDB completado: $backup_dir${NC}"
            log_event "BACKUP: Backup de MongoDB creado"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# List available backups
#######################################
list_backups() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    BACKUPS DISPONIBLES                                     ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${YELLOW}ℹ No hay backups disponibles${NC}"
        pause
        return
    fi
    
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ BACKUPS COMPLETOS                                                       │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    if ls "$BACKUP_DIR"/full_backup_*.tar.gz 2>/dev/null | head -10; then
        ls -lh "$BACKUP_DIR"/full_backup_*.tar.gz 2>/dev/null | awk '{print "  "$9" ("$5")"}'
    else
        echo -e "  ${YELLOW}Ninguno${NC}"
    fi
    
    echo ""
    echo -e "${MAGENTA}┌─────────────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${MAGENTA}│ BACKUPS DE CONFIGURACIÓN                                                │${NC}"
    echo -e "${MAGENTA}└─────────────────────────────────────────────────────────────────────────┘${NC}"
    
    if [ -d "$BACKUP_DIR/config" ]; then
        ls -lh "$BACKUP_DIR/config"/*.tar.gz 2>/dev/null | awk '{print "  "$9" ("$5")"}' || echo -e "  ${YELLOW}Ninguno${NC}"
    else
        echo -e "  ${YELLOW}Ninguno${NC}"
    fi
    
    echo ""
    echo -e "${WHITE}Directorio de backups: $BACKUP_DIR${NC}"
    
    local total_size=$(du -sh "$BACKUP_DIR" 2>/dev/null | awk '{print $1}')
    echo -e "${WHITE}Espacio total usado: $total_size${NC}"
    
    log_event "BACKUP: Lista de backups consultada"
    pause
}

#######################################
# Restore from backup
#######################################
restore_backup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      RESTAURAR BACKUP                                      ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${RED}⚠ ADVERTENCIA: La restauración sobrescribirá archivos existentes${NC}"
    echo ""
    
    if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]; then
        echo -e "${YELLOW}ℹ No hay backups disponibles${NC}"
        pause
        return
    fi
    
    echo -e "${WHITE}Backups disponibles:${NC}"
    echo ""
    
    local backups=($(find "$BACKUP_DIR" -name "*.tar.gz" -type f 2>/dev/null))
    
    if [ ${#backups[@]} -eq 0 ]; then
        echo -e "${YELLOW}ℹ No se encontraron backups${NC}"
        pause
        return
    fi
    
    local i=1
    for backup in "${backups[@]}"; do
        local size=$(du -h "$backup" | awk '{print $1}')
        echo -e "  [$i] $(basename "$backup") ($size)"
        ((i++))
    done
    
    echo ""
    echo -ne "${CYAN}» Seleccione backup a restaurar [1-${#backups[@]}]: ${NC}"
    read -r selection
    
    if [[ "$selection" =~ ^[0-9]+$ ]] && [ "$selection" -ge 1 ] && [ "$selection" -le "${#backups[@]}" ]; then
        local selected_backup="${backups[$((selection-1))]}"
        
        echo ""
        echo -ne "${WHITE}Directorio de destino [/]: ${NC}"
        read -r dest_dir
        dest_dir=${dest_dir:-/}
        
        if confirm_action "¿Restaurar $(basename "$selected_backup") en $dest_dir?"; then
            echo ""
            echo -e "${WHITE}Restaurando backup...${NC}"
            
            sudo tar -xzpf "$selected_backup" -C "$dest_dir" 2>/dev/null || true
            
            echo -e "${GREEN}✓ Backup restaurado${NC}"
            echo -e "${YELLOW}⚠ Es recomendable reiniciar el sistema${NC}"
            log_event "BACKUP: Backup restaurado - $(basename "$selected_backup")"
        fi
    else
        echo -e "${RED}✗ Selección inválida${NC}"
    fi
    
    pause
}

#######################################
# Schedule automatic backup
#######################################
schedule_backup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  PROGRAMAR BACKUP AUTOMÁTICO                              ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Backup diario (2:00 AM)"
    echo -e "${WHITE}  [2]${NC} Backup semanal (Domingo 3:00 AM)"
    echo -e "${WHITE}  [3]${NC} Backup mensual (Día 1, 4:00 AM)"
    echo -e "${WHITE}  [4]${NC} Ver tareas programadas"
    echo -e "${WHITE}  [5]${NC} Eliminar tarea programada"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    local cron_cmd="sudo tar -czpf $BACKUP_DIR/auto_backup_\$(date +\%Y\%m\%d).tar.gz --exclude=/proc --exclude=/sys --exclude=/dev --exclude=/tmp / 2>/dev/null"
    
    case $opt in
        1)
            if confirm_action "¿Programar backup diario a las 2:00 AM?"; then
                (crontab -l 2>/dev/null; echo "0 2 * * * $cron_cmd") | crontab -
                echo -e "${GREEN}✓ Backup diario programado${NC}"
                log_event "BACKUP: Backup diario programado"
            fi
            ;;
        2)
            if confirm_action "¿Programar backup semanal (Domingos 3:00 AM)?"; then
                (crontab -l 2>/dev/null; echo "0 3 * * 0 $cron_cmd") | crontab -
                echo -e "${GREEN}✓ Backup semanal programado${NC}"
                log_event "BACKUP: Backup semanal programado"
            fi
            ;;
        3)
            if confirm_action "¿Programar backup mensual (Día 1, 4:00 AM)?"; then
                (crontab -l 2>/dev/null; echo "0 4 1 * * $cron_cmd") | crontab -
                echo -e "${GREEN}✓ Backup mensual programado${NC}"
                log_event "BACKUP: Backup mensual programado"
            fi
            ;;
        4)
            echo ""
            echo -e "${WHITE}Tareas de backup programadas:${NC}"
            crontab -l 2>/dev/null | grep -i backup || echo -e "${YELLOW}  Ninguna${NC}"
            ;;
        5)
            echo ""
            crontab -l 2>/dev/null | grep -v backup | crontab -
            echo -e "${GREEN}✓ Tareas de backup eliminadas${NC}"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Backup configuration
#######################################
backup_config() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  CONFIGURACIÓN DE BACKUP                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Configuración actual:${NC}"
    echo -e "  Directorio de backups: ${GREEN}$BACKUP_DIR${NC}"
    echo ""
    
    echo -ne "${WHITE}Nuevo directorio de backups [$BACKUP_DIR]: ${NC}"
    read -r new_dir
    
    if [ -n "$new_dir" ]; then
        BACKUP_DIR="$new_dir"
        sudo mkdir -p "$BACKUP_DIR"
        echo -e "${GREEN}✓ Directorio actualizado a: $BACKUP_DIR${NC}"
        log_event "BACKUP: Directorio configurado a $BACKUP_DIR"
    fi
    
    pause
}
