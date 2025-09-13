#!/bin/bash

# PS Vita build script for 2Ship2Harkinian

# Check for VITASDK environment variable
if [ -z "$VITASDK" ]; then
    echo "Error: VITASDK environment variable is not set"
    echo "Please install Vita SDK and set VITASDK to the installation path"
    exit 1
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building 2Ship2Harkinian for PS Vita${NC}"

# Create build directory
BUILD_DIR="build-vita"
if [ ! -d "$BUILD_DIR" ]; then
    mkdir -p "$BUILD_DIR"
fi

cd "$BUILD_DIR"

# Configure with CMake
echo -e "${YELLOW}Configuring with CMake...${NC}"
cmake .. \
    -DCMAKE_TOOLCHAIN_FILE=../cmake/vita-toolchain.cmake \
    -DCMAKE_BUILD_TYPE=Release \
    -DVITA=ON \
    -DBUILD_CROWD_CONTROL=OFF \
    -DGFX_DEBUG_DISASSEMBLER=OFF

if [ $? -ne 0 ]; then
    echo -e "${RED}CMake configuration failed${NC}"
    exit 1
fi

# Build
echo -e "${YELLOW}Building...${NC}"
make -j$(nproc)

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed${NC}"
    exit 1
fi

# Create VPK
echo -e "${YELLOW}Creating VPK package...${NC}"
make vpk

if [ $? -ne 0 ]; then
    echo -e "${RED}VPK creation failed${NC}"
    exit 1
fi

echo -e "${GREEN}Build complete!${NC}"
echo -e "${GREEN}VPK file: ${BUILD_DIR}/2ship2harkinian.vpk${NC}"
echo ""
echo "To install on PS Vita:"
echo "1. Enable HENkaku on your PS Vita"
echo "2. Install VitaShell"
echo "3. Transfer 2ship2harkinian.vpk to your Vita"
echo "4. Install the VPK using VitaShell"