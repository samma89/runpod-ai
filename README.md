# ComfyUI Docker Image for RunPod

Docker image for ComfyUI with CUDA 12.8, Python 3.12.9, PyTorch 2.7.0, and xformers 0.0.30, optimized for RunPod deployment.

## Features

- **CUDA 12.8** support with cuDNN 9
- **Python 3.12.9** installed from source
- **PyTorch 2.7.0** with CUDA 12.8 support
- **xformers 0.0.30** for efficient attention mechanisms
- **ComfyUI v0.3.68**
- Smart first-run initialization
- Persistent storage with automatic symlink management
- ComfyUI Manager pre-installed

## Quick Start

### Using Docker Compose (Recommended for Local Testing)

1. Clone this repository:
```bash
git clone <your-repo-url>
cd comfyui-docker
```

2. Create a workspace directory:
```bash
mkdir -p workspace
```

3. Start the container:
```bash
docker-compose up -d
```

4. Access ComfyUI at `http://localhost:8188`

### Using Docker Run

```bash
docker run -d \
  --gpus all \
  -v ./workspace:/workspace \
  -p 8188:8188 \
  -e EXTRA_ARGS="" \
  ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68
```

## Building the Image

### Prerequisites

- Docker with BuildKit support
- NVIDIA Docker runtime (for GPU support)
- At least 20GB of free disk space

### Build Script

The easiest way to build the image:

```bash
# Make the build script executable
chmod +x build.sh

# Build the image
./build.sh

# Build without cache
./build.sh --no-cache

# Build and push to registry
./build.sh --push
```

### Manual Build

```bash
docker build \
  --build-arg COMFYUI_VERSION=v0.3.68 \
  --build-arg PYTHON_VERSION=3.12.9 \
  --build-arg TORCH_VERSION=2.7.0 \
  --build-arg XFORMERS_VERSION=0.0.30 \
  -t comfyui:cu128-py312-v0.3.68 \
  .
```

### Customize Build

Edit the build arguments in `build.sh` or pass them directly:

```bash
export REGISTRY=ghcr.io
export REGISTRY_USER=yourusername
./build.sh --push
```

## Directory Structure

The container uses `/workspace` as the main directory with the following structure:

```
/workspace/
├── ComfyUI/              # ComfyUI installation
│   ├── venv/            # Python virtual environment
│   ├── models/          # Symlink to /workspace/models
│   ├── output/          # Symlink to /workspace/outputs
│   └── user/default/workflows/  # Symlink to /workspace/workflows
├── models/              # Persistent model storage
├── outputs/             # Persistent output storage
├── workflows/           # Persistent workflow storage
└── .comfyui_initialized # First-run flag
```

## First Run Behavior

On the first run, the container will:

1. Clone ComfyUI repository (v0.3.68)
2. Create a Python virtual environment
3. Install PyTorch 2.7.0 with CUDA 12.8 support
4. Install xformers 0.0.30
5. Install ComfyUI requirements
6. Install ComfyUI Manager
7. Move and symlink directories:
   - `/workspace/ComfyUI/models` → `/workspace/models`
   - `/workspace/ComfyUI/output` → `/workspace/outputs`
   - `/workspace/ComfyUI/user/default/workflows` → `/workspace/workflows`
8. Create initialization flag
9. Start ComfyUI

## Subsequent Runs

After the first run:

1. Verify symlinks (re-establish if needed)
2. Activate virtual environment
3. Start ComfyUI

No installation is performed on subsequent runs, making startup much faster.

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `COMFYUI_VERSION` | `v0.3.68` | ComfyUI version to install |
| `PYTHON_VERSION` | `3.12.9` | Python version |
| `TORCH_VERSION` | `2.7.0` | PyTorch version |
| `XFORMERS_VERSION` | `0.0.30` | xformers version |
| `EXTRA_ARGS` | `` | Additional arguments for ComfyUI (e.g., `--lowvram --disable-xformers`) |

## RunPod Deployment

### Using the Image on RunPod

1. **Build and Push the Image**:
```bash
export REGISTRY=ghcr.io
export REGISTRY_USER=yourusername
./build.sh --push
```

2. **Create a RunPod Template**:
   - Container Image: `ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68`
   - Container Disk: 20 GB or more
   - Volume Path: `/workspace`
   - Volume Size: 50 GB or more (for models)
   - Exposed HTTP Ports: `8188`
   - Environment Variables (optional):
     - `EXTRA_ARGS=--lowvram` (if needed)

3. **Deploy the Pod**:
   - Select your template
   - Choose your GPU
   - Deploy!

### First Run on RunPod

The first run will take longer (10-15 minutes) as it:
- Installs all dependencies
- Sets up the environment
- Downloads ComfyUI

Subsequent runs will start in under 30 seconds.

## Advanced Configuration

### Custom ComfyUI Arguments

Pass custom arguments to ComfyUI using the `EXTRA_ARGS` environment variable:

```bash
docker run -d \
  --gpus all \
  -v ./workspace:/workspace \
  -p 8188:8188 \
  -e EXTRA_ARGS="--lowvram --disable-xformers" \
  ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68
```

### Re-initializing the Container

To trigger a fresh installation:

1. Stop the container
2. Delete the initialization flag:
```bash
rm workspace/.comfyui_initialized
```
3. Restart the container

### Adding Custom Models

Place your models in `/workspace/models` following ComfyUI's directory structure:

```
/workspace/models/
├── checkpoints/
├── vae/
├── loras/
├── embeddings/
├── upscale_models/
└── ...
```

The models will persist across container restarts and upgrades.

## Troubleshooting

### Container Fails to Start

Check the logs:
```bash
docker logs comfyui-runpod
```

### Out of Memory Errors

Add the `--lowvram` flag:
```bash
-e EXTRA_ARGS="--lowvram"
```

### GPU Not Detected

Verify NVIDIA Docker runtime:
```bash
docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi
```

### Re-trigger First Run

Delete the initialization flag:
```bash
rm workspace/.comfyui_initialized
```

Then restart the container.

## File Structure

```
.
├── Dockerfile              # Main Docker image definition
├── build.sh               # Build and push script
├── docker-compose.yml     # Docker Compose configuration
├── install_comfyui.sh    # ComfyUI installation script
├── start.sh              # Container startup script
├── .dockerignore         # Docker ignore file
└── README.md             # This file
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- [ComfyUI](https://github.com/comfyanonymous/ComfyUI) by comfyanonymous
- [ComfyUI Manager](https://github.com/ltdrdata/ComfyUI-Manager) by ltdrdata
- [ashleykleynhans/comfyui-docker](https://github.com/ashleykleynhans/comfyui-docker) for inspiration

## Support

For issues and questions:
- Open an issue on GitHub
- Check the [ComfyUI Discussions](https://github.com/comfyanonymous/ComfyUI/discussions)
- Visit the [RunPod Discord](https://discord.gg/runpod)
