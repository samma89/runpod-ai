# Quick Start Guide

## 🚀 5-Minute Setup

### Local Testing

```bash
# 1. Clone the repository
git clone <your-repo-url>
cd comfyui-docker

# 2. Make scripts executable
chmod +x build.sh install_comfyui.sh start.sh test.sh

# 3. Build the image
make build
# or: ./build.sh

# 4. Start ComfyUI
make up
# or: docker-compose up -d

# 5. Access ComfyUI
# Open: http://localhost:8188
```

### RunPod Deployment

```bash
# 1. Build and push to registry
export REGISTRY=ghcr.io
export REGISTRY_USER=yourusername
make push

# 2. Create RunPod Template
# - Image: ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68
# - Container Disk: 20 GB
# - Volume Path: /workspace
# - Volume Size: 50+ GB
# - HTTP Port: 8188

# 3. Deploy Pod
# - Choose GPU (RTX 3060 or better)
# - Wait 10-15 min (first run only)
# - Access via HTTP service
```

## 📋 Common Commands

### Docker
```bash
# Build image
make build

# Start container
make up

# Stop container
make down

# View logs
make logs

# Execute bash
make exec
```

### Testing
```bash
# Run full test suite
chmod +x test.sh
./test.sh
```

### Maintenance
```bash
# Reset installation
make clean

# Full rebuild
make rebuild
```

## 🔧 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Out of memory | Add `-e EXTRA_ARGS="--lowvram"` |
| Slow startup | Normal on first run (10-15 min) |
| Can't access web UI | Wait for logs: "To see the GUI go to" |
| Reset installation | `rm workspace/.comfyui_initialized` |

## 📦 What's Included

- ✅ CUDA 12.8
- ✅ Python 3.12.9
- ✅ PyTorch 2.7.0
- ✅ xformers 0.0.30
- ✅ ComfyUI v0.3.68
- ✅ ComfyUI Manager
- ✅ Persistent storage
- ✅ Smart initialization

## 📚 More Information

- Full documentation: `README.md`
- RunPod guide: `RUNPOD_TEMPLATE.md`
- Test the build: `./test.sh`

## 🆘 Need Help?

1. Check logs: `make logs` or `docker logs comfyui-runpod`
2. See full README for detailed troubleshooting
3. Open an issue on GitHub
