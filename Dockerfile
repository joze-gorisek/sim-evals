# Ubuntu 24.04 environment for sim-evals with Isaac Sim 6.2 / Isaac Lab 3.0 installed
# from pip wheels via uv (not NVIDIA's standalone Isaac Sim image).
#
# The image holds only the OS, system libraries, uv and Python 3.12. The project venv
# (~17 GB) is created at runtime with `uv sync` into /opt/venv, which should be a named
# volume so it survives container rebuilds. The repo itself is bind-mounted at runtime.
#
# Host requirements: NVIDIA driver + NVIDIA Container Toolkit (`docker run --gpus all`).
# The GPU driver always comes from the host; the container cannot change it.

ARG UBUNTU_VERSION=24.04
# same uv version as on the host, so uv.lock is read/written identically
ARG UV_VERSION=0.12.23

FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv
FROM ubuntu:${UBUNTU_VERSION}

ARG PYTHON_VERSION=3.12

ENV DEBIAN_FRONTEND=noninteractive \
    # expose compute + graphics (Vulkan/EGL) driver libraries from the host
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all \
    # keep the venv outside the bind-mounted repo so it never clashes with the host .venv
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_PYTHON_INSTALL_DIR=/opt/uv-python \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=0 \
    PATH=/opt/venv/bin:$PATH

# System libraries Isaac Sim (Kit, RTX renderer, PhysX) and OpenCV load at runtime.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl git sudo \
        libgl1 libegl1 libglu1-mesa libvulkan1 libgomp1 \
        libx11-6 libxext6 libxrender1 libxt6t64 libxrandr2 libxi6 libxinerama1 \
        libxcursor1 libxkbcommon0 libxkbcommon-x11-0 libsm6 libice6 \
        libglib2.0-0t64 libdbus-1-3 libfontconfig1 libfreetype6 \
    && rm -rf /var/lib/apt/lists/*

# Vulkan / EGL loaders need these JSON files to find the NVIDIA driver libraries that
# the NVIDIA Container Toolkit mounts from the host (same as NVIDIA's own Isaac Sim images).
RUN mkdir -p /etc/vulkan/icd.d /usr/share/glvnd/egl_vendor.d \
    && printf '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3.0"}}\n' \
        > /etc/vulkan/icd.d/nvidia_icd.json \
    && printf '{"file_format_version":"1.0.0","ICD":{"library_path":"libEGL_nvidia.so.0"}}\n' \
        > /usr/share/glvnd/egl_vendor.d/10_nvidia.json

COPY --from=uv /uv /uvx /usr/local/bin/

# Non-root user. ubuntu:24.04 already ships `ubuntu` (UID/GID 1000), which matches a
# typical host user, so files written to the bind-mounted repo (e.g. runs/) stay yours.
RUN echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu \
    && mkdir -p /opt/venv /opt/uv-python \
        /home/ubuntu/.cache/uv /home/ubuntu/.cache/ov \
        /home/ubuntu/.local/share/ov /home/ubuntu/.nvidia-omniverse \
    && chown -R ubuntu:ubuntu /opt/venv /opt/uv-python /home/ubuntu

USER ubuntu
RUN uv python install ${PYTHON_VERSION}

WORKDIR /workspace
CMD ["bash"]
