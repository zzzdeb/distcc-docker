#!/bin/bash
set -e

echo "Building image..."
make build

CONTAINER_NAME="distcc-test-$(date +%s)"

echo "Running container $CONTAINER_NAME..."
# We don't need to specify NETWORK explicitly as it defaults to 10.0.0.1/16 which is fine for test
docker run -d --name "$CONTAINER_NAME" distcc-server:latest

cleanup() {
    echo "Cleaning up..."
    docker rm -f "$CONTAINER_NAME"
}
trap cleanup EXIT

echo "Waiting for container to start..."
sleep 2

echo "Verifying g++..."
docker exec "$CONTAINER_NAME" g++ --version

echo "Verifying clang..."
docker exec "$CONTAINER_NAME" clang --version

echo "Verifying distcc..."
docker exec "$CONTAINER_NAME" distcc --version

echo "Verifying distccd process..."
# Check for distccd in process list using /proc scanning
if docker exec "$CONTAINER_NAME" /bin/bash -c 'grep -l "distccd" /proc/[0-9]*/cmdline'; then
     echo "distccd is running."
else
     echo "distccd is NOT running."
     exit 1
fi

echo "Test passed!"
