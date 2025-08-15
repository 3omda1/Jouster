FROM ubuntu:22.04

# Install basic utilities
RUN apt-get update && apt-get install -y \
    jq \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the inference stub script
COPY inference_stub.sh /app/

# Make script executable
RUN chmod +x /app/inference_stub.sh

# Set the entrypoint
ENTRYPOINT ["/app/inference_stub.sh"] 