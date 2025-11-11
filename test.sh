#!/usr/bin/env bash
set -e

echo "================================================"
echo "ComfyUI Docker Image Test Script"
echo "================================================"

CONTAINER_NAME="comfyui-test"
IMAGE_NAME="${1:-comfyui:cu128-py312-v0.3.68}"
TEST_DIR="$(pwd)/test-workspace"

# Cleanup function
cleanup() {
    echo "Cleaning up..."
    docker stop ${CONTAINER_NAME} 2>/dev/null || true
    docker rm ${CONTAINER_NAME} 2>/dev/null || true
    # Optionally remove test workspace
    # rm -rf ${TEST_DIR}
}

# Set trap to cleanup on exit
trap cleanup EXIT

# Create test workspace
echo "Creating test workspace..."
mkdir -p ${TEST_DIR}

# Run container
echo "Starting test container..."
docker run -d \
    --name ${CONTAINER_NAME} \
    --gpus all \
    -v ${TEST_DIR}:/workspace \
    -p 8188:8188 \
    ${IMAGE_NAME}

echo "Waiting for container to start..."
sleep 5

# Check if container is running
if ! docker ps | grep -q ${CONTAINER_NAME}; then
    echo "❌ ERROR: Container failed to start"
    docker logs ${CONTAINER_NAME}
    exit 1
fi

echo "✓ Container started successfully"

# Wait for initialization
echo "Waiting for ComfyUI initialization (this may take 10-15 minutes on first run)..."
TIMEOUT=900  # 15 minutes
ELAPSED=0

while [ $ELAPSED -lt $TIMEOUT ]; do
    if docker logs ${CONTAINER_NAME} 2>&1 | grep -q "To see the GUI go to"; then
        echo "✓ ComfyUI started successfully"
        break
    fi
    
    if [ $((ELAPSED % 30)) -eq 0 ]; then
        echo "Still initializing... (${ELAPSED}s elapsed)"
    fi
    
    sleep 5
    ELAPSED=$((ELAPSED + 5))
done

if [ $ELAPSED -ge $TIMEOUT ]; then
    echo "❌ ERROR: Initialization timeout"
    echo "Last 50 lines of logs:"
    docker logs --tail 50 ${CONTAINER_NAME}
    exit 1
fi

# Test API endpoint
echo "Testing ComfyUI API..."
sleep 10  # Give it a bit more time to fully start

MAX_RETRIES=10
RETRY_COUNT=0

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if curl -s http://localhost:8188 > /dev/null; then
        echo "✓ ComfyUI API is responding"
        break
    fi
    
    RETRY_COUNT=$((RETRY_COUNT + 1))
    echo "Attempt $RETRY_COUNT/$MAX_RETRIES: API not responding yet..."
    sleep 5
done

if [ $RETRY_COUNT -ge $MAX_RETRIES ]; then
    echo "❌ ERROR: ComfyUI API not responding"
    exit 1
fi

# Check directory structure
echo "Checking directory structure..."
EXPECTED_DIRS=("ComfyUI" "models" "outputs" "workflows")

for dir in "${EXPECTED_DIRS[@]}"; do
    if [ -d "${TEST_DIR}/${dir}" ]; then
        echo "✓ ${dir} directory exists"
    else
        echo "❌ ${dir} directory missing"
        exit 1
    fi
done

# Check symlinks
echo "Checking symlinks..."
docker exec ${CONTAINER_NAME} bash -c "
    if [ -L /workspace/ComfyUI/models ]; then
        echo '✓ models symlink exists'
    else
        echo '❌ models symlink missing'
        exit 1
    fi
    
    if [ -L /workspace/ComfyUI/output ]; then
        echo '✓ output symlink exists'
    else
        echo '❌ output symlink missing'
        exit 1
    fi
    
    if [ -L /workspace/ComfyUI/user/default/workflows ]; then
        echo '✓ workflows symlink exists'
    else
        echo '❌ workflows symlink missing'
        exit 1
    fi
"

# Check Python environment
echo "Checking Python environment..."
docker exec ${CONTAINER_NAME} bash -c "
    source /workspace/ComfyUI/venv/bin/activate
    python --version
    python -c 'import torch; print(f\"PyTorch: {torch.__version__}\")'
    python -c 'import torch; print(f\"CUDA Available: {torch.cuda.is_available()}\")'
    python -c 'import xformers; print(f\"xformers: {xformers.__version__}\")'
"

echo "================================================"
echo "✅ ALL TESTS PASSED!"
echo "================================================"
echo ""
echo "ComfyUI is running at: http://localhost:8188"
echo "Test workspace: ${TEST_DIR}"
echo ""
echo "To stop the test container: make down"
echo "To view logs: docker logs ${CONTAINER_NAME}"
echo ""
