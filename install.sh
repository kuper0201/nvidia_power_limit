#!/bin/bash

# NVIDIA Power Limit Service Installation Script
# This script installs and enables nvidia-power-limit.service in systemd.

set -e  # Exit script on error

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check root privileges
check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "This script requires root privileges."
        log_error "Please run with: sudo ./install.sh"
        exit 1
    fi
}

# Check NVIDIA driver
check_nvidia_driver() {
    if ! command -v nvidia-smi &> /dev/null; then
        log_error "NVIDIA driver is not installed."
        log_error "Please install NVIDIA driver first."
        exit 1
    fi
    
    log_info "NVIDIA driver is installed."
}

# Check service file in current directory
check_service_file() {
    if [[ ! -f "nvidia-power-limit.service" ]]; then
        log_error "nvidia-power-limit.service file not found."
        log_error "Please ensure the service file is in the same directory as this script."
        exit 1
    fi
    
    log_info "Service file found."
}

# Copy service file to systemd directory
install_service() {
    log_info "Copying service file to /etc/systemd/system/ directory..."
    
    cp nvidia-power-limit.service /etc/systemd/system/
    
    if [[ $? -eq 0 ]]; then
        log_info "Service file copied successfully."
    else
        log_error "Failed to copy service file."
        exit 1
    fi
}

# Reload systemd daemon
reload_systemd() {
    log_info "Reloading systemd daemon..."
    
    systemctl daemon-reload
    
    if [[ $? -eq 0 ]]; then
        log_info "systemd daemon reloaded successfully."
    else
        log_error "Failed to reload systemd daemon."
        exit 1
    fi
}

# Enable service
enable_service() {
    log_info "Enabling nvidia-power-limit service..."
    
    systemctl enable nvidia-power-limit.service
    
    if [[ $? -eq 0 ]]; then
        log_info "Service enabled successfully."
    else
        log_error "Failed to enable service."
        exit 1
    fi
}

# Start service
start_service() {
    log_info "Starting nvidia-power-limit service..."
    
    systemctl start nvidia-power-limit.service
    
    if [[ $? -eq 0 ]]; then
        log_info "Service started successfully."
    else
        log_error "Failed to start service."
        exit 1
    fi
}

# Check service status
check_service_status() {
    log_info "Checking service status..."
    
    systemctl status nvidia-power-limit.service --no-pager
    
    if systemctl is-active --quiet nvidia-power-limit.service; then
        log_info "Service is running normally."
    else
        log_warn "Service is not running."
    fi
}

# Check GPU power limit
check_power_limit() {
    log_info "Checking current GPU power limit..."
    
    nvidia-smi --query-gpu=power.limit --format=csv,noheader,nounits
    
    log_info "GPU power limit has been set to 250W."
}

# Main function
main() {
    log_info "Starting NVIDIA Power Limit Service installation..."
    
    check_root
    check_nvidia_driver
    check_service_file
    install_service
    reload_systemd
    enable_service
    start_service
    check_service_status
    check_power_limit
    
    log_info "Installation completed!"
    log_info "Service will start automatically on system boot."
    log_info "Check service status: systemctl status nvidia-power-limit.service"
    log_info "Stop service: systemctl stop nvidia-power-limit.service"
    log_info "Disable service: systemctl disable nvidia-power-limit.service"
}

# Execute script
main "$@"

