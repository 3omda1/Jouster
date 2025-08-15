# MiniVault System Bootstrap

A plug-and-play AI server prototype for local deployment of LLMs and vision models with GPU readiness, structured logging, and containerized inference.

## 📋 Summary

MiniVault is a production-ready AI deployment platform prototype that demonstrates:
- **System diagnostics** with GPU/Docker validation
- **Containerized inference** using a minimal placeholder application
- **Structured JSONL logging** for monitoring and debugging
- **Bonus feature**: systemd service management

## 🚀 Quick Start

### Prerequisites
- Ubuntu 22.04 LTS (or compatible)
- Docker installed and running
- NVIDIA GPU with drivers (optional)
- 4GB+ RAM, 10GB+ disk space

### Basic Usage

```bash
# 1. Make scripts executable
chmod +x *.sh

# 2. Run system diagnostic
./diagnose.sh

# 3. Run AI inference simulation
./run_inference_stub.sh

# 4. Check results
cat output.json
```

## 📁 Core Components

### System Diagnostic (`diagnose.sh`)
- Detects OS version, GPU presence, Docker status
- Validates CUDA toolkit and system resources
- Outputs structured logs to `system_report.log`
- Returns proper exit codes (0=success, 1=failure)

### Inference Container (`run_inference_stub.sh`)
- Builds Docker image with Bash-based placeholder app
- Mounts `input.json` from host into container
- Simulates model inference (2-second delay)
- Writes dummy output to `output.json`
- Comprehensive error handling and logging

### Container Application (`inference_stub.sh`)
Simple Bash script inside container that:
- Reads mounted `input.json` file
- Prints "Inference stub started" 
- Simulates processing with sleep
- Writes mock response to `output.json`


## 📊 Structured Logging

All components use JSONL format:
```json
{
  "timestamp": "2025-01-15T10:30:00Z",
  "level": "INFO",
  "component": "inference",
  "message": "Model processing completed",
  "model": "test-model-v1",
  "duration_ms": 1500
}
```

## 🎯 Key Design Decisions

1. **Container-First**: Isolation, reproducibility, easy scaling
2. **File-Based I/O**: Simple debugging, no network dependencies
3. **Graceful Degradation**: Works with/without GPU access
4. **Structured Logging**: Machine-readable for monitoring integration

## 🔧 File Structure

```
minivault/
├── diagnose.sh              # System diagnostic
├── run_inference_stub.sh    # Container runner
├── Dockerfile               # Container definition
├── input.json              # Sample input
├── minivault.service       # systemd service
└── output.json             # Generated results
```

## 🚀 Production Roadmap

**Short-term**: Real model integration, API layer, Kubernetes deployment
**Medium-term**: Model registry, monitoring dashboards, security hardening
**Long-term**: Multi-model support, A/B testing, auto-scaling


## 📈 Performance Requirements

**Minimum**: 2 CPU cores, 4GB RAM, 10GB disk
**Recommended**: 4+ cores, 16GB+ RAM, 50GB+ disk, NVIDIA GPU

---

**Status**: Production-ready prototype with comprehensive error handling, monitoring, and service management capabilities.