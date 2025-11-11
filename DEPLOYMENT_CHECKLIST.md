# ComfyUI Docker - Deployment Checklist

Use this checklist to ensure proper setup and deployment.

## 📋 Pre-Deployment Checklist

### Local Testing Setup

- [ ] Downloaded all project files from outputs directory
- [ ] Verified all files are present (see PROJECT_STRUCTURE.md)
- [ ] Made scripts executable:
  ```bash
  chmod +x build.sh install_comfyui.sh start.sh test.sh
  ```
- [ ] Docker installed (version 20.10+)
- [ ] Docker Compose installed (version 2.0+)
- [ ] NVIDIA Docker runtime installed and configured
- [ ] GPU drivers installed (CUDA 12.8 compatible)
- [ ] Verified GPU access:
  ```bash
  docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi
  ```

### Build Configuration

- [ ] Updated `REGISTRY_USER` in build.sh (if pushing to registry)
- [ ] Updated `REGISTRY` in build.sh (default: ghcr.io)
- [ ] Reviewed Dockerfile for any custom needs
- [ ] Reviewed docker-compose.yml volume path
- [ ] Created workspace directory:
  ```bash
  mkdir -p workspace
  ```

## 🏗️ Build Checklist

### Building the Image

- [ ] Build without cache first (to ensure clean build):
  ```bash
  ./build.sh --no-cache
  ```
- [ ] Verify build completed successfully
- [ ] Check image exists:
  ```bash
  docker images | grep comfyui
  ```
- [ ] Note image size (~15-20 GB is normal)

### Testing Locally

- [ ] Start container:
  ```bash
  make up
  # or: docker-compose up -d
  ```
- [ ] Monitor logs during first initialization:
  ```bash
  make logs
  # or: docker-compose logs -f
  ```
- [ ] Wait for message: "To see the GUI go to:"
- [ ] Access ComfyUI at http://localhost:8188
- [ ] Verify web interface loads
- [ ] Test image generation with default workflow
- [ ] Check that output is saved to workspace/outputs/
- [ ] Verify models directory created in workspace/models/
- [ ] Verify workflows directory created in workspace/workflows/

### Running Test Suite

- [ ] Run automated tests:
  ```bash
  ./test.sh
  ```
- [ ] All tests passed (✓)
- [ ] API responding correctly
- [ ] Symlinks verified
- [ ] Python environment validated

## 🚀 RunPod Deployment Checklist

### Registry Setup

- [ ] Have container registry account (Docker Hub, GHCR, etc.)
- [ ] Logged into registry:
  ```bash
  docker login ghcr.io  # or docker.io
  ```
- [ ] Set environment variables:
  ```bash
  export REGISTRY=ghcr.io
  export REGISTRY_USER=yourusername
  ```
- [ ] Build and push image:
  ```bash
  ./build.sh --push
  ```
- [ ] Verify image pushed successfully
- [ ] Test pulling image:
  ```bash
  docker pull ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68
  ```

### RunPod Template Creation

- [ ] Logged into RunPod account
- [ ] Navigate to Templates section
- [ ] Click "New Template"
- [ ] Fill in template details:
  - [ ] Name: ComfyUI CUDA 12.8
  - [ ] Container Image: `ghcr.io/yourusername/comfyui:cu128-py312-v0.3.68`
  - [ ] Container Disk: 20 GB (minimum)
  - [ ] Volume Path: `/workspace`
  - [ ] Exposed HTTP Port: 8188
- [ ] (Optional) Add environment variables if needed:
  - [ ] `EXTRA_ARGS` for lowvram, etc.
- [ ] Save template
- [ ] Verify template appears in list

### Pod Deployment

- [ ] Navigate to Pods section
- [ ] Click "Deploy" on your template
- [ ] Select GPU type:
  - [ ] Minimum: RTX 3060 (8GB VRAM)
  - [ ] Recommended: RTX 3080+ (10GB+ VRAM)
- [ ] Configure volume:
  - [ ] Size: 50-100 GB (for models)
  - [ ] Path: `/workspace` (pre-filled)
- [ ] Choose deployment type:
  - [ ] On-Demand (guaranteed availability)
  - [ ] Spot (cheaper, may be interrupted)
- [ ] Click "Deploy"
- [ ] Note Pod ID for reference

### First Run Monitoring

- [ ] Pod status shows "Running"
- [ ] Click "Logs" to monitor initialization
- [ ] Wait for installation (10-15 minutes first time)
- [ ] Look for these log messages:
  - [ ] "Installing ComfyUI v0.3.68"
  - [ ] "Installing PyTorch 2.7.0"
  - [ ] "Installing xformers 0.0.30"
  - [ ] "Setting up symlinks"
  - [ ] "To see the GUI go to"
- [ ] No errors in logs

### Accessing ComfyUI

- [ ] Click "Connect" button
- [ ] Select "Connect to HTTP Service [8188]"
- [ ] ComfyUI interface loads
- [ ] Can drag/drop workflow
- [ ] Can generate test image
- [ ] Image appears in outputs

### Post-Deployment Verification

- [ ] Test image generation works
- [ ] Check outputs saved to volume:
  - Via RunPod file browser
  - Or via SSH: `ls /workspace/outputs/`
- [ ] Upload a model to verify storage:
  - Use ComfyUI Manager, or
  - Upload via RunPod file browser
- [ ] Model appears in ComfyUI
- [ ] Stop and restart pod
- [ ] Restart takes ~30 seconds (not 10-15 min)
- [ ] Models and outputs persist after restart

## 🔧 Troubleshooting Checklist

### If Container Won't Start

- [ ] Check Docker is running: `docker ps`
- [ ] Check logs: `docker logs comfyui-runpod`
- [ ] Verify GPU access: `nvidia-smi`
- [ ] Check disk space: `df -h`
- [ ] Try rebuild without cache: `./build.sh --no-cache`

### If First Run Takes Too Long

- [ ] Check it's actually running (not stuck)
- [ ] View logs to see progress
- [ ] 10-15 minutes is normal for first run
- [ ] If >20 minutes, check logs for errors

### If Out of Memory

- [ ] Check GPU VRAM: minimum 8GB
- [ ] Add lowvram flag:
  ```bash
  -e EXTRA_ARGS="--lowvram"
  ```
- [ ] Try smaller GPU if available
- [ ] Close other GPU processes

### If Symlinks Not Working

- [ ] Check workspace directory exists
- [ ] Verify volume mounted correctly:
  ```bash
  docker exec comfyui-runpod ls -la /workspace
  ```
- [ ] Delete initialization flag and restart:
  ```bash
  rm workspace/.comfyui_initialized
  docker-compose restart
  ```

### If Models Won't Load

- [ ] Verify models in correct directory:
  - Checkpoints: `/workspace/models/checkpoints/`
  - LoRAs: `/workspace/models/loras/`
  - VAE: `/workspace/models/vae/`
- [ ] Check symlink exists:
  ```bash
  ls -la /workspace/ComfyUI/models
  ```
- [ ] Restart ComfyUI
- [ ] Check model file format (.safetensors or .ckpt)

## 📊 Performance Optimization Checklist

### For Better Performance

- [ ] Use NVME SSD for volume storage
- [ ] Enable xformers (default, unless issues)
- [ ] Use appropriate GPU for workload
- [ ] Monitor GPU usage with `nvidia-smi`
- [ ] Use FP16 models when possible
- [ ] Batch process when generating multiple images

### For Cost Optimization

- [ ] Use Spot instances for non-critical work
- [ ] Stop pod when not in use (volume persists)
- [ ] Right-size GPU (don't over-provision)
- [ ] Delete unused models from volume
- [ ] Compress old outputs periodically

## 🔄 Maintenance Checklist

### Weekly

- [ ] Check for ComfyUI updates
- [ ] Update custom nodes in ComfyUI Manager
- [ ] Review and clean old outputs
- [ ] Check volume usage

### Monthly

- [ ] Update base image if new CUDA/PyTorch released
- [ ] Review and optimize custom node list
- [ ] Backup important workflows
- [ ] Review and reduce volume size if needed

### Before Major Update

- [ ] Backup current workspace
- [ ] Test new version locally first
- [ ] Document any breaking changes
- [ ] Have rollback plan ready

## ✅ Final Verification

After completing all checklists:

- [ ] Local deployment works perfectly
- [ ] RunPod deployment works perfectly
- [ ] Can generate images successfully
- [ ] Storage persists across restarts
- [ ] Performance is acceptable
- [ ] No errors in logs
- [ ] Documentation reviewed and understood

## 🎉 Deployment Complete!

If all items are checked, your ComfyUI Docker deployment is ready for production use!

### Next Steps:

1. **Add Models**: Upload your favorite checkpoints and LoRAs
2. **Install Nodes**: Use ComfyUI Manager to add custom nodes
3. **Create Workflows**: Build and save your generation workflows
4. **Optimize**: Tune settings for your specific use case
5. **Share**: Consider sharing your setup with the community

## 📞 Need Help?

If you encounter issues:

1. Check `README.md` for detailed troubleshooting
2. Review `RUNPOD_TEMPLATE.md` for RunPod-specific help
3. Run `./test.sh` to diagnose issues
4. Check logs: `make logs` or `docker logs comfyui-runpod`
5. Open GitHub issue with:
   - Error message
   - Log output
   - System specs
   - Steps to reproduce

---

**Good luck with your deployment! 🚀**
