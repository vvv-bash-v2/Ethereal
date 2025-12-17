#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
#  ███████╗████████╗██╗  ██╗███████╗██████╗ ███████╗ █████╗ ██╗     
#  ██╔════╝╚══██╔══╝██║  ██║██╔════╝██╔══██╗██╔════╝██╔══██╗██║     
#  █████╗     ██║   ███████║█████╗  ██████╔╝█████╗  ███████║██║     
#  ██╔══╝     ██║   ██╔══██║██╔══╝  ██╔══██╗██╔══╝  ██╔══██║██║     
#  ███████╗   ██║   ██║  ██║███████╗██║  ██║███████╗██║  ██║███████╗
#  ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚══════╝
#
#  Sistema de Administración y Soporte Técnico para Linux
#  Versión: 2.0.0 (Refactored)
#  Compatible con: Debian, Ubuntu y derivados basados en APT
#  Autor: Ethereal Linux Support
#  Developed by: Alejandro Pérez López (!98Blessedg.)
#═══════════════════════════════════════════════════════════════════════════════

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ CONFIGURATION AND PATH DETECTION                                            │
# └─────────────────────────────────────────────────────────────────────────────┘

# Detect script directory (works in both dev and installed locations)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"

# Determine if running from installed location or development
if [ "$SCRIPT_DIR" = "/usr/local/bin" ] || [ "$SCRIPT_NAME" = "ethereal" ]; then
    # Installed location
    LIB_DIR="/usr/local/lib/ethereal"
    ETC_DIR="/etc/ethereal"
else
    # Development location
    LIB_DIR="$SCRIPT_DIR/lib"
    ETC_DIR="$SCRIPT_DIR/config"
fi

# Logging configuration (with defaults)
LOG_DIR="${LOG_DIR:-/var/log/ethereal}"
LOG_FILE="${LOG_FILE:-$LOG_DIR/ethereal.log}"

# Color configuration (with defaults)
CYAN="${CYAN:-\033[0;36m}"
MAGENTA="${MAGENTA:-\033[0;35m}"
GREEN="${GREEN:-\033[0;32m}"
RED="${RED:-\033[0;31m}"
YELLOW="${YELLOW:-\033[1;33m}"
WHITE="${WHITE:-\033[1;37m}"
BLUE="${BLUE:-\033[0;34m}"
NC="${NC:-\033[0m}"  # No Color

# Authentication configuration (with defaults)
MAX_AUTH_ATTEMPTS="${MAX_AUTH_ATTEMPTS:-3}"

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ LOAD CONFIGURATION FILES                                                    │
# └─────────────────────────────────────────────────────────────────────────────┘

# Load main configuration if exists
if [ -f "$ETC_DIR/ethereal.conf" ]; then
    # shellcheck source=/dev/null
    source "$ETC_DIR/ethereal.conf"
fi

# Load color configuration if exists
if [ -f "$ETC_DIR/colors.conf" ]; then
    # shellcheck source=/dev/null
    source "$ETC_DIR/colors.conf"
fi

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ MODULE LOADING SYSTEM                                                       │
# └─────────────────────────────────────────────────────────────────────────────┘

#######################################
# Loads a library module
# Globals:
#   LIB_DIR - Directory containing library files
#   RED, NC (colors)
# Arguments:
#   $1 - Module name (without .sh extension)
# Returns:
#   0 on success, exits on failure
#######################################
load_module() {
    local module="$1"
    local module_path="$LIB_DIR/${module}.sh"
    
    if [ -f "$module_path" ]; then
        # shellcheck source=/dev/null
        source "$module_path"
    else
        echo -e "${RED}✗ Error: Required module not found: $module${NC}" >&2
        echo -e "${RED}  Expected location: $module_path${NC}" >&2
        exit 1
    fi
}

# Load all required modules in dependency order
echo -e "${CYAN}Loading Ethereal modules...${NC}"

# Multi-distro support modules (v2.0) - Load first
load_module "distro"
load_module "package"

# Core modules (no dependencies)
load_module "validation"
load_module "core"

# Feature modules (depend on core)
load_module "auth"
load_module "ui"
load_module "diagnostics"
load_module "network"
load_module "storage"

# New feature modules (v2.0)
load_module "performance"
load_module "logs"
load_module "security"
load_module "backup"
load_module "docker"
load_module "automation"
load_module "database"
load_module "reporting"

# Check if additional modules exist (they may not be created yet in transition)
for optional_module in users maintenance monitoring domain sysadmin; do
    if [ -f "$LIB_DIR/${optional_module}.sh" ]; then
        load_module "$optional_module"
    else
        echo -e "${YELLOW}⚠ Optional module not found: $optional_module (will use legacy functions)${NC}"
    fi
done

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ LEGACY FUNCTION STUBS (for modules not yet extracted)                      │
# └─────────────────────────────────────────────────────────────────────────────┘

# These will be removed once all modules are created
# For now, they source from the original locations if modules don't exist

if ! command -v gestion_usuarios &> /dev/null; then
    echo -e "${YELLOW}⚠ Using legacy user management functions${NC}"
fi

if ! command -v mantenimiento &> /dev/null; then
    echo -e "${YELLOW}⚠ Using legacy maintenance functions${NC}"
fi

if ! command -v herramientas_monitoreo &> /dev/null; then
    echo -e "${YELLOW}⚠ Using legacy monitoring functions${NC}"
fi

if ! command -v dominio_y_compartido &> /dev/null; then
    echo -e "${YELLOW}⚠ Using legacy domain functions${NC}"
fi

if ! command -v operaciones_sysadmin &> /dev/null; then
    echo -e "${YELLOW}⚠ Using legacy sysadmin functions${NC}"
fi

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ ERROR HANDLING                                                              │
# └─────────────────────────────────────────────────────────────────────────────┘

# Set up error trap (defined in core.sh)
trap 'error_handler ${LINENO} ${BASH_LINENO} "$BASH_COMMAND" $?' ERR

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ MAIN FUNCTION                                                               │
# └─────────────────────────────────────────────────────────────────────────────┘

#######################################
# Main entry point for Ethereal
# Globals:
#   All configuration variables
# Arguments:
#   $@ - Command line arguments
# Returns:
#   0 on success, non-zero on error
#######################################
main() {
    # Parse command line arguments
    case "${1:-}" in
        --version|-v)
            echo "Ethereal v2.0.0 (Refactored)"
            echo "Sistema de Administración y Soporte Técnico"
            echo "Compatible con Debian/Ubuntu/APT Systems"
            exit 0
            ;;
        --help|-h)
            echo "Ethereal - Sistema de Administración y Soporte Técnico"
            echo ""
            echo "Usage: ethereal [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --version, -v    Show version information"
            echo "  --help, -h       Show this help message"
            echo ""
            echo "Run without arguments to start the interactive menu."
            exit 0
            ;;
        "")
            # No arguments - normal operation
            ;;
        *)
            echo -e "${RED}✗ Unknown option: $1${NC}" >&2
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
    
    # Verify Bash is being used
    if [ -z "$BASH_VERSION" ]; then
        die "This script requires Bash"
    fi
    
    # Validate configuration
    validate_config
    
    # Set up logging
    setup_logging
    
    # Log startup
    log_event "SISTEMA: Inicio del programa Ethereal v2.0.0 (Refactored)"
    
    # Authenticate user
    authenticate
    
    # Show main menu
    menu_principal
}

# ┌─────────────────────────────────────────────────────────────────────────────┐
# │ SCRIPT EXECUTION                                                            │
# └─────────────────────────────────────────────────────────────────────────────┘

# Only run main if script is executed directly (not sourced)
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
