#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal - Input Validation Library
# Provides comprehensive input validation and sanitization functions
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

#######################################
# Validates a hostname according to RFC 952/1123
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Hostname to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_hostname() {
    local hostname="$1"
    
    # Check if empty
    if [ -z "$hostname" ]; then
        echo -e "${RED}✗ Hostname cannot be empty${NC}"
        return 1
    fi
    
    # Check length (max 253 characters)
    if [ ${#hostname} -gt 253 ]; then
        echo -e "${RED}✗ Hostname too long (max 253 characters)${NC}"
        return 1
    fi
    
    # Check format: alphanumeric and hyphens, cannot start/end with hyphen
    if [[ ! "$hostname" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$ ]]; then
        echo -e "${RED}✗ Invalid hostname format${NC}"
        return 1
    fi
    
    return 0
}

#######################################
# Validates a domain name
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Domain to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_domain() {
    local domain="$1"
    
    # Check if empty
    if [ -z "$domain" ]; then
        echo -e "${RED}✗ Domain cannot be empty${NC}"
        return 1
    fi
    
    # Check length
    if [ ${#domain} -gt 253 ]; then
        echo -e "${RED}✗ Domain too long (max 253 characters)${NC}"
        return 1
    fi
    
    # Check format
    if [[ ! "$domain" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$ ]]; then
        echo -e "${RED}✗ Invalid domain format${NC}"
        return 1
    fi
    
    return 0
}

#######################################
# Validates a file or directory path
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Path to validate
#   $2 - Type: "file", "directory", or "any" (optional, default: "any")
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_path() {
    local path="$1"
    local type="${2:-any}"
    
    # Check if empty
    if [ -z "$path" ]; then
        echo -e "${RED}✗ Path cannot be empty${NC}"
        return 1
    fi
    
    # Check for dangerous characters
    if [[ "$path" =~ [[:cntrl:]] ]]; then
        echo -e "${RED}✗ Path contains control characters${NC}"
        return 1
    fi
    
    # Check for path traversal attempts
    if [[ "$path" =~ \.\./|/\.\. ]]; then
        echo -e "${RED}✗ Path traversal not allowed${NC}"
        return 1
    fi
    
    # If checking existing paths
    if [ "$type" = "file" ] && [ ! -f "$path" ]; then
        echo -e "${RED}✗ File does not exist: $path${NC}"
        return 1
    fi
    
    if [ "$type" = "directory" ] && [ ! -d "$path" ]; then
        echo -e "${RED}✗ Directory does not exist: $path${NC}"
        return 1
    fi
    
    return 0
}

#######################################
# Validates an IPv4 address
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - IP address to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_ipv4() {
    local ip="$1"
    
    # Check if empty
    if [ -z "$ip" ]; then
        echo -e "${RED}✗ IP address cannot be empty${NC}"
        return 1
    fi
    
    # Check format
    if [[ ! "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        echo -e "${RED}✗ Invalid IP address format${NC}"
        return 1
    fi
    
    # Check each octet is 0-255
    local IFS='.'
    read -ra octets <<< "$ip"
    for octet in "${octets[@]}"; do
        if [ "$octet" -gt 255 ]; then
            echo -e "${RED}✗ Invalid IP address (octet > 255)${NC}"
            return 1
        fi
    done
    
    return 0
}

#######################################
# Validates a username
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Username to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_username() {
    local username="$1"
    
    # Check if empty
    if [ -z "$username" ]; then
        echo -e "${RED}✗ Username cannot be empty${NC}"
        return 1
    fi
    
    # Check length (max 32 characters on most systems)
    if [ ${#username} -gt 32 ]; then
        echo -e "${RED}✗ Username too long (max 32 characters)${NC}"
        return 1
    fi
    
    # Check format: lowercase letters, digits, underscore, hyphen
    # Must start with lowercase letter or underscore
    if [[ ! "$username" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
        echo -e "${RED}✗ Invalid username format (use lowercase letters, digits, underscore, hyphen)${NC}"
        return 1
    fi
    
    return 0
}

#######################################
# Validates a service name
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Service name to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_service_name() {
    local service="$1"
    
    # Check if empty
    if [ -z "$service" ]; then
        echo -e "${RED}✗ Service name cannot be empty${NC}"
        return 1
    fi
    
    # Check for dangerous characters
    if [[ "$service" =~ [[:space:]\;\&\|\$\`\\] ]]; then
        echo -e "${RED}✗ Service name contains invalid characters${NC}"
        return 1
    fi
    
    # Check format: alphanumeric, dots, hyphens, underscores
    if [[ ! "$service" =~ ^[a-zA-Z0-9._-]+$ ]]; then
        echo -e "${RED}✗ Invalid service name format${NC}"
        return 1
    fi
    
    return 0
}

#######################################
# Sanitizes general text input by removing dangerous characters
# Globals:
#   None
# Arguments:
#   $1 - Input to sanitize
# Returns:
#   0 always
# Outputs:
#   Sanitized string to stdout
#######################################
sanitize_input() {
    local input="$1"
    
    # Remove control characters
    input="${input//[[:cntrl:]]/}"
    
    # Remove common shell metacharacters for safety
    input="${input//[\;\&\|\$\`\\]/}"
    
    echo "$input"
}

#######################################
# Validates a timezone string
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Timezone to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_timezone() {
    local tz="$1"
    
    # Check if empty
    if [ -z "$tz" ]; then
        echo -e "${RED}✗ Timezone cannot be empty${NC}"
        return 1
    fi
    
    # Check if timezone exists in system database
    if [ ! -f "/usr/share/zoneinfo/$tz" ]; then
        echo -e "${RED}✗ Invalid timezone: $tz${NC}"
        return 1
    fi
    
    return 0
}

#######################################
# Validates a mount point path
# Globals:
#   RED, NC (colors)
# Arguments:
#   $1 - Mount point to validate
# Returns:
#   0 if valid, 1 if invalid
# Outputs:
#   Error message to stdout if invalid
#######################################
validate_mount_point() {
    local mount_point="$1"
    
    # Check if empty
    if [ -z "$mount_point" ]; then
        echo -e "${RED}✗ Mount point cannot be empty${NC}"
        return 1
    fi
    
    # Must be absolute path
    if [[ ! "$mount_point" =~ ^/ ]]; then
        echo -e "${RED}✗ Mount point must be an absolute path${NC}"
        return 1
    fi
    
    # Check for dangerous characters
    if [[ "$mount_point" =~ [[:cntrl:]] ]]; then
        echo -e "${RED}✗ Mount point contains control characters${NC}"
        return 1
    fi
    
    return 0
}
