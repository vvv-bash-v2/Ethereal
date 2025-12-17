#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Docker Container Management Module
# Provides Docker installation, container, image, and network management
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Docker operations menu
#######################################
docker_menu() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                  GESTIÓN DE DOCKER Y CONTENEDORES                         ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        
        # Check if Docker is installed
        if ! command -v docker &>/dev/null; then
            echo -e "${YELLOW}ℹ Docker no está instalado${NC}"
            echo ""
            echo -e "${WHITE}  [1]${NC} Instalar Docker"
            echo -e "${WHITE}  [0]${NC} Volver al menú principal"
            echo ""
            echo -ne "${CYAN}» Seleccione una opción: ${NC}"
            read -r opcion
            
            case $opcion in
                1) install_docker ;;
                0) return ;;
            esac
            continue
        fi
        
        echo -e "${WHITE}  [1]${NC} Gestión de contenedores"
        echo -e "${WHITE}  [2]${NC} Gestión de imágenes"
        echo -e "${WHITE}  [3]${NC} Docker Compose"
        echo -e "${WHITE}  [4]${NC} Redes Docker"
        echo -e "${WHITE}  [5]${NC} Volúmenes Docker"
        echo -e "${WHITE}  [6]${NC} Limpieza del sistema Docker"
        echo -e "${WHITE}  [7]${NC} Estadísticas y logs"
        echo -e "${WHITE}  [8]${NC} Desinstalar Docker"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1) container_management ;;
            2) image_management ;;
            3) docker_compose_ops ;;
            4) network_management ;;
            5) volume_management ;;
            6) docker_cleanup ;;
            7) docker_stats_logs ;;
            8) uninstall_docker ;;
            0)
                log_event "DOCKER: Salida del módulo de Docker"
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
# Install Docker
#######################################
install_docker() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                        INSTALAR DOCKER                                     ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! confirm_action "¿Instalar Docker Engine?"; then
        return
    fi
    
    loading_animation "Instalando Docker" 0.5
    log_event "DOCKER: Iniciando instalación de Docker"
    
    # Install dependencies
    echo -e "${WHITE}Instalando dependencias...${NC}"
    sudo apt update
    sudo apt install -y apt-transport-https ca-certificates curl gnupg lsb-release
    
    # Add Docker's official GPG key
    echo -e "${WHITE}Añadiendo clave GPG de Docker...${NC}"
    curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg 2>/dev/null || \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Set up repository
    echo -e "${WHITE}Configurando repositorio...${NC}"
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/$(. /etc/os-release && echo "$ID") $(lsb_release -cs) stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Install Docker Engine
    echo -e "${WHITE}Instalando Docker Engine...${NC}"
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    
    # Start and enable Docker
    sudo systemctl start docker
    sudo systemctl enable docker
    
    # Add current user to docker group
    sudo usermod -aG docker "$USER"
    
    echo -e "${GREEN}✓ Docker instalado correctamente${NC}"
    echo -e "${YELLOW}⚠ Cierre sesión y vuelva a iniciarla para usar Docker sin sudo${NC}"
    log_event "DOCKER: Docker instalado correctamente"
    
    pause
}

#######################################
# Container management
#######################################
container_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    GESTIÓN DE CONTENEDORES                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Listar contenedores"
    echo -e "${WHITE}  [2]${NC} Iniciar contenedor"
    echo -e "${WHITE}  [3]${NC} Detener contenedor"
    echo -e "${WHITE}  [4]${NC} Reiniciar contenedor"
    echo -e "${WHITE}  [5]${NC} Eliminar contenedor"
    echo -e "${WHITE}  [6]${NC} Crear nuevo contenedor"
    echo -e "${WHITE}  [7]${NC} Inspeccionar contenedor"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            echo -e "${WHITE}Contenedores en ejecución:${NC}"
            docker ps
            echo ""
            echo -e "${WHITE}Todos los contenedores:${NC}"
            docker ps -a
            ;;
        2)
            echo -ne "${WHITE}Nombre o ID del contenedor: ${NC}"
            read -r container
            docker start "$container" && echo -e "${GREEN}✓ Contenedor iniciado${NC}"
            log_event "DOCKER: Contenedor $container iniciado"
            ;;
        3)
            echo -ne "${WHITE}Nombre o ID del contenedor: ${NC}"
            read -r container
            docker stop "$container" && echo -e "${GREEN}✓ Contenedor detenido${NC}"
            log_event "DOCKER: Contenedor $container detenido"
            ;;
        4)
            echo -ne "${WHITE}Nombre o ID del contenedor: ${NC}"
            read -r container
            docker restart "$container" && echo -e "${GREEN}✓ Contenedor reiniciado${NC}"
            log_event "DOCKER: Contenedor $container reiniciado"
            ;;
        5)
            echo -ne "${WHITE}Nombre o ID del contenedor: ${NC}"
            read -r container
            if confirm_action "¿Eliminar contenedor $container?"; then
                docker rm -f "$container" && echo -e "${GREEN}✓ Contenedor eliminado${NC}"
                log_event "DOCKER: Contenedor $container eliminado"
            fi
            ;;
        6)
            echo -ne "${WHITE}Imagen (ej: nginx:latest): ${NC}"
            read -r image
            echo -ne "${WHITE}Nombre del contenedor: ${NC}"
            read -r name
            echo -ne "${WHITE}Puerto (ej: 8080:80) [opcional]: ${NC}"
            read -r port
            
            if [ -n "$port" ]; then
                docker run -d --name "$name" -p "$port" "$image"
            else
                docker run -d --name "$name" "$image"
            fi
            
            echo -e "${GREEN}✓ Contenedor creado${NC}"
            log_event "DOCKER: Contenedor $name creado desde $image"
            ;;
        7)
            echo -ne "${WHITE}Nombre o ID del contenedor: ${NC}"
            read -r container
            docker inspect "$container" | less
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Image management
#######################################
image_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      GESTIÓN DE IMÁGENES                                   ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Listar imágenes"
    echo -e "${WHITE}  [2]${NC} Descargar imagen (pull)"
    echo -e "${WHITE}  [3]${NC} Eliminar imagen"
    echo -e "${WHITE}  [4]${NC} Buscar imagen en Docker Hub"
    echo -e "${WHITE}  [5]${NC} Limpiar imágenes no utilizadas"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            docker images
            ;;
        2)
            echo -ne "${WHITE}Nombre de la imagen (ej: nginx:latest): ${NC}"
            read -r image
            docker pull "$image" && echo -e "${GREEN}✓ Imagen descargada${NC}"
            log_event "DOCKER: Imagen $image descargada"
            ;;
        3)
            echo -ne "${WHITE}Nombre o ID de la imagen: ${NC}"
            read -r image
            if confirm_action "¿Eliminar imagen $image?"; then
                docker rmi "$image" && echo -e "${GREEN}✓ Imagen eliminada${NC}"
                log_event "DOCKER: Imagen $image eliminada"
            fi
            ;;
        4)
            echo -ne "${WHITE}Buscar: ${NC}"
            read -r search
            docker search "$search"
            ;;
        5)
            if confirm_action "¿Eliminar imágenes no utilizadas?"; then
                docker image prune -a && echo -e "${GREEN}✓ Imágenes limpiadas${NC}"
                log_event "DOCKER: Imágenes no utilizadas eliminadas"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Docker Compose operations
#######################################
docker_compose_ops() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      DOCKER COMPOSE                                        ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if ! command -v docker-compose &>/dev/null && ! docker compose version &>/dev/null; then
        echo -e "${YELLOW}ℹ Docker Compose no está disponible${NC}"
        pause
        return
    fi
    
    echo -ne "${WHITE}Directorio del proyecto (con docker-compose.yml): ${NC}"
    read -r project_dir
    
    if [ ! -f "$project_dir/docker-compose.yml" ]; then
        echo -e "${RED}✗ No se encontró docker-compose.yml en $project_dir${NC}"
        pause
        return
    fi
    
    cd "$project_dir" || return
    
    echo ""
    echo -e "${WHITE}  [1]${NC} Iniciar servicios (up)"
    echo -e "${WHITE}  [2]${NC} Detener servicios (down)"
    echo -e "${WHITE}  [3]${NC} Ver logs"
    echo -e "${WHITE}  [4]${NC} Listar servicios"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            docker-compose up -d && echo -e "${GREEN}✓ Servicios iniciados${NC}"
            log_event "DOCKER: Docker Compose up en $project_dir"
            ;;
        2)
            docker-compose down && echo -e "${GREEN}✓ Servicios detenidos${NC}"
            log_event "DOCKER: Docker Compose down en $project_dir"
            ;;
        3)
            docker-compose logs -f
            ;;
        4)
            docker-compose ps
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Network management
#######################################
network_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      REDES DOCKER                                          ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Listar redes"
    echo -e "${WHITE}  [2]${NC} Crear red"
    echo -e "${WHITE}  [3]${NC} Eliminar red"
    echo -e "${WHITE}  [4]${NC} Inspeccionar red"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            docker network ls
            ;;
        2)
            echo -ne "${WHITE}Nombre de la red: ${NC}"
            read -r network
            docker network create "$network" && echo -e "${GREEN}✓ Red creada${NC}"
            log_event "DOCKER: Red $network creada"
            ;;
        3)
            echo -ne "${WHITE}Nombre de la red: ${NC}"
            read -r network
            docker network rm "$network" && echo -e "${GREEN}✓ Red eliminada${NC}"
            log_event "DOCKER: Red $network eliminada"
            ;;
        4)
            echo -ne "${WHITE}Nombre de la red: ${NC}"
            read -r network
            docker network inspect "$network"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Volume management
#######################################
volume_management() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    VOLÚMENES DOCKER                                        ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Listar volúmenes"
    echo -e "${WHITE}  [2]${NC} Crear volumen"
    echo -e "${WHITE}  [3]${NC} Eliminar volumen"
    echo -e "${WHITE}  [4]${NC} Limpiar volúmenes no utilizados"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            echo ""
            docker volume ls
            ;;
        2)
            echo -ne "${WHITE}Nombre del volumen: ${NC}"
            read -r volume
            docker volume create "$volume" && echo -e "${GREEN}✓ Volumen creado${NC}"
            log_event "DOCKER: Volumen $volume creado"
            ;;
        3)
            echo -ne "${WHITE}Nombre del volumen: ${NC}"
            read -r volume
            docker volume rm "$volume" && echo -e "${GREEN}✓ Volumen eliminado${NC}"
            log_event "DOCKER: Volumen $volume eliminado"
            ;;
        4)
            if confirm_action "¿Eliminar volúmenes no utilizados?"; then
                docker volume prune && echo -e "${GREEN}✓ Volúmenes limpiados${NC}"
                log_event "DOCKER: Volúmenes no utilizados eliminados"
            fi
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Docker cleanup
#######################################
docker_cleanup() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  LIMPIEZA DEL SISTEMA DOCKER                              ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}Espacio usado por Docker:${NC}"
    docker system df
    
    echo ""
    echo -e "${WHITE}  [1]${NC} Limpieza completa (contenedores, imágenes, redes, volúmenes)"
    echo -e "${WHITE}  [2]${NC} Limpiar solo contenedores detenidos"
    echo -e "${WHITE}  [3]${NC} Limpiar solo imágenes no utilizadas"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            if confirm_action "¿Realizar limpieza completa del sistema Docker?"; then
                docker system prune -a --volumes && echo -e "${GREEN}✓ Limpieza completada${NC}"
                log_event "DOCKER: Limpieza completa del sistema"
            fi
            ;;
        2)
            docker container prune && echo -e "${GREEN}✓ Contenedores limpiados${NC}"
            log_event "DOCKER: Contenedores detenidos eliminados"
            ;;
        3)
            docker image prune -a && echo -e "${GREEN}✓ Imágenes limpiadas${NC}"
            log_event "DOCKER: Imágenes no utilizadas eliminadas"
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Docker stats and logs
#######################################
docker_stats_logs() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                  ESTADÍSTICAS Y LOGS                                       ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${WHITE}  [1]${NC} Ver estadísticas en tiempo real"
    echo -e "${WHITE}  [2]${NC} Ver logs de contenedor"
    echo -e "${WHITE}  [3]${NC} Ver información del sistema Docker"
    echo -e "${WHITE}  [0]${NC} Volver"
    echo ""
    echo -ne "${CYAN}» Seleccione una opción: ${NC}"
    read -r opt
    
    case $opt in
        1)
            docker stats
            ;;
        2)
            echo -ne "${WHITE}Nombre o ID del contenedor: ${NC}"
            read -r container
            docker logs -f "$container"
            ;;
        3)
            docker info
            ;;
        0) return ;;
    esac
    
    pause
}

#######################################
# Uninstall Docker
#######################################
uninstall_docker() {
    show_header
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                      DESINSTALAR DOCKER                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    echo -e "${RED}⚠ ADVERTENCIA: Esto eliminará Docker y todos los contenedores, imágenes y volúmenes${NC}"
    echo ""
    
    if ! confirm_action "¿Está COMPLETAMENTE seguro de desinstalar Docker?"; then
        return
    fi
    
    # Stop all containers
    docker stop $(docker ps -aq) 2>/dev/null || true
    
    # Remove Docker packages
    sudo apt purge -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    sudo apt autoremove -y
    
    # Remove Docker data
    sudo rm -rf /var/lib/docker
    sudo rm -rf /var/lib/containerd
    
    echo -e "${GREEN}✓ Docker desinstalado${NC}"
    log_event "DOCKER: Docker desinstalado"
    
    pause
}
