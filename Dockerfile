# ComfyUI Docker Image for RunPod
# CUDA 12.8, Python 3.12.9, PyTorch 2.7.0, xformers 0.0.30

FROM nvidia/cuda:12.8.0-cudnn9-devel-ubuntu22.04

LABEL maintainer="your-email@example.com"

# Environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_PREFER_BINARY=1 \
    SHELL=/bin/bash \
    COMFYUI_VERSION=v0.3.68 \
    PYTHON_VERSION=3.12.9 \
    TORCH_VERSION=2.7.0 \
    XFORMERS_VERSION=0.0.30

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Install system dependencies
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        software-properties-common \
        build-essential \
        wget \
        curl \
        git \
        ca-certificates \
        libssl-dev \
        libffi-dev \
        libgl1 \
        libglib2.0-0 \
        libsm6 \
        libxrender1 \
        libxext6 \
        libgomp1 \
        ffmpeg \
        libgoogle-perftools4 \
        libtcmalloc-minimal4 \
        nginx \
        openssh-server \
        zip \
        unzip && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Python 3.12.9 from source
RUN cd /tmp && \
    wget https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz && \
    tar -xzf Python-${PYTHON_VERSION}.tgz && \
    cd Python-${PYTHON_VERSION} && \
    ./configure --enable-optimizations --with-lto && \
    make -j$(nproc) && \
    make altinstall && \
    cd / && \
    rm -rf /tmp/Python-${PYTHON_VERSION}* && \
    ln -sf /usr/local/bin/python3.12 /usr/bin/python3 && \
    ln -sf /usr/local/bin/python3.12 /usr/bin/python && \
    ln -sf /usr/local/bin/pip3.12 /usr/bin/pip && \
    ln -sf /usr/local/bin/pip3.12 /usr/bin/pip3

# Verify Python installation
RUN python --version && pip --version

# Create workspace directory
RUN mkdir -p /workspace

WORKDIR /workspace

# Copy installation script
COPY --chmod=755 install_comfyui.sh /install_comfyui.sh

# Copy startup script
COPY --chmod=755 start.sh /start.sh

# Expose ComfyUI port
EXPOSE 8188

# Set the entrypoint
ENTRYPOINT ["/start.sh"]
