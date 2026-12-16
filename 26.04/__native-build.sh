#!/bin/sh

set -euo pipefail

# Validate prerequisites
[ -f "Dockerfile" ] || { echo "Error: Dockerfile not found in current directory"; exit 1; }

# Configuration
IMAGE_TAG="hwport/ubuntu:26.04"

echo "Building ${IMAGE_TAG}"
docker build --build-arg HWPORT_NVIDIA_DRIVER_BRANCH=580 --tag "${IMAGE_TAG}" .
