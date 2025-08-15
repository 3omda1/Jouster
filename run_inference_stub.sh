#!/bin/bash

# MiniVault Inference Container Runner
# Builds and runs the model container with input/output file mounting

set -e

CONTAINER_NAME="minivault-inference"
IMAGE_NAME="minivault-model"
INPUT_FILE="input.json"
OUTPUT_FILE="output.json"
LOG_FILE="inference.log"

# Function to log messages
log_message() {
    local level=$1
    local component=$2
    local message=$3
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "{\"timestamp\": \"$timestamp\", \"level\": \"$level\", \"component\": \"$component\", \"message\": \"$message\"}" | tee -a "$LOG_FILE"
}

# Check if input file exists
if [ ! -f "$INPUT_FILE" ]; then
    log_message "ERROR" "runner" "Input file $INPUT_FILE not found"
    echo "Please create $INPUT_FILE with your inference request"
    exit 1
fi

# Clean up any existing container
log_message "INFO" "runner" "Cleaning up existing containers"
docker stop "$CONTAINER_NAME" 2>/dev/null || true
docker rm "$CONTAINER_NAME" 2>/dev/null || true

# Build the Docker image
log_message "INFO" "runner" "Building Docker image: $IMAGE_NAME"
if ! docker build -t "$IMAGE_NAME" .; then
    log_message "ERROR" "runner" "Failed to build Docker image"
    exit 1
fi

# Create output directory if it doesn't exist
mkdir -p $(dirname "$OUTPUT_FILE")

# Run the container
log_message "INFO" "runner" "Starting inference container"
if docker run \
    --name "$CONTAINER_NAME" \
    -v "$(pwd)/$INPUT_FILE:/app/input.json:ro" \
    -v "$(pwd)/$(dirname "$OUTPUT_FILE"):/app" \
    --rm \
    "$IMAGE_NAME" 2>&1 | tee -a "$LOG_FILE"; then
    
    log_message "INFO" "runner" "Inference completed successfully"
    
    # Check if output file was created
    if [ -f "$OUTPUT_FILE" ]; then
        log_message "INFO" "runner" "Output written to $OUTPUT_FILE"
        echo "Inference completed! Check $OUTPUT_FILE for results."
    else
        log_message "WARN" "runner" "Output file not found - container may have failed"
    fi
else
    log_message "ERROR" "runner" "Container execution failed"
    exit 1
fi 