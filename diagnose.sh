#!/bin/bash

# MiniVault System Diagnostic Script
# Detects system capabilities for AI model deployment

set -e


LOG_FILE="system_report.log"

# Initialize log file
echo "{\"level\": \"INFO\", \"component\": \"diagnostic\", \"message\": \"Starting system diagnostic\"}" > "$LOG_FILE"

# Function to log messages
log_message() {
    local level=$1
    local component=$2
    local message=$3
    echo "{\"level\": \"$level\", \"component\": \"$component\", \"message\": \"$message\"}" >> "$LOG_FILE"
}

# Function to check command existence
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check OS version
log_message "INFO" "diagnostic" "Checking operating system"
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_INFO="$NAME $VERSION"
    log_message "INFO" "diagnostic" "OS detected: $OS_INFO"
else
    OS_INFO="Unknown"
    log_message "WARN" "diagnostic" "Could not determine OS version"
fi

# Check NVIDIA GPU and drivers
log_message "INFO" "diagnostic" "Checking NVIDIA GPU and drivers"
if command_exists nvidia-smi; then
    log_message "INFO" "diagnostic" "nvidia-smi found, checking GPU status"
    
    # Try to get GPU information
    if nvidia-smi --list-gpus >/dev/null 2>&1; then
        GPU_COUNT=$(nvidia-smi --list-gpus | wc -l)
        DRIVER_VERSION=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader,nounits | head -1 2>/dev/null || echo "Unknown")
        
        log_message "INFO" "diagnostic" "NVIDIA GPU detected: $GPU_COUNT GPU(s), Driver: $DRIVER_VERSION"
        
        # Get GPU details, ignoring warnings
        nvidia-smi --query-gpu=name,memory.total,memory.free --format=csv,noheader 2>/dev/null | while IFS=, read -r name total free; do
            log_message "INFO" "diagnostic" "GPU: $name, Memory: $total (Free: $free)"
        done
    else
        log_message "WARN" "diagnostic" "nvidia-smi failed to execute - GPU may not be available or accessible"
        log_message "INFO" "diagnostic" "System will run in CPU-only mode"
    fi
else
    log_message "WARN" "diagnostic" "nvidia-smi not found - no NVIDIA GPU detected"
fi

# Check Docker installation
log_message "INFO" "diagnostic" "Checking Docker installation"
if command_exists docker; then
    DOCKER_VERSION=$(docker --version)
    log_message "INFO" "diagnostic" "Docker found: $DOCKER_VERSION"
    
    # Check if Docker daemon is running
    if docker info >/dev/null 2>&1; then
        log_message "INFO" "diagnostic" "Docker daemon is running"
    else
        log_message "ERROR" "diagnostic" "Docker daemon is not running"
        exit 1
    fi
else
    log_message "ERROR" "diagnostic" "Docker not found - required for container deployment"
    exit 1
fi

# Check CUDA toolkit
log_message "INFO" "diagnostic" "Checking CUDA toolkit"
if command_exists nvcc; then
    CUDA_VERSION=$(nvcc --version | grep "release" | sed 's/.*release \([0-9]\+\.[0-9]\+\).*/\1/')
    log_message "INFO" "diagnostic" "CUDA toolkit found: version $CUDA_VERSION"
else
    log_message "WARN" "diagnostic" "CUDA toolkit (nvcc) not found - may not be required for all deployments"
fi

# Check for jq (JSON processor)
log_message "INFO" "diagnostic" "Checking JSON processor (jq)"
if command_exists jq; then
    log_message "INFO" "diagnostic" "jq found: $(jq --version)"
else
    log_message "WARN" "diagnostic" "jq not found - JSON processing may be limited"
fi

# Check system resources
log_message "INFO" "diagnostic" "Checking system resources"
TOTAL_MEM=$(free -h | grep Mem | awk '{print $2}')
AVAILABLE_MEM=$(free -h | grep Mem | awk '{print $7}')
DISK_SPACE=$(df -h / | tail -1 | awk '{print $4}')

log_message "INFO" "diagnostic" "System memory: $TOTAL_MEM total, $AVAILABLE_MEM available"
log_message "INFO" "diagnostic" "Disk space available: $DISK_SPACE"

# Final status
log_message "INFO" "diagnostic" "System diagnostic completed successfully"
echo "Diagnostic completed. Check $LOG_FILE for detailed results."
echo "System is ready for MiniVault deployment."

exit 0 