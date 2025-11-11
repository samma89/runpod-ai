#!/usr/bin/env bash
set -e

# Configuration
REGISTRY="${REGISTRY:-ghcr.io}"
REGISTRY_USER="${REGISTRY_USER:-yourusername}"
IMAGE_NAME="comfyui"
TAG="cu128-py312-v0.3.68"
FULL_IMAGE_NAME="${REGISTRY}/${REGISTRY_USER}/${IMAGE_NAME}:${TAG}"

echo "================================================"
echo "Building ComfyUI Docker Image"
echo "================================================"
echo "Registry: ${REGISTRY}"
echo "User: ${REGISTRY_USER}"
echo "Image: ${IMAGE_NAME}"
echo "Tag: ${TAG}"
echo "Full name: ${FULL_IMAGE_NAME}"
echo "================================================"

# Parse command line arguments
BUILD_ONLY=false
PUSH=false
NO_CACHE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --build-only)
            BUILD_ONLY=true
            shift
            ;;
        --push)
            PUSH=true
            shift
            ;;
        --no-cache)
            NO_CACHE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--build-only] [--push] [--no-cache]"
            exit 1
            ;;
    esac
done

# Build the image
echo "Building image..."
BUILD_ARGS=""
if [ "$NO_CACHE" = true ]; then
    BUILD_ARGS="--no-cache"
fi

docker build ${BUILD_ARGS} \
    --build-arg COMFYUI_VERSION=v0.3.68 \
    --build-arg PYTHON_VERSION=3.12.9 \
    --build-arg TORCH_VERSION=2.7.0 \
    --build-arg XFORMERS_VERSION=0.0.30 \
    -t ${FULL_IMAGE_NAME} \
    -t ${REGISTRY}/${REGISTRY_USER}/${IMAGE_NAME}:latest \
    .

echo "================================================"
echo "Build completed successfully!"
echo "================================================"

# Push if requested
if [ "$PUSH" = true ]; then
    echo "Pushing image to registry..."
    docker push ${FULL_IMAGE_NAME}
    docker push ${REGISTRY}/${REGISTRY_USER}/${IMAGE_NAME}:latest
    echo "================================================"
    echo "Push completed successfully!"
    echo "================================================"
fi

# Display run command
echo ""
echo "To run the container locally:"
echo "docker run -d --gpus all -v ./workspace:/workspace -p 8188:8188 ${FULL_IMAGE_NAME}"
echo ""
echo "Or use docker-compose:"
echo "docker-compose up -d"
echo ""
