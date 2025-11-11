#!/usr/bin/env bash
set -e

echo "====================================="
echo "Installing ComfyUI ${COMFYUI_VERSION}"
echo "====================================="

# Navigate to ComfyUI directory
cd /workspace/ComfyUI

# Create virtual environment
echo "Creating Python virtual environment..."
python3.12 -m venv venv

# Activate virtual environment
source venv/bin/activate

# Upgrade pip
echo "Upgrading pip..."
pip install --upgrade pip wheel setuptools

# Install PyTorch 2.7.0 with CUDA 12.8 support
echo "Installing PyTorch ${TORCH_VERSION} with CUDA 12.8 support..."
pip install torch==${TORCH_VERSION} torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128

# Install xformers 0.0.30
echo "Installing xformers ${XFORMERS_VERSION}..."
pip install xformers==${XFORMERS_VERSION}

# Clone ComfyUI repository
echo "Cloning ComfyUI repository..."
cd /workspace
if [ -d "ComfyUI/.git" ]; then
    echo "ComfyUI already cloned, updating..."
    cd ComfyUI
    git fetch --all
    git checkout ${COMFYUI_VERSION}
else
    git clone https://github.com/comfyanonymous/ComfyUI.git ComfyUI
    cd ComfyUI
    git checkout ${COMFYUI_VERSION}
fi

# Activate venv again (in case we're in a different directory)
source /workspace/ComfyUI/venv/bin/activate

# Install ComfyUI requirements
echo "Installing ComfyUI requirements..."
if [ -f "requirements.txt" ]; then
    pip install -r requirements.txt
fi

# Install ComfyUI Manager (optional but useful)
echo "Installing ComfyUI Manager..."
cd /workspace/ComfyUI/custom_nodes
if [ ! -d "ComfyUI-Manager" ]; then
    git clone https://github.com/ltdrdata/ComfyUI-Manager.git
    cd ComfyUI-Manager
    pip install -r requirements.txt
fi

# Verify installations
echo "Verifying installations..."
python -c "import torch; print(f'PyTorch version: {torch.__version__}')"
python -c "import torch; print(f'CUDA available: {torch.cuda.is_available()}')"
python -c "import torch; print(f'CUDA version: {torch.version.cuda}')"
python -c "import xformers; print(f'xformers version: {xformers.__version__}')"

echo "====================================="
echo "ComfyUI installation completed!"
echo "====================================="

deactivate
