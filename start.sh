#!/usr/bin/env bash
set -e

echo "================================================"
echo "ComfyUI RunPod Container Starting..."
echo "================================================"

# Define paths
WORKSPACE_DIR="/workspace"
COMFYUI_DIR="${WORKSPACE_DIR}/ComfyUI"
VENV_PATH="${COMFYUI_DIR}/venv"
MODELS_DIR="${WORKSPACE_DIR}/models"
OUTPUTS_DIR="${WORKSPACE_DIR}/outputs"
WORKFLOWS_DIR="${WORKSPACE_DIR}/workflows"
FIRST_RUN_FLAG="${WORKSPACE_DIR}/.comfyui_initialized"

# Function to setup symlinks
setup_symlinks() {
    echo "================================================"
    echo "Setting up symlinks for persistent storage..."
    echo "================================================"
    
    # Handle models directory
    if [ ! -L "${COMFYUI_DIR}/models" ] && [ ! -e "${MODELS_DIR}" ]; then
        echo "Moving models to ${MODELS_DIR} and creating symlink..."
        if [ -d "${COMFYUI_DIR}/models" ]; then
            mv "${COMFYUI_DIR}/models" "${MODELS_DIR}"
        else
            mkdir -p "${MODELS_DIR}"
        fi
        ln -sf "${MODELS_DIR}" "${COMFYUI_DIR}/models"
        echo "✓ Models symlink created"
    elif [ ! -L "${COMFYUI_DIR}/models" ] && [ -e "${MODELS_DIR}" ]; then
        echo "Models directory already exists at ${MODELS_DIR}, removing ComfyUI models and symlinking..."
        rm -rf "${COMFYUI_DIR}/models"
        ln -sf "${MODELS_DIR}" "${COMFYUI_DIR}/models"
        echo "✓ Models symlink created"
    elif [ -L "${COMFYUI_DIR}/models" ]; then
        echo "✓ Models already symlinked"
    fi
    
    # Handle outputs directory
    if [ ! -L "${COMFYUI_DIR}/output" ] && [ ! -e "${OUTPUTS_DIR}" ]; then
        echo "Moving outputs to ${OUTPUTS_DIR} and creating symlink..."
        if [ -d "${COMFYUI_DIR}/output" ]; then
            mv "${COMFYUI_DIR}/output" "${OUTPUTS_DIR}"
        else
            mkdir -p "${OUTPUTS_DIR}"
        fi
        ln -sf "${OUTPUTS_DIR}" "${COMFYUI_DIR}/output"
        echo "✓ Outputs symlink created"
    elif [ ! -L "${COMFYUI_DIR}/output" ] && [ -e "${OUTPUTS_DIR}" ]; then
        echo "Outputs directory already exists at ${OUTPUTS_DIR}, removing ComfyUI output and symlinking..."
        rm -rf "${COMFYUI_DIR}/output"
        ln -sf "${OUTPUTS_DIR}" "${COMFYUI_DIR}/output"
        echo "✓ Outputs symlink created"
    elif [ -L "${COMFYUI_DIR}/output" ]; then
        echo "✓ Outputs already symlinked"
    fi
    
    # Handle workflows directory
    WORKFLOWS_SOURCE="${COMFYUI_DIR}/user/default/workflows"
    if [ ! -L "${WORKFLOWS_SOURCE}" ] && [ ! -e "${WORKFLOWS_DIR}" ]; then
        echo "Moving workflows to ${WORKFLOWS_DIR} and creating symlink..."
        mkdir -p "${COMFYUI_DIR}/user/default"
        if [ -d "${WORKFLOWS_SOURCE}" ]; then
            mv "${WORKFLOWS_SOURCE}" "${WORKFLOWS_DIR}"
        else
            mkdir -p "${WORKFLOWS_DIR}"
        fi
        ln -sf "${WORKFLOWS_DIR}" "${WORKFLOWS_SOURCE}"
        echo "✓ Workflows symlink created"
    elif [ ! -L "${WORKFLOWS_SOURCE}" ] && [ -e "${WORKFLOWS_DIR}" ]; then
        echo "Workflows directory already exists at ${WORKFLOWS_DIR}, removing ComfyUI workflows and symlinking..."
        mkdir -p "${COMFYUI_DIR}/user/default"
        rm -rf "${WORKFLOWS_SOURCE}"
        ln -sf "${WORKFLOWS_DIR}" "${WORKFLOWS_SOURCE}"
        echo "✓ Workflows symlink created"
    elif [ -L "${WORKFLOWS_SOURCE}" ]; then
        echo "✓ Workflows already symlinked"
    fi
    
    echo "================================================"
    echo "Symlink setup completed!"
    echo "================================================"
}

# Function to perform first-run initialization
first_run_initialization() {
    echo "================================================"
    echo "FIRST RUN DETECTED - Initializing ComfyUI..."
    echo "================================================"
    
    # Create ComfyUI directory if it doesn't exist
    mkdir -p "${COMFYUI_DIR}"
    cd "${WORKSPACE_DIR}"
    
    # Clone ComfyUI if not already present
    if [ ! -d "${COMFYUI_DIR}/.git" ]; then
        echo "Cloning ComfyUI repository..."
        git clone https://github.com/comfyanonymous/ComfyUI.git ComfyUI
        cd ComfyUI
        git checkout ${COMFYUI_VERSION}
    fi
    
    # Run installation script
    echo "Running ComfyUI installation..."
    /install_comfyui.sh
    
    # Setup symlinks for persistent storage
    setup_symlinks
    
    # Create first run flag
    touch "${FIRST_RUN_FLAG}"
    echo "$(date)" > "${FIRST_RUN_FLAG}"
    
    echo "================================================"
    echo "First-run initialization completed!"
    echo "================================================"
}

# Function to start ComfyUI
start_comfyui() {
    echo "================================================"
    echo "Starting ComfyUI..."
    echo "================================================"
    
    cd "${COMFYUI_DIR}"
    
    # Check if venv exists
    if [ ! -d "${VENV_PATH}" ]; then
        echo "ERROR: Virtual environment not found at ${VENV_PATH}"
        echo "Please delete ${FIRST_RUN_FLAG} to trigger re-initialization"
        exit 1
    fi
    
    # Activate virtual environment
    source "${VENV_PATH}/bin/activate"
    
    # Verify activation
    if [[ $VIRTUAL_ENV != "${VENV_PATH}" ]]; then
        echo "ERROR: Failed to activate virtual environment"
        exit 1
    fi
    
    echo "Virtual environment activated: ${VIRTUAL_ENV}"
    
    # Display Python and PyTorch info
    python --version
    python -c "import torch; print(f'PyTorch: {torch.__version__}')"
    python -c "import torch; print(f'CUDA Available: {torch.cuda.is_available()}')"
    
    # Parse extra arguments from environment variable
    EXTRA_ARGS="${EXTRA_ARGS:-}"
    
    echo "================================================"
    echo "Launching ComfyUI with arguments: ${EXTRA_ARGS}"
    echo "ComfyUI will be available at http://0.0.0.0:8188"
    echo "================================================"
    
    # Start ComfyUI
    python main.py --listen 0.0.0.0 --port 8188 ${EXTRA_ARGS}
}

# Main execution logic
main() {
    # Check if this is the first run
    if [ ! -f "${FIRST_RUN_FLAG}" ]; then
        first_run_initialization
    else
        echo "Previous installation detected (initialized on: $(cat ${FIRST_RUN_FLAG}))"
        
        # Verify symlinks are still in place (in case volume was reset)
        if [ ! -L "${COMFYUI_DIR}/models" ] || [ ! -L "${COMFYUI_DIR}/output" ]; then
            echo "Symlinks missing, re-establishing..."
            setup_symlinks
        fi
    fi
    
    # Start ComfyUI
    start_comfyui
}

# Execute main function
main
