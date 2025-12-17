#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Database Management Module
# Provides MySQL/MariaDB, PostgreSQL, and MongoDB administration
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Database operations menu
#######################################
database_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                  GESTIÓN DE BASES DE DATOS                                ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} MySQL/MariaDB"
        echo -e "${WHITE}  [2]${NC} PostgreSQL"
        echo -e "${WHITE}  [3]${NC} MongoDB"
        echo -e "${WHITE}  [4]${NC} Redis"
        echo -e "${WHITE}  [5]${NC} Backup de todas las bases de datos"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) mysql_management ;;
            2) postgresql_management ;;
            3) mongodb_management ;;
            4) redis_management ;;
            5) backup_all_databases ;;
            0)
                log_event "DATABASE: Salida del módulo de bases de datos"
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
# MySQL/MariaDB management
#######################################
mysql_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    GESTIÓN DE MYSQL/MARIADB                               ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v mysql &>/dev/null; then
        echo -e "${YELLOW}ℹ MySQL/MariaDB no está instalado${NC}"
        echo -ne "${WHITE}¿Desea instalar MariaDB? (s/n): ${NC}"
        read -r install
        
        if [[ "$install" =~ ^[Ss]$ ]]; then
            sudo apt update
            sudo apt install -y mariadb-server mariadb-client
            sudo systemctl enable mariadb
            sudo systemctl start mariadb
            echo -e "${GREEN}✓ MariaDB instalado${NC}"
            echo -e "${YELLOW}⚠ Ejecute 'sudo mysql_secure_installation' para configurar seguridad${NC}"
            log_event "DATABASE: MariaDB instalado"
        fi
        pause
        return
    fi
    
    echo -e "${WHITE}  [1]${NC} Ver estado del servicio"
    echo -e "${WHITE}  [2]${NC} Listar bases de datos"
    echo -e "${WHITE}  [3]${NC} Crear base de datos"
    echo -e "${WHITE}  [4]${NC} Eliminar base de datos"
    echo -e "${WHITE}  [5]${NC} Crear usuario"
    echo -e "${WHITE}  [6]${NC} Listar usuarios"
    echo -e "${WHITE}  [7]${NC} Backup de base de datos"
    echo -e "${WHITE}  [8]${NC} Restaurar base de datos"
    echo -e "${WHITE}  [9]${NC} Optimizar bases de datos"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            sudo systemctl status mariadb --no-pager || sudo systemctl status mysql --no-pager
            ;;
        2)
            echo -ne "${WHITE}Usuario MySQL [root]: ${NC}"
            read -r db_user
            db_user=${db_user:-root}
            mysql -u "$db_user" -p -e "SHOW DATABASES;"
            ;;
        3)
            echo -ne "${WHITE}Nombre de la nueva base de datos: ${NC}"
            read -r db_name
            echo -ne "${WHITE}Usuario MySQL [root]: ${NC}"
            read -r db_user
            db_user=${db_user:-root}
            
            if confirm_action "¿Crear base de datos '$db_name'?"; then
                mysql -u "$db_user" -p -e "CREATE DATABASE $db_name;"
                echo -e "${GREEN}✓ Base de datos creada${NC}"
                log_event "DATABASE: MySQL DB $db_name creada"
            fi
            ;;
        4)
            echo -ne "${WHITE}Nombre de la base de datos a eliminar: ${NC}"
            read -r db_name
            echo -ne "${WHITE}Usuario MySQL [root]: ${NC}"
            read -r db_user
            db_user=${db_user:-root}
            
            if confirm_action "¿ELIMINAR base de datos '$db_name'? (IRREVERSIBLE)"; then
                mysql -u "$db_user" -p -e "DROP DATABASE $db_name;"
                echo -e "${GREEN}✓ Base de datos eliminada${NC}"
                log_event "DATABASE: MySQL DB $db_name eliminada"
            fi
            ;;
        5)
            echo -ne "${WHITE}Nombre del nuevo usuario: ${NC}"
            read -r new_user
            echo -ne "${WHITE}Contraseña: ${NC}"
            read -rs new_pass
            echo ""
            echo -ne "${WHITE}Base de datos para permisos [*]: ${NC}"
            read -r db_name
            db_name=${db_name:-*}
            
            mysql -u root -p -e "CREATE USER '$new_user'@'localhost' IDENTIFIED BY '$new_pass'; GRANT ALL PRIVILEGES ON $db_name.* TO '$new_user'@'localhost'; FLUSH PRIVILEGES;"
            echo -e "${GREEN}✓ Usuario creado${NC}"
            log_event "DATABASE: MySQL usuario $new_user creado"
            ;;
        6)
            mysql -u root -p -e "SELECT User, Host FROM mysql.user;"
            ;;
        7)
            echo -ne "${WHITE}Nombre de la base de datos: ${NC}"
            read -r db_name
            echo -ne "${WHITE}Usuario MySQL [root]: ${NC}"
            read -r db_user
            db_user=${db_user:-root}
            
            local backup_file="/var/backups/mysql_${db_name}_$(date +%Y%m%d_%H%M%S).sql.gz"
            mysqldump -u "$db_user" -p "$db_name" | gzip > "$backup_file"
            echo -e "${GREEN}✓ Backup creado: $backup_file${NC}"
            log_event "DATABASE: MySQL backup de $db_name"
            ;;
        8)
            echo -ne "${WHITE}Archivo de backup: ${NC}"
            read -r backup_file
            echo -ne "${WHITE}Nombre de la base de datos destino: ${NC}"
            read -r db_name
            echo -ne "${WHITE}Usuario MySQL [root]: ${NC}"
            read -r db_user
            db_user=${db_user:-root}
            
            if [ -f "$backup_file" ]; then
                gunzip < "$backup_file" | mysql -u "$db_user" -p "$db_name"
                echo -e "${GREEN}✓ Base de datos restaurada${NC}"
                log_event "DATABASE: MySQL restore de $db_name"
            else
                echo -e "${RED}✗ Archivo no encontrado${NC}"
            fi
            ;;
        9)
            echo -ne "${WHITE}Usuario MySQL [root]: ${NC}"
            read -r db_user
            db_user=${db_user:-root}
            
            mysql -u "$db_user" -p -e "SELECT CONCAT('OPTIMIZE TABLE ', table_schema, '.', table_name, ';') FROM information_schema.tables WHERE table_schema NOT IN ('information_schema', 'mysql', 'performance_schema');" | grep OPTIMIZE | mysql -u "$db_user" -p
            echo -e "${GREEN}✓ Optimización completada${NC}"
            log_event "DATABASE: MySQL optimización ejecutada"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# PostgreSQL management
#######################################
postgresql_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    GESTIÓN DE POSTGRESQL                                  ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v psql &>/dev/null; then
        echo -e "${YELLOW}ℹ PostgreSQL no está instalado${NC}"
        echo -ne "${WHITE}¿Desea instalar PostgreSQL? (s/n): ${NC}"
        read -r install
        
        if [[ "$install" =~ ^[Ss]$ ]]; then
            sudo apt update
            sudo apt install -y postgresql postgresql-contrib
            sudo systemctl enable postgresql
            sudo systemctl start postgresql
            echo -e "${GREEN}✓ PostgreSQL instalado${NC}"
            log_event "DATABASE: PostgreSQL instalado"
        fi
        pause
        return
    fi
    
    echo -e "${WHITE}  [1]${NC} Ver estado del servicio"
    echo -e "${WHITE}  [2]${NC} Listar bases de datos"
    echo -e "${WHITE}  [3]${NC} Crear base de datos"
    echo -e "${WHITE}  [4]${NC} Eliminar base de datos"
    echo -e "${WHITE}  [5]${NC} Crear usuario"
    echo -e "${WHITE}  [6]${NC} Listar usuarios"
    echo -e "${WHITE}  [7]${NC} Backup de base de datos"
    echo -e "${WHITE}  [8]${NC} Restaurar base de datos"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            sudo systemctl status postgresql --no-pager
            ;;
        2)
            sudo -u postgres psql -c "\l"
            ;;
        3)
            echo -ne "${WHITE}Nombre de la nueva base de datos: ${NC}"
            read -r db_name
            
            if confirm_action "¿Crear base de datos '$db_name'?"; then
                sudo -u postgres createdb "$db_name"
                echo -e "${GREEN}✓ Base de datos creada${NC}"
                log_event "DATABASE: PostgreSQL DB $db_name creada"
            fi
            ;;
        4)
            echo -ne "${WHITE}Nombre de la base de datos a eliminar: ${NC}"
            read -r db_name
            
            if confirm_action "¿ELIMINAR base de datos '$db_name'? (IRREVERSIBLE)"; then
                sudo -u postgres dropdb "$db_name"
                echo -e "${GREEN}✓ Base de datos eliminada${NC}"
                log_event "DATABASE: PostgreSQL DB $db_name eliminada"
            fi
            ;;
        5)
            echo -ne "${WHITE}Nombre del nuevo usuario: ${NC}"
            read -r new_user
            
            sudo -u postgres createuser "$new_user"
            echo -e "${GREEN}✓ Usuario creado${NC}"
            log_event "DATABASE: PostgreSQL usuario $new_user creado"
            ;;
        6)
            sudo -u postgres psql -c "\du"
            ;;
        7)
            echo -ne "${WHITE}Nombre de la base de datos: ${NC}"
            read -r db_name
            
            local backup_file="/var/backups/postgres_${db_name}_$(date +%Y%m%d_%H%M%S).sql.gz"
            sudo -u postgres pg_dump "$db_name" | gzip > "$backup_file"
            echo -e "${GREEN}✓ Backup creado: $backup_file${NC}"
            log_event "DATABASE: PostgreSQL backup de $db_name"
            ;;
        8)
            echo -ne "${WHITE}Archivo de backup: ${NC}"
            read -r backup_file
            echo -ne "${WHITE}Nombre de la base de datos destino: ${NC}"
            read -r db_name
            
            if [ -f "$backup_file" ]; then
                gunzip < "$backup_file" | sudo -u postgres psql "$db_name"
                echo -e "${GREEN}✓ Base de datos restaurada${NC}"
                log_event "DATABASE: PostgreSQL restore de $db_name"
            else
                echo -e "${RED}✗ Archivo no encontrado${NC}"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# MongoDB management
#######################################
mongodb_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      GESTIÓN DE MONGODB                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v mongod &>/dev/null; then
        echo -e "${YELLOW}ℹ MongoDB no está instalado${NC}"
        echo -e "${WHITE}Para instalar MongoDB, visite: https://docs.mongodb.com/manual/installation/${NC}"
        pause
        return
    fi
    
    echo -e "${WHITE}  [1]${NC} Ver estado del servicio"
    echo -e "${WHITE}  [2]${NC} Listar bases de datos"
    echo -e "${WHITE}  [3]${NC} Backup de base de datos"
    echo -e "${WHITE}  [4]${NC} Restaurar base de datos"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            sudo systemctl status mongod --no-pager
            ;;
        2)
            mongo --eval "db.adminCommand('listDatabases')"
            ;;
        3)
            echo -ne "${WHITE}Nombre de la base de datos: ${NC}"
            read -r db_name
            
            local backup_dir="/var/backups/mongodb_${db_name}_$(date +%Y%m%d_%H%M%S)"
            mongodump --db="$db_name" --out="$backup_dir"
            echo -e "${GREEN}✓ Backup creado: $backup_dir${NC}"
            log_event "DATABASE: MongoDB backup de $db_name"
            ;;
        4)
            echo -ne "${WHITE}Directorio de backup: ${NC}"
            read -r backup_dir
            echo -ne "${WHITE}Nombre de la base de datos destino: ${NC}"
            read -r db_name
            
            if [ -d "$backup_dir" ]; then
                mongorestore --db="$db_name" "$backup_dir/$db_name"
                echo -e "${GREEN}✓ Base de datos restaurada${NC}"
                log_event "DATABASE: MongoDB restore de $db_name"
            else
                echo -e "${RED}✗ Directorio no encontrado${NC}"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Redis management
#######################################
redis_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                        GESTIÓN DE REDIS                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v redis-cli &>/dev/null; then
        echo -e "${YELLOW}ℹ Redis no está instalado${NC}"
        echo -ne "${WHITE}¿Desea instalar Redis? (s/n): ${NC}"
        read -r install
        
        if [[ "$install" =~ ^[Ss]$ ]]; then
            sudo apt update
            sudo apt install -y redis-server
            sudo systemctl enable redis-server
            sudo systemctl start redis-server
            echo -e "${GREEN}✓ Redis instalado${NC}"
            log_event "DATABASE: Redis instalado"
        fi
        pause
        return
    fi
    
    echo -e "${WHITE}  [1]${NC} Ver estado del servicio"
    echo -e "${WHITE}  [2]${NC} Ver información del servidor"
    echo -e "${WHITE}  [3]${NC} Backup (SAVE)"
    echo -e "${WHITE}  [4]${NC} Limpiar todas las claves (FLUSHALL)"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            sudo systemctl status redis-server --no-pager
            ;;
        2)
            redis-cli INFO
            ;;
        3)
            redis-cli SAVE
            echo -e "${GREEN}✓ Backup guardado en /var/lib/redis/dump.rdb${NC}"
            log_event "DATABASE: Redis backup creado"
            ;;
        4)
            if confirm_action "¿ELIMINAR todas las claves de Redis? (IRREVERSIBLE)"; then
                redis-cli FLUSHALL
                echo -e "${GREEN}✓ Todas las claves eliminadas${NC}"
                log_event "DATABASE: Redis FLUSHALL ejecutado"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Backup all databases
#######################################
backup_all_databases() {
    show_header
    echo -e "${CYAN}Backup de todas las bases de datos...${NC}"
    echo ""
    
    local backup_dir="/var/backups/all_databases_$(date +%Y%m%d_%H%M%S)"
    sudo mkdir -p "$backup_dir"
    
    # MySQL/MariaDB
    if command -v mysqldump &>/dev/null; then
        echo -e "${WHITE}Respaldando MySQL/MariaDB...${NC}"
        mysqldump -u root -p --all-databases | gzip > "$backup_dir/mysql_all.sql.gz" 2>/dev/null || true
    fi
    
    # PostgreSQL
    if command -v pg_dumpall &>/dev/null; then
        echo -e "${WHITE}Respaldando PostgreSQL...${NC}"
        sudo -u postgres pg_dumpall | gzip > "$backup_dir/postgres_all.sql.gz" 2>/dev/null || true
    fi
    
    # MongoDB
    if command -v mongodump &>/dev/null; then
        echo -e "${WHITE}Respaldando MongoDB...${NC}"
        mongodump --out="$backup_dir/mongodb" 2>/dev/null || true
    fi
    
    # Redis
    if command -v redis-cli &>/dev/null; then
        echo -e "${WHITE}Respaldando Redis...${NC}"
        redis-cli SAVE 2>/dev/null || true
        sudo cp /var/lib/redis/dump.rdb "$backup_dir/" 2>/dev/null || true
    fi
    
    echo ""
    echo -e "${GREEN}✓ Backup completado en: $backup_dir${NC}"
    log_event "DATABASE: Backup de todas las bases de datos"
    pause
}
