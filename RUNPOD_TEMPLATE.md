# RunPod Template Configuration for ComfyUI

This document provides the configuration details for deploying ComfyUI on RunPod.

## Template Settings

### Basic Information
- **Template Name**: ComfyUI CUDA 12.8 Python 3.12
- **Container Image**: `ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68`
- **Docker Command**: (leave empty - uses default ENTRYPOINT)

### Container Configuration

#### Container Disk
- **Size**: 20 GB minimum
- **Purpose**: Stores the Docker image and temporary files

#### Volume Mount
- **Container Path**: `/workspace`
- **Volume Size**: 50-100 GB recommended
- **Purpose**: Persistent storage for models, outputs, and workflows

#### Exposed Ports
| Port Type | Internal Port | Purpose |
|-----------|---------------|---------|
| HTTP | 8188 | ComfyUI Web Interface |

### Environment Variables (Optional)

Add these environment variables if needed:

| Variable | Value | Description |
|----------|-------|-------------|
| `EXTRA_ARGS` | `--lowvram` | Enable for GPUs with <8GB VRAM |
| `EXTRA_ARGS` | `--disable-xformers` | Disable xformers if having issues |
| `EXTRA_ARGS` | `--lowvram --disable-xformers` | Combine multiple flags |

### GPU Requirements

**Minimum**:
- GPU VRAM: 8 GB
- RAM: 16 GB
- Storage: 70 GB total (20 GB container + 50 GB volume)

**Recommended**:
- GPU VRAM: 12 GB or more
- RAM: 32 GB
- Storage: 120 GB total (20 GB container + 100 GB volume)

**Supported GPUs**:
- RTX 3060 or better
- RTX 4060 or better
- A4000, A5000, A6000
- All H100 and A100 variants

## Deployment Steps

### 1. Create the Template

1. Log in to RunPod
2. Navigate to **Templates** section
3. Click **New Template**
4. Fill in the configuration:
   ```
   Name: ComfyUI CUDA 12.8
   Container Image: ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68
   Container Disk: 20 GB
   Volume Path: /workspace
   Exposed HTTP Port: 8188
   ```

### 2. Deploy a Pod

1. Navigate to **Pods** section
2. Click **Deploy** on your template
3. Select your desired GPU
4. Adjust volume size if needed (50-100 GB recommended)
5. Click **Deploy On-Demand** or **Deploy Spot**

### 3. Access ComfyUI

1. Wait for pod to be "Running" (first run takes 10-15 minutes)
2. Click **Connect** → **Connect to HTTP Service [8188]**
3. ComfyUI interface will open in your browser

## First Run Timeline

The first deployment will take longer due to initialization:

1. **Container Start**: ~30 seconds
2. **Clone ComfyUI**: ~1 minute
3. **Install PyTorch**: ~3-5 minutes
4. **Install xformers**: ~2-3 minutes
5. **Install Dependencies**: ~2-3 minutes
6. **Setup Symlinks**: ~10 seconds
7. **Start ComfyUI**: ~30 seconds

**Total First Run**: 10-15 minutes

## Subsequent Runs

After the first initialization:

1. **Container Start**: ~10 seconds
2. **Verify Symlinks**: ~5 seconds
3. **Activate Environment**: ~5 seconds
4. **Start ComfyUI**: ~10 seconds

**Total Subsequent Runs**: ~30 seconds

## Volume Contents

After initialization, your volume will contain:

```
/workspace/
├── ComfyUI/                 # ComfyUI installation (symlinks inside)
│   ├── venv/               # Python virtual environment
│   ├── models/             # → /workspace/models (symlink)
│   ├── output/             # → /workspace/outputs (symlink)
│   └── user/default/workflows/  # → /workspace/workflows (symlink)
├── models/                  # Persistent model storage
│   ├── checkpoints/
│   ├── vae/
│   ├── loras/
│   └── ...
├── outputs/                 # Persistent output storage
├── workflows/               # Persistent workflow storage
└── .comfyui_initialized    # First-run completion flag
```

## Adding Models

### Method 1: Upload via ComfyUI Interface
1. Use the ComfyUI Manager to download models
2. Models will automatically save to `/workspace/models`

### Method 2: Direct Upload to Volume
1. Use RunPod's file upload feature
2. Upload to `/workspace/models/checkpoints/` for checkpoint models
3. Upload to `/workspace/models/loras/` for LoRA models
4. etc.

### Method 3: Using runpodctl
```bash
runpodctl send your-pod-id /path/to/model.safetensors /workspace/models/checkpoints/
```

## Troubleshooting

### Pod Stuck on "Running" but No Response

**Cause**: First-run initialization still in progress

**Solution**: 
1. Click **Connect** → **Logs**
2. Wait for message: "To see the GUI go to"
3. Then access via HTTP service

### Out of Memory Errors

**Cause**: GPU doesn't have enough VRAM

**Solution**:
1. Stop the pod
2. Edit template
3. Add environment variable: `EXTRA_ARGS=--lowvram`
4. Redeploy

### "No CUDA GPU Available"

**Cause**: NVIDIA runtime not properly initialized

**Solution**:
1. Stop and restart the pod
2. If persists, contact RunPod support

### Reset to Fresh Installation

1. Stop the pod
2. Access via SSH or Web Terminal
3. Run: `rm /workspace/.comfyui_initialized`
4. Restart pod

### Models Not Loading

**Cause**: Models in wrong directory or symlinks broken

**Solution**:
1. Verify models are in `/workspace/models/checkpoints/`
2. Check symlinks: `ls -la /workspace/ComfyUI/models`
3. If broken, delete `.comfyui_initialized` and restart

## Cost Optimization Tips

### Use Spot Instances
- Save 50-80% compared to on-demand
- Risk: Pod may be interrupted
- Good for: Experimentation, non-critical work

### Stop When Not in Use
- Volume persists even when pod is stopped
- No charges for stopped pods (only storage)
- Quick restart (30 seconds)

### Right-Size Your GPU
| Use Case | Recommended GPU | VRAM |
|----------|----------------|------|
| Basic SDXL | RTX 3060 Ti | 8 GB |
| SDXL + LoRAs | RTX 3080 | 10-12 GB |
| Multiple SDXL | RTX 4090 | 24 GB |
| Production | A6000 | 48 GB |

## Support Resources

- **ComfyUI Documentation**: https://github.com/comfyanonymous/ComfyUI
- **RunPod Documentation**: https://docs.runpod.io/
- **RunPod Discord**: https://discord.gg/runpod
- **ComfyUI Discord**: (link in their GitHub)

## Template JSON (Advanced)

For programmatic deployment, use this JSON structure:

```json
{
  "name": "ComfyUI CUDA 12.8 Python 3.12",
  "dockerArgs": "",
  "containerDiskInGb": 20,
  "volumePath": "/workspace",
  "ports": "8188/http",
  "env": [],
  "imageName": "ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68"
}
```

Add environment variables if needed:
```json
{
  ...
  "env": [
    {
      "key": "EXTRA_ARGS",
      "value": "--lowvram"
    }
  ]
}
```
