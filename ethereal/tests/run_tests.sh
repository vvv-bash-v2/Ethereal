#!/bin/bash

#═══════════════════════════════════════════════════════════════════════════════
# Ethereal Test Suite
# Comprehensive testing for all modules and features
#═══════════════════════════════════════════════════════════════════════════════

set -euo pipefail

# Colors for test output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

#######################################
# Print test result
#######################################
print_result() {
    local test_name="$1"
    local result="$2"
    
    ((TESTS_RUN++))
    
    if [ "$result" = "PASS" ]; then
        echo -e "${GREEN}✓${NC} $test_name"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC} $test_name"
        ((TESTS_FAILED++))
    fi
}

#######################################
# Test module loading
#######################################
test_module_loading() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}MODULE LOADING TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    local modules=(
        "validation" "core" "auth" "ui" "diagnostics" "network" "storage"
        "users" "maintenance" "monitoring" "domain" "sysadmin"
        "security" "performance" "backup" "docker" "automation"
        "reporting" "database" "logs"
    )
    
    for module in "${modules[@]}"; do
        if [ -f "$PROJECT_ROOT/lib/${module}.sh" ]; then
            print_result "Module exists: lib/${module}.sh" "PASS"
        else
            print_result "Module exists: lib/${module}.sh" "FAIL"
        fi
    done
}

#######################################
# Test configuration files
#######################################
test_configuration() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}CONFIGURATION TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ -f "$PROJECT_ROOT/config/ethereal.conf" ]; then
        print_result "Configuration file exists" "PASS"
        
        # Check for required settings
        if grep -q "VERSION=" "$PROJECT_ROOT/config/ethereal.conf"; then
            print_result "VERSION setting present" "PASS"
        else
            print_result "VERSION setting present" "FAIL"
        fi
        
        if grep -q "BACKUP_DIR=" "$PROJECT_ROOT/config/ethereal.conf"; then
            print_result "BACKUP_DIR setting present" "PASS"
        else
            print_result "BACKUP_DIR setting present" "FAIL"
        fi
    else
        print_result "Configuration file exists" "FAIL"
    fi
    
    if [ -f "$PROJECT_ROOT/config/colors.conf" ]; then
        print_result "Colors configuration exists" "PASS"
    else
        print_result "Colors configuration exists" "FAIL"
    fi
}

#######################################
# Test main script
#######################################
test_main_script() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}MAIN SCRIPT TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ -f "$PROJECT_ROOT/ethereal.sh" ]; then
        print_result "Main script exists" "PASS"
        
        # Check if script is executable
        if [ -x "$PROJECT_ROOT/ethereal.sh" ]; then
            print_result "Main script is executable" "PASS"
        else
            print_result "Main script is executable" "FAIL"
        fi
        
        # Check for shebang
        if head -1 "$PROJECT_ROOT/ethereal.sh" | grep -q "#!/bin/bash"; then
            print_result "Correct shebang present" "PASS"
        else
            print_result "Correct shebang present" "FAIL"
        fi
    else
        print_result "Main script exists" "FAIL"
    fi
}

#######################################
# Test syntax
#######################################
test_syntax() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}SYNTAX TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    # Test main script
    if bash -n "$PROJECT_ROOT/ethereal.sh" 2>/dev/null; then
        print_result "Main script syntax valid" "PASS"
    else
        print_result "Main script syntax valid" "FAIL"
    fi
    
    # Test all module files
    for module_file in "$PROJECT_ROOT/lib/"*.sh; do
        if [ -f "$module_file" ]; then
            local module_name=$(basename "$module_file")
            if bash -n "$module_file" 2>/dev/null; then
                print_result "Syntax valid: $module_name" "PASS"
            else
                print_result "Syntax valid: $module_name" "FAIL"
            fi
        fi
    done
}

#######################################
# Test directory structure
#######################################
test_directory_structure() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}DIRECTORY STRUCTURE TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    local required_dirs=("lib" "config" "install" "tests")
    
    for dir in "${required_dirs[@]}"; do
        if [ -d "$PROJECT_ROOT/$dir" ]; then
            print_result "Directory exists: $dir" "PASS"
        else
            print_result "Directory exists: $dir" "FAIL"
        fi
    done
}

#######################################
# Test installer
#######################################
test_installer() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}INSTALLER TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ -f "$PROJECT_ROOT/install/install.sh" ]; then
        print_result "Installer script exists" "PASS"
        
        if bash -n "$PROJECT_ROOT/install/install.sh" 2>/dev/null; then
            print_result "Installer syntax valid" "PASS"
        else
            print_result "Installer syntax valid" "FAIL"
        fi
    else
        print_result "Installer script exists" "FAIL"
    fi
}

#######################################
# Test documentation
#######################################
test_documentation() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}DOCUMENTATION TESTS${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    
    if [ -f "$PROJECT_ROOT/README.md" ]; then
        print_result "README.md exists" "PASS"
        
        # Check for required sections
        if grep -q "## Features" "$PROJECT_ROOT/README.md"; then
            print_result "Features section present" "PASS"
        else
            print_result "Features section present" "FAIL"
        fi
        
        if grep -q "## Installation" "$PROJECT_ROOT/README.md"; then
            print_result "Installation section present" "PASS"
        else
            print_result "Installation section present" "FAIL"
        fi
    else
        print_result "README.md exists" "FAIL"
    fi
}

#######################################
# Main test runner
#######################################
main() {
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${YELLOW}                    ETHEREAL TEST SUITE v2.5                               ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${NC}"
    
    # Run all tests
    test_directory_structure
    test_configuration
    test_main_script
    test_module_loading
    test_syntax
    test_installer
    test_documentation
    
    # Print summary
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}TEST SUMMARY${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "Total tests run: ${CYAN}$TESTS_RUN${NC}"
    echo -e "Tests passed: ${GREEN}$TESTS_PASSED${NC}"
    echo -e "Tests failed: ${RED}$TESTS_FAILED${NC}"
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "\n${GREEN}✓ ALL TESTS PASSED${NC}"
        exit 0
    else
        echo -e "\n${RED}✗ SOME TESTS FAILED${NC}"
        exit 1
    fi
}

# Run tests
main "$@"
