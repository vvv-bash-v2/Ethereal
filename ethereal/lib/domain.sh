#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Domain and Shared Storage Module
# Provides domain joining/leaving and network share mounting functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Domain and shared storage menu and operations
# Globals:
#   CYAN, YELLOW, WHITE, GREEN, RED, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Domain/share menu and results to stdout
#######################################
dominio_y_compartido() {
    # Set up cleanup trap for credential files
    local creds_file=""
    trap 'secure_delete "$creds_file"' RETURN
    
    while true; do
        show_header
        echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${YELLOW}                DOMINIO (REALM) Y ALMACENAMIENTO COMPARTIDO                ${CYAN}║${NC}"
        echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}  [1]${NC} Descubrir dominio (realm discover)"
        echo -e "${WHITE}  [2]${NC} Listar dominios / información local (realm list)"
        echo -e "${WHITE}  [3]${NC} Unirse a un dominio (realm join)"
        echo -e "${WHITE}  [4]${NC} Salir de un dominio (realm leave)"
        echo -e "${WHITE}  [5]${NC} Mostrar montajes CIFS/NFS actuales"
        echo -e "${WHITE}  [6]${NC} Montar carpeta compartida (CIFS/NFS)"
        echo -e "${WHITE}  [7]${NC} Desmontar carpeta compartida (umount)"
        echo -e "${WHITE}  [0]${NC} Volver al menú principal"
        echo ""
        echo -ne "${CYAN}» Seleccione una opción: ${NC}"
        read -r opcion

        case $opcion in
            1)
                show_header
                if ! command -v realm &>/dev/null; then
                    echo -e "${YELLOW}ℹ 'realm' no está instalado. Para instalar: sudo apt install realmd sssd adcli -y${NC}"
                    pause
                    continue
                fi
                echo -ne "Dominio a descubrir (ej: example.com): ${NC}"
                read -r domain
                
                # Validate domain
                if ! validate_domain "$domain"; then
                    pause
                    continue
                fi
                
                echo -e "${WHITE}Descubriendo $domain...${NC}"
                sudo realm discover "$domain" || echo -e "${RED}✗ Error o no encontrado${NC}"
                log_event "DOMINIO: realm discover $domain"
                pause
                ;;
            2)
                show_header
                if ! command -v realm &>/dev/null; then
                    echo -e "${YELLOW}ℹ 'realm' no está instalado${NC}"
                    pause
                    continue
                fi
                echo -e "${WHITE}Listado de dominios e información local:${NC}"
                sudo realm list || echo -e "${YELLOW}No hay dominio configurado o se produjo un error${NC}"
                log_event "DOMINIO: realm list"
                pause
                ;;
            3)
                show_header
                echo -e "${YELLOW}Unirse a un dominio (realm join). Requiere paquete 'realmd' instalado.${NC}"
                if ! command -v realm &>/dev/null; then
                    echo -e "${YELLOW}ℹ 'realm' no está instalado. Para instalar: sudo apt install realmd sssd adcli samba-common-bin -y${NC}"
                    pause
                    continue
                fi
                echo -ne "Dominio (ej: example.com): ${NC}"
                read -r domain
                
                # Validate domain
                if ! validate_domain "$domain"; then
                    pause
                    continue
                fi
                
                echo -ne "Usuario con privilegios para unir (ej: admin) (dejar vacío para prompt): ${NC}"
                read -r domain_user
                
                if confirm_action "¿Desea proceder a unir este equipo al dominio '$domain'?"; then
                    log_event "DOMINIO: Intentando unir al dominio $domain con usuario $domain_user"
                    if [ -z "$domain_user" ]; then
                        sudo realm join "$domain" && echo -e "${GREEN}✓ Unión al dominio completada${NC}" || echo -e "${RED}✗ Error uniendo al dominio${NC}"
                    else
                        sudo realm join -U "$domain_user" "$domain" && echo -e "${GREEN}✓ Unión al dominio completada${NC}" || echo -e "${RED}✗ Error uniendo al dominio${NC}"
                    fi
                    log_event "DOMINIO: Operación de unión finalizada"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            4)
                show_header
                echo -e "${YELLOW}Salir de dominio (realm leave).${NC}"
                if ! command -v realm &>/dev/null; then
                    echo -e "${YELLOW}ℹ 'realm' no está instalado en este sistema${NC}"
                    pause
                    continue
                fi
                echo -ne "Dominio a abandonar (ej: example.com): ${NC}"
                read -r domain
                
                # Validate domain
                if ! validate_domain "$domain"; then
                    pause
                    continue
                fi
                
                if confirm_action "¿Está seguro de dejar el dominio '$domain'?"; then
                    sudo realm leave "$domain" && echo -e "${GREEN}✓ Salida del dominio completada${NC}" || echo -e "${RED}✗ Error al abandonar el dominio${NC}"
                    log_event "DOMINIO: Salida del dominio $domain"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            5)
                show_header
                echo -e "${WHITE}Montajes CIFS/NFS actuales:${NC}"
                mount | grep -E 'type (cifs|nfs)| cifs | nfs ' -i || echo -e "  ${YELLOW}No se encontraron montajes CIFS/NFS${NC}"
                echo ""
                echo -e "${WHITE}/proc/mounts:${NC}"
                grep -E 'cifs|nfs' /proc/mounts || true
                log_event "COMPARTIDO: Mostrar montajes actuales"
                pause
                ;;
            6)
                show_header
                echo -e "${YELLOW}Montar carpeta compartida (CIFS/NFS).${NC}"
                echo -ne "Ruta remota (ej: //server/share o servidor:/export/share): ${NC}"
                read -r remote
                echo -ne "Punto de montaje local (ej: /mnt/share): ${NC}"
                read -r mountpoint
                
                # Validate inputs
                if [ -z "$remote" ] || [ -z "$mountpoint" ]; then
                    echo -e "${RED}✗ Ruta remota o punto de montaje vacío${NC}"
                    pause
                    continue
                fi
                
                # Validate mount point
                if ! validate_mount_point "$mountpoint"; then
                    pause
                    continue
                fi
                
                echo -ne "Tipo (cifs/nfs) [auto]: ${NC}"
                read -r fstype
                fstype=${fstype:-auto}
                
                if [ ! -d "$mountpoint" ]; then
                    echo -e "${YELLOW}Creando punto de montaje $mountpoint${NC}"
                    sudo mkdir -p "$mountpoint"
                    sudo chmod 755 "$mountpoint"
                fi

                echo -ne "¿Requiere credenciales? (s/n): ${NC}"
                read -r needcreds
                
                if [[ "$needcreds" =~ ^[Ss]$ ]]; then
                    echo -ne "Usuario (para credenciales): ${NC}"
                    read -r cred_user
                    echo -ne "Dominio o workgroup (opcional): ${NC}"
                    read -r cred_domain
                    echo -ne "Contraseña (se ocultará): ${NC}"
                    read -rs cred_pass
                    echo ""

                    # Create secure temporary credentials file
                    creds_file=$(create_secure_temp "ethereal_creds")
                    {
                        echo "username=$cred_user"
                        if [ -n "$cred_domain" ]; then
                            echo "domain=$cred_domain"
                        fi
                        echo "password=$cred_pass"
                    } > "$creds_file"
                fi

                echo -ne "¿Agregar entrada a /etc/fstab para montaje persistente? (s/n): ${NC}"
                read -r addfstab

                if confirm_action "¿Desea proceder a montar '$remote' en '$mountpoint'?"; then
                    if [ "$fstype" = "cifs" ] || echo "$remote" | grep -q '^//' ; then
                        if [ -n "$creds_file" ]; then
                            sudo mount -t cifs -o credentials="$creds_file",rw "$remote" "$mountpoint" || sudo mount "$remote" "$mountpoint"
                        else
                            sudo mount -t cifs "$remote" "$mountpoint" || sudo mount "$remote" "$mountpoint"
                        fi
                    else
                        sudo mount -t "$fstype" "$remote" "$mountpoint" || sudo mount "$remote" "$mountpoint"
                    fi

                    if [ $? -eq 0 ]; then
                        echo -e "${GREEN}✓ Montado correctamente${NC}"
                        log_event "COMPARTIDO: Montado $remote en $mountpoint (fstype:$fstype)"

                        if [[ "$addfstab" =~ ^[Ss]$ ]]; then
                            echo -e "${YELLOW}Agregando entrada a /etc/fstab (se creará una copia de seguridad).${NC}"
                            sudo cp /etc/fstab /etc/fstab.ethereal.bak || true
                            # minimal fstab options; for CIFS include credentials if used
                            if [ -n "$creds_file" ]; then
                                fstab_opts="_netdev,credentials=$creds_file,uid=$(id -u),gid=$(id -g),rw"
                            else
                                fstab_opts="_netdev,rw"
                            fi
                            sudo bash -c "echo '$remote $mountpoint $fstype $fstab_opts 0 0' >> /etc/fstab"
                            echo -e "${GREEN}✓ Entrada añadida a /etc/fstab${NC}"
                            log_event "COMPARTIDO: Añadida entrada fstab para $remote -> $mountpoint"
                        fi
                    else
                        echo -e "${RED}✗ Error al montar${NC}"
                    fi
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi

                # cleanup temp credentials file if exists and not persisted to /etc/fstab
                if [ -n "$creds_file" ] && [[ ! "$addfstab" =~ ^[Ss]$ ]]; then
                    secure_delete "$creds_file"
                    creds_file=""
                fi

                pause
                ;;
            7)
                show_header
                echo -e "${YELLOW}Desmontar carpeta compartida.${NC}"
                echo -ne "Punto de montaje o ruta (ej: /mnt/share o //server/share): ${NC}"
                read -r target
                if [ -z "$target" ]; then
                    echo -e "${RED}✗ Entrada vacía${NC}"
                    pause
                    continue
                fi
                
                if confirm_action "¿Desea proceder a desmontar '$target'?"; then
                    sudo umount "$target" && echo -e "${GREEN}✓ Desmontado correctamente${NC}" || echo -e "${RED}✗ Error al desmontar${NC}"
                    log_event "COMPARTIDO: Desmontado $target"
                else
                    echo -e "${YELLOW}Operación cancelada${NC}"
                fi
                pause
                ;;
            0)
                log_event "DOMINIO/COMPARTIDO: Salida del módulo"
                return
                ;;
            *)
                echo -e "${RED}✗ Opción no válida${NC}"
                sleep 1
                ;;
        esac
    done
}
