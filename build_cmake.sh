#!/bin/bash
# Build script for SpikeGLX using CMake on Linux/macOS
# This script helps configure and build SpikeGLX with common settings

echo "========================================"
echo "SpikeGLX CMake Build Script"
echo "========================================"
echo ""

# Detect OS
OS_TYPE=$(uname -s)
if [[ "$OS_TYPE" == "Darwin" ]]; then
    echo "Platform: macOS"
    # Try to find Qt via Homebrew
    if command -v brew &> /dev/null; then
        QT_PATH=$(brew --prefix qt@6 2>/dev/null)
        if [ -n "$QT_PATH" ]; then
            CMAKE_PREFIX_PATH="-DCMAKE_PREFIX_PATH=$QT_PATH"
            echo "Qt found at: $QT_PATH"
        fi
    fi
elif [[ "$OS_TYPE" == "Linux" ]]; then
    echo "Platform: Linux"
else
    echo "Platform: $OS_TYPE"
fi
echo ""

# Ask for build configuration
echo "Select build configuration:"
echo "[1] Release (optimized, recommended)"
echo "[2] Debug (with debug symbols)"
echo "[3] RelWithDebInfo (optimized + debug symbols)"
echo ""
read -p "Enter choice [1-3] (default 1): " BUILD_CONFIG

case $BUILD_CONFIG in
    2) CMAKE_BUILD_TYPE="Debug" ;;
    3) CMAKE_BUILD_TYPE="RelWithDebInfo" ;;
    *) CMAKE_BUILD_TYPE="Release" ;;
esac

echo ""
echo "Selected: $CMAKE_BUILD_TYPE"
echo ""

# Hardware support options
echo "Hardware support options:"
echo ""
read -p "Enable IMEC probe support? [Y/n]: " HAVE_IMEC
read -p "Enable NI-DAQmx support? [Y/n]: " HAVE_NIDAQMX
read -p "Enable VISA library support? [Y/n]: " HAVE_VISA

# Default to ON if not specified
HAVE_IMEC=${HAVE_IMEC:-Y}
HAVE_NIDAQMX=${HAVE_NIDAQMX:-Y}
HAVE_VISA=${HAVE_VISA:-Y}

# Convert to CMake boolean
IMEC_OPT="-DHAVE_IMEC=OFF"
[[ "${HAVE_IMEC^^}" == "Y" ]] && IMEC_OPT="-DHAVE_IMEC=ON"

NIDAQMX_OPT="-DHAVE_NIDAQmx=OFF"
[[ "${HAVE_NIDAQMX^^}" == "Y" ]] && NIDAQMX_OPT="-DHAVE_NIDAQmx=ON"

VISA_OPT="-DHAVE_VISA=OFF"
[[ "${HAVE_VISA^^}" == "Y" ]] && VISA_OPT="-DHAVE_VISA=ON"

# Detect number of CPU cores
if [[ "$OS_TYPE" == "Darwin" ]]; then
    NCPUS=$(sysctl -n hw.ncpu)
else
    NCPUS=$(nproc)
fi

# Create build directory
mkdir -p build
cd build

echo ""
echo "========================================"
echo "Configuring CMake..."
echo "========================================"
echo ""
echo "Build Type: $CMAKE_BUILD_TYPE"
echo "IMEC Support: $HAVE_IMEC"
echo "NI-DAQmx Support: $HAVE_NIDAQMX"
echo "VISA Support: $HAVE_VISA"
echo "CPU Cores: $NCPUS"
echo ""

# Configure with CMake
cmake -DCMAKE_BUILD_TYPE=$CMAKE_BUILD_TYPE \
      $CMAKE_PREFIX_PATH \
      $IMEC_OPT \
      $NIDAQMX_OPT \
      $VISA_OPT \
      ..

if [ $? -ne 0 ]; then
    echo ""
    echo "========================================"
    echo "ERROR: CMake configuration failed!"
    echo "========================================"
    cd ..
    exit 1
fi

echo ""
echo "========================================"
echo "Configuration successful!"
echo "========================================"
echo ""

# Ask if user wants to build now
read -p "Build now? [Y/n]: " BUILD_NOW
BUILD_NOW=${BUILD_NOW:-Y}

if [[ "${BUILD_NOW^^}" == "N" ]]; then
    echo ""
    echo "To build later, run:"
    echo "  cd build"
    echo "  cmake --build . -j$NCPUS"
    echo ""
    cd ..
    exit 0
fi

echo ""
echo "========================================"
echo "Building with $NCPUS cores..."
echo "========================================"
echo ""

# Build the project
cmake --build . -j$NCPUS

if [ $? -ne 0 ]; then
    echo ""
    echo "========================================"
    echo "ERROR: Build failed!"
    echo "========================================"
    cd ..
    exit 1
fi

echo ""
echo "========================================"
echo "Build successful!"
echo "========================================"
echo ""

if [[ "$OS_TYPE" == "Darwin" ]]; then
    echo "Application bundle location:"
    echo "  build/bin/SpikeGLX.app"
    echo ""
    echo "To run:"
    echo "  open build/bin/SpikeGLX.app"
else
    echo "Executable location:"
    echo "  build/bin/SpikeGLX"
    echo ""
    echo "To run:"
    echo "  ./build/bin/SpikeGLX"
fi
echo ""

cd ..
