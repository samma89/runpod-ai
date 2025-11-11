# ComfyUI Docker Project Structure

## 📁 Project Files Overview

```
comfyui-docker/
├── Dockerfile                 # Main Docker image definition
├── build.sh                   # Build and push script (chmod +x required)
├── install_comfyui.sh        # ComfyUI installation script (chmod +x required)
├── start.sh                  # Smart startup script (chmod +x required)
├── test.sh                   # Test suite (chmod +x required)
├── docker-compose.yml        # Docker Compose configuration
├── Makefile                  # Make commands for easy management
├── .dockerignore             # Files to exclude from Docker build
├── .gitignore                # Files to exclude from Git
├── README.md                 # Comprehensive documentation
├── QUICKSTART.md             # Quick start guide
├── RUNPOD_TEMPLATE.md        # RunPod deployment guide
└── LICENSE                   # MIT License (optional)
```

## 🔑 Key Files Explained

### Core Docker Files

1. **Dockerfile**
   - Multi-stage build for ComfyUI
   - Installs CUDA 12.8, Python 3.12.9
   - Sets up the base environment
   - Copies scripts and sets entrypoint

2. **start.sh** ⭐ MOST IMPORTANT
   - Main entrypoint script
   - Detects first run vs subsequent runs
   - Handles installation on first run
   - Manages symlinks for persistent storage
   - Starts ComfyUI

3. **install_comfyui.sh**
   - Called by start.sh on first run
   - Installs PyTorch 2.7.0 + CUDA 12.8
   - Installs xformers 0.0.30
   - Clones and configures ComfyUI v0.3.68
   - Installs ComfyUI Manager

### Build & Deployment

4. **build.sh**
   - Builds Docker image with proper tags
   - Supports push to container registry
   - Customizable via environment variables

5. **docker-compose.yml**
   - Easy local testing setup
   - Preconfigured GPU support
   - Volume mounts and port mappings

6. **Makefile**
   - Convenient commands (make build, make up, etc.)
   - Shortcuts for common operations

### Testing & Validation

7. **test.sh**
   - Automated testing script
   - Validates installation
   - Checks directory structure
   - Verifies API functionality
   - Tests symlinks

### Documentation

8. **README.md** - Full documentation including:
   - Features and requirements
   - Building instructions
   - Deployment guide
   - Environment variables
   - Troubleshooting

9. **QUICKSTART.md** - Fast track guide:
   - 5-minute setup
   - Essential commands
   - Quick troubleshooting

10. **RUNPOD_TEMPLATE.md** - RunPod specific:
    - Template configuration
    - Deployment steps
    - Cost optimization
    - RunPod-specific troubleshooting

## 🚀 Getting Started

### 1. Download Files
All files are available in the `/mnt/user-data/outputs/` directory.

### 2. Make Scripts Executable
```bash
chmod +x build.sh install_comfyui.sh start.sh test.sh
```

### 3. Build & Test Locally
```bash
make build
make up
# Access: http://localhost:8188
```

### 4. Deploy to RunPod
```bash
export REGISTRY=ghcr.io
export REGISTRY_USER=yourusername
./build.sh --push
# Then create template in RunPod using RUNPOD_TEMPLATE.md
```

## 📊 Runtime Directory Structure

Once running, your `/workspace` will look like this:

```
/workspace/
├── ComfyUI/                          # Main ComfyUI installation
│   ├── venv/                        # Python virtual environment
│   │   ├── bin/
│   │   ├── lib/
│   │   └── ...
│   ├── models -> /workspace/models  # SYMLINK to persistent models
│   ├── output -> /workspace/outputs # SYMLINK to persistent outputs
│   ├── user/
│   │   └── default/
│   │       └── workflows -> /workspace/workflows  # SYMLINK
│   ├── custom_nodes/
│   │   └── ComfyUI-Manager/        # Pre-installed
│   ├── main.py
│   └── ...
├── models/                          # PERSISTENT: Model storage
│   ├── checkpoints/
│   ├── vae/
│   ├── loras/
│   ├── embeddings/
│   └── ...
├── outputs/                         # PERSISTENT: Generated images
├── workflows/                       # PERSISTENT: Saved workflows
└── .comfyui_initialized            # First-run completion flag
```

## 🔄 How It Works

### First Run (10-15 minutes)
1. Container starts → executes `/start.sh`
2. Detects no `.comfyui_initialized` flag
3. Clones ComfyUI repository
4. Runs `install_comfyui.sh`:
   - Creates venv
   - Installs PyTorch 2.7.0
   - Installs xformers 0.0.30
   - Installs ComfyUI dependencies
5. Sets up symlinks:
   - Moves `ComfyUI/models` → `models/`
   - Moves `ComfyUI/output` → `outputs/`
   - Moves `ComfyUI/user/default/workflows` → `workflows/`
   - Creates symlinks back
6. Creates `.comfyui_initialized` flag
7. Starts ComfyUI

### Subsequent Runs (~30 seconds)
1. Container starts → executes `/start.sh`
2. Detects `.comfyui_initialized` flag exists
3. Verifies symlinks (re-establishes if needed)
4. Activates venv
5. Starts ComfyUI

## 🎯 Key Features

### Smart First-Run Detection
- Uses `.comfyui_initialized` flag
- Skips installation on subsequent runs
- Dramatically faster restart times

### Persistent Storage via Symlinks
- Models, outputs, and workflows survive container restarts
- Easy to backup/transfer
- Efficient volume usage

### Version Pinning
- CUDA 12.8
- Python 3.12.9
- PyTorch 2.7.0
- xformers 0.0.30
- ComfyUI v0.3.68

### RunPod Optimized
- Designed for `/workspace` volume mount
- Compatible with RunPod's GPU fleet
- Tested with various GPU types

## 🛠️ Customization

### Change Versions
Edit these variables in `Dockerfile` or pass as build args:
- `COMFYUI_VERSION`
- `PYTHON_VERSION`
- `TORCH_VERSION`
- `XFORMERS_VERSION`

### Add Custom Nodes
Modify `install_comfyui.sh` to add more custom nodes after ComfyUI-Manager.

### Adjust Startup Args
Set `EXTRA_ARGS` environment variable:
```bash
-e EXTRA_ARGS="--lowvram --disable-xformers"
```

## 📦 File Sizes

| File | Size | Purpose |
|------|------|---------|
| Dockerfile | ~2 KB | Image definition |
| start.sh | ~7 KB | Main startup logic |
| install_comfyui.sh | ~2 KB | Installation script |
| build.sh | ~2 KB | Build automation |
| test.sh | ~4 KB | Testing suite |
| README.md | ~7 KB | Documentation |
| docker-compose.yml | ~1 KB | Local testing |

**Total**: ~25 KB of configuration
**Built Image**: ~15-20 GB
**Runtime (with models)**: 50-200 GB

## 🤝 Contributing

When contributing, ensure:
1. Scripts remain POSIX-compliant
2. Documentation stays updated
3. Test with `test.sh` before submitting
4. Follow existing code style

## 📞 Support

- GitHub Issues: For bugs and feature requests
- RunPod Discord: For deployment help
- ComfyUI Discussions: For ComfyUI-specific questions

---

**Created**: November 2024
**Tested On**: RunPod with RTX 3060 Ti - RTX 4090
**License**: MIT
