#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Core Utilities Library
# Provides logging, UI utilities, and common helper functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Creates log directory if it doesn't exist
# Globals:
#   LOG_DIR - Directory for log files
# Arguments:
#   None
# Returns:
#   0 on success
#######################################
setup_logging() {
    if [ ! -d "$LOG_DIR" ]; then
        sudo mkdir -p "$LOG_DIR" 2>/dev/null
        sudo chmod 755 "$LOG_DIR" 2>/dev/null
    fi
    if [ ! -f "$LOG_FILE" ]; then
        sudo touch "$LOG_FILE" 2>/dev/null
        sudo chmod 644 "$LOG_FILE" 2>/dev/null
    fi
}

#######################################
# Logs an event to the log file
# Globals:
#   LOG_FILE - Path to log file
# Arguments:
#   $1 - Event message to log
# Returns:
#   0 on success
# Outputs:
#   Appends log entry to LOG_FILE
#######################################
log_event() {
    local event="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local username=$(whoami)
    echo "[$timestamp] [USER: $username] $event" | sudo tee -a "$LOG_FILE" > /dev/null 2>&1
}

#######################################
# Displays a loading animation
# Globals:
#   CYAN, MAGENTA, NC (colors)
# Arguments:
#   $1 - Message to display
#   $2 - Duration between dots (seconds)
# Returns:
#   0 on success
# Outputs:
#   Animated loading message to stdout
#######################################
loading_animation() {
    local message="$1"
    local duration="$2"
    echo -ne "${CYAN}${message}${NC}"
    for i in {1..3}; do
        echo -ne "${MAGENTA}.${NC}"
        sleep "$duration"
    done
    echo ""
}

#######################################
# Pauses execution and waits for user to press ENTER
# Globals:
#   YELLOW, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Prompt message to stdout
#######################################
pause() {
    echo ""
    echo -ne "${YELLOW}» Presiona ENTER para continuar...${NC}"
    read -r
}

#######################################
# Clears the screen with color effect
# Globals:
#   CYAN (color)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Clears terminal screen
#######################################
clear_screen() {
    clear
    echo -e "${CYAN}"
}

#######################################
# Displays the main header with ASCII art
# Globals:
#   CYAN, WHITE, NC (colors)
# Arguments:
#   None
# Returns:
#   0 on success
# Outputs:
#   Header to stdout
#######################################
show_header() {
    clear_screen
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${CYAN}  ███████╗████████╗██╗  ██╗███████╗██████╗ ███████╗ █████╗ ██╗         ${CYAN}║${NC}"
    echo -e "${CYAN}║${CYAN}  ██╔════╝╚══██╔══╝██║  ██║██╔════╝██╔══██╗██╔════╝██╔══██╗██║         ${CYAN}║${NC}"
    echo -e "${CYAN}║${CYAN}  █████╗     ██║   ███████║█████╗  ██████╔╝█████╗  ███████║██║         ${CYAN}║${NC}"
    echo -e "${CYAN}║${CYAN}  ██╔══╝     ██║   ██╔══██║██╔══╝  ██╔══██╗██╔══╝  ██╔══██║██║         ${CYAN}║${NC}"
    echo -e "${CYAN}║${CYAN}  ███████╗   ██║   ██║  ██║███████╗██║  ██║███████╗██║  ██║███████╗    ${CYAN}║${NC}"
    echo -e "${CYAN}║${CYAN}  ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚══════╝    ${CYAN}║${NC}"
    echo -e "${CYAN}╠═══════════════════════════════════════════════════════════════════════════╣${NC}"
    echo -e "${CYAN}║${WHITE}  Developed by: Alejandro Pérez López (!98Blessedg.)                       ${CYAN}║${NC}"
    echo -e "${CYAN}║${WHITE}         Sistema de Administración y Soporte Técnico v1.0.0           ${CYAN}║${NC}"
    echo -e "${CYAN}║${WHITE}              Compatible con Debian/Ubuntu/APT Systems                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

#######################################
# Prompts user for confirmation
# Globals:
#   YELLOW, NC (colors)
# Arguments:
#   $1 - Prompt message
# Returns:
#   0 if user confirms (s/S), 1 otherwise
# Outputs:
#   Prompt to stdout
#######################################
confirm_action() {
    local prompt="$1"
    local response
    echo -ne "${YELLOW}$prompt (s/n): ${NC}"
    read -r response
    [[ "$response" =~ ^[Ss]$ ]]
}

#######################################
# Displays error message and exits
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Error message
#   $2 - Exit code (optional, default: 1)
# Returns:
#   Does not return (exits)
# Outputs:
#   Error message to stderr
#######################################
die() {
    echo -e "${RED}✗ Error: $1${NC}" >&2
    log_event "ERROR: $1"
    exit "${2:-1}"
}

#######################################
# Executes a command with error handling
# Globals:
#   GREEN, RED, NC (colors)
# Arguments:
#   $1 - Command to execute
#   $2 - Success message (optional)
#   $3 - Error message (optional)
# Returns:
#   0 on success, 1 on failure
# Outputs:
#   Success or error message to stdout
#######################################
safe_exec() {
    local cmd="$1"
    local success_msg="${2:-}"
    local error_msg="${3:-}"
    
    if eval "$cmd"; then
        [ -n "$success_msg" ] && echo -e "${GREEN}✓ $success_msg${NC}"
        return 0
    else
        local exit_code=$?
        [ -n "$error_msg" ] && echo -e "${RED}✗ $error_msg${NC}"
        log_event "COMMAND FAILED: $cmd (exit code: $exit_code)"
        return 1
    fi
}

#######################################
# Error handler for trap
# Globals:
#   RED, NC (colors)
#   LOG_FILE
# Arguments:
#   $1 - Line number where error occurred
#   $2 - Bash line number
#   $3 - Last command executed
#   $4 - Error code
# Returns:
#   Does not return (exits)
# Outputs:
#   Error message to stderr and log file
#######################################
error_handler() {
    local line_no=$1
    local bash_lineno=$2
    local last_command=$3
    local error_code=$4
    
    log_event "ERROR: Command '$last_command' failed at line $line_no with exit code $error_code"
    echo -e "${RED}✗ An error occurred. Check logs at $LOG_FILE${NC}" >&2
    exit "$error_code"
}

#######################################
# Validates configuration variables
# Globals:
#   LOG_DIR, LOG_FILE, MAX_AUTH_ATTEMPTS
# Arguments:
#   None
# Returns:
#   0 if valid, exits on error
#######################################
validate_config() {
    # Check required variables
    local required_vars=("LOG_DIR" "LOG_FILE" "MAX_AUTH_ATTEMPTS")
    
    for var in "${required_vars[@]}"; do
        if [ -z "${!var:-}" ]; then
            die "Required configuration variable missing: $var"
        fi
    done
    
    # Validate numeric values
    if ! [[ "$MAX_AUTH_ATTEMPTS" =~ ^[0-9]+$ ]]; then
        die "MAX_AUTH_ATTEMPTS must be a number"
    fi
    
    if [ "$MAX_AUTH_ATTEMPTS" -lt 1 ] || [ "$MAX_AUTH_ATTEMPTS" -gt 10 ]; then
        die "MAX_AUTH_ATTEMPTS must be between 1 and 10"
    fi
}

#######################################
# Creates a secure temporary file
# Globals:
#   None
# Arguments:
#   $1 - Optional prefix for temp file
# Returns:
#   0 on success
# Outputs:
#   Path to temporary file to stdout
#######################################
create_secure_temp() {
    local prefix="${1:-ethereal}"
    local temp_file
    
    # Create temp file with secure permissions
    temp_file=$(mktemp "/tmp/${prefix}.XXXXXXXXXX")
    chmod 600 "$temp_file"
    
    echo "$temp_file"
}

#######################################
# Securely deletes a file using shred
# Globals:
#   None
# Arguments:
#   $1 - File to delete
# Returns:
#   0 on success
#######################################
secure_delete() {
    local file="$1"
    
    if [ -f "$file" ]; then
        shred -u "$file" 2>/dev/null || rm -f "$file"
    fi
}
