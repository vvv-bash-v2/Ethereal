#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - User Management Module
# Provides user creation, deletion, and management functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# User management menu and operations
# Globals:
#   CYAN, YELLOW, WHITE, GREEN, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   User management menu and results to stdout
#######################################
gestion_usuarios() {
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                      GESTIÓN DE USUARIOS                                   ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Crear nuevo usuario"
        echo -e "${WHITE}  [2]${NC} Eliminar usuario"
        echo -e "${WHITE}  [3]${NC} Bloquear usuario"
        echo -e "${WHITE}  [4]${NC} Desbloquear usuario"
        echo -e "${WHITE}  [5]${NC} Cambiar contraseña de usuario"
        echo -e "${WHITE}  [6]${NC} Añadir usuario a grupo"
        echo -e "${WHITE}  [7]${NC} Listar usuarios del sistema"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                        CREAR NUEVO USUARIO                                 ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -ne "${WHITE}Nombre del nuevo usuario: ${NC}"
                read -r username

                # Validate username
                if ! validate_username "$username"; then
                    pause
                    continue
                fi

                echo ""
                if confirm_action "¿Está seguro de crear el usuario '$username'?"; then
                    if sudo adduser "$username"; then
                        echo -e "${GREEN}✓ Usuario '$username' creado exitosamente${NC}"
                        log_event "GESTIÓN USUARIOS: Usuario '$username' creado"
                    else
                        echo -e "${RED}✗ Error al crear el usuario${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            2)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                         ELIMINAR USUARIO                                   ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -ne "${WHITE}Nombre del usuario a eliminar: ${NC}"
                read -r username

                if [ -z "$username" ]; then
                    echo -e "${RED}✗ Error: Nombre de usuario vacío${NC}"
                    pause
                    continue
                fi

                if ! id "$username" &>/dev/null; then
                    echo -e "${RED}✗ Error: El usuario '$username' no existe${NC}"
                    pause
                    continue
                fi

                echo ""
                echo -e "${RED}⚠ ADVERTENCIA: Esta acción eliminará el usuario y su directorio home${NC}"
                echo -ne "${YELLOW}¿Está COMPLETAMENTE seguro de eliminar '$username'? (s/n): ${NC}"
                read -r confirm

                if [[ "$confirm" =~ ^[Ss]$ ]]; then
                    if sudo deluser --remove-home "$username"; then
                        echo -e "${GREEN}✓ Usuario '$username' eliminado exitosamente${NC}"
                        log_event "GESTIÓN USUARIOS: Usuario '$username' eliminado"
                    else
                        echo -e "${RED}✗ Error al eliminar el usuario${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            3)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                        BLOQUEAR USUARIO                                    ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -ne "${WHITE}Nombre del usuario a bloquear: ${NC}"
                read -r username

                if [ -z "$username" ]; then
                    echo -e "${RED}✗ Error: Nombre de usuario vacío${NC}"
                    pause
                    continue
                fi

                if ! id "$username" &>/dev/null; then
                    echo -e "${RED}✗ Error: El usuario '$username' no existe${NC}"
                    pause
                    continue
                fi

                echo ""
                if confirm_action "¿Está seguro de bloquear el usuario '$username'?"; then
                    if sudo passwd -l "$username"; then
                        echo -e "${GREEN}✓ Usuario '$username' bloqueado exitosamente${NC}"
                        log_event "GESTIÓN USUARIOS: Usuario '$username' bloqueado"
                    else
                        echo -e "${RED}✗ Error al bloquear el usuario${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            4)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                       DESBLOQUEAR USUARIO                                  ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -ne "${WHITE}Nombre del usuario a desbloquear: ${NC}"
                read -r username

                if [ -z "$username" ]; then
                    echo -e "${RED}✗ Error: Nombre de usuario vacío${NC}"
                    pause
                    continue
                fi

                if ! id "$username" &>/dev/null; then
                    echo -e "${RED}✗ Error: El usuario '$username' no existe${NC}"
                    pause
                    continue
                fi

                echo ""
                if confirm_action "¿Está seguro de desbloquear el usuario '$username'?"; then
                    if sudo passwd -u "$username"; then
                        echo -e "${GREEN}✓ Usuario '$username' desbloqueado exitosamente${NC}"
                        log_event "GESTIÓN USUARIOS: Usuario '$username' desbloqueado"
                    else
                        echo -e "${RED}✗ Error al desbloquear el usuario${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            5)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                   CAMBIAR CONTRASEÑA DE USUARIO                           ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -ne "${WHITE}Nombre del usuario: ${NC}"
                read -r username

                if [ -z "$username" ]; then
                    echo -e "${RED}✗ Error: Nombre de usuario vacío${NC}"
                    pause
                    continue
                fi

                if ! id "$username" &>/dev/null; then
                    echo -e "${RED}✗ Error: El usuario '$username' no existe${NC}"
                    pause
                    continue
                fi

                echo ""
                if confirm_action "¿Está seguro de cambiar la contraseña de '$username'?"; then
                    if sudo passwd "$username"; then
                        echo -e "${GREEN}✓ Contraseña cambiada exitosamente${NC}"
                        log_event "GESTIÓN USUARIOS: Contraseña de '$username' modificada"
                    else
                        echo -e "${RED}✗ Error al cambiar la contraseña${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            6)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                    AÑADIR USUARIO A GRUPO                                  ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -ne "${WHITE}Nombre del usuario: ${NC}"
                read -r username

                if [ -z "$username" ]; then
                    echo -e "${RED}✗ Error: Nombre de usuario vacío${NC}"
                    pause
                    continue
                fi

                if ! id "$username" &>/dev/null; then
                    echo -e "${RED}✗ Error: El usuario '$username' no existe${NC}"
                    pause
                    continue
                fi

                echo -ne "${WHITE}Nombre del grupo: ${NC}"
                read -r groupname

                if [ -z "$groupname" ]; then
                    echo -e "${RED}✗ Error: Nombre de grupo vacío${NC}"
                    pause
                    continue
                fi

                if ! getent group "$groupname" &>/dev/null; then
                    echo -e "${RED}✗ Error: El grupo '$groupname' no existe${NC}"
                    pause
                    continue
                fi

                echo ""
                if confirm_action "¿Está seguro de añadir '$username' al grupo '$groupname'?"; then
                    if sudo usermod -aG "$groupname" "$username"; then
                        echo -e "${GREEN}✓ Usuario '$username' añadido al grupo '$groupname'${NC}"
                        log_event "GESTIÓN USUARIOS: Usuario '$username' añadido al grupo '$groupname'"
                    else
                        echo -e "${RED}✗ Error al añadir usuario al grupo${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            7)
                show_header
                echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
                echo -e "${CYAN}║${YELLOW}                    USUARIOS DEL SISTEMA                                    ${CYAN}║${NC}"
                echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
                echo ""
                echo -e "${WHITE}Usuarios con shell válido:${NC}"
                echo ""
                awk -F: '$7 ~ /bash|sh$/ {printf "  %-20s UID: %-6s Home: %s\n", $1, $3, $6}' /etc/passwd
                log_event "GESTIÓN USUARIOS: Lista de usuarios consultada"
                pause
                ;;
            0)
                log_event "GESTIÓN USUARIOS: Salida del módulo de gestión de usuarios"
                return
                ;;
            *)
                echo -e "${RED}✗ Opción no válida${NC}"
                sleep 1
                ;;
        esac
    done
}
