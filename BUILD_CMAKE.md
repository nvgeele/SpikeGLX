# CMake Build Instructions for SpikeGLX

This document provides instructions for building SpikeGLX using CMake instead of qmake.

## Prerequisites

### Required Software

- **CMake** 3.21 or later
- **Qt 6.9.1** or compatible version
- **C++ Compiler** with C++17 support:
  - Windows: MSVC 2019+ or MinGW-w64
  - Linux: GCC 7+ or Clang 5+
  - macOS: Xcode 10+

### Platform-Specific Requirements

#### Windows
- Visual Studio 2019 or later (or MinGW-w64)
- Qt 6.9.1 for Windows
- NeuropixAPI library (provided in `IMEC/` directory)
- National Instruments DAQmx drivers (if using hardware)
- VISA library (if using VISA support)

#### Linux
- Qt 6.9.1 development packages
- OpenGL development libraries
- Standard build tools (gcc, make)

#### macOS
- Xcode with command line tools
- Qt 6.9.1 for macOS
- Homebrew (optional, for dependencies)

## Build Configuration Options

The following CMake options control feature availability:

| Option | Default | Description |
|--------|---------|-------------|
| `HAVE_IMEC` | ON | Enable IMEC Neuropixels probe support |
| `HAVE_VISA` | ON | Enable VISA library support |
| `HAVE_NIDAQmx` | ON | Enable National Instruments DAQ support |
| `DO_SNAPSHOTS` | OFF | Enable snapshot diagnostics |

## Building on Windows

### Method 1: Visual Studio (Recommended)

1. **Configure the project with CMake:**
   ```cmd
   mkdir build
   cd build
   cmake -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH="C:/Qt/6.9.1/msvc2019_64" ..
   ```

   For 32-bit builds:
   ```cmd
   cmake -G "Visual Studio 17 2022" -A Win32 -DCMAKE_PREFIX_PATH="C:/Qt/6.9.1/msvc2019" ..
   ```

2. **Build the project:**
   ```cmd
   cmake --build . --config Release
   ```

   Or open `SpikeGLX.sln` in Visual Studio and build from the IDE.

3. **Executable location:**
   - The compiled executable will be in `build/bin/Release/SpikeGLX.exe`

### Method 2: MinGW

1. **Configure with MinGW Makefiles:**
   ```cmd
   mkdir build
   cd build
   cmake -G "MinGW Makefiles" -DCMAKE_PREFIX_PATH="C:/Qt/6.9.1/mingw_64" -DCMAKE_BUILD_TYPE=Release ..
   ```

2. **Build:**
   ```cmd
   cmake --build .
   ```

3. **Executable location:**
   - The compiled executable will be in `build/bin/SpikeGLX.exe`

### Method 3: Ninja (Fast builds)

1. **Configure with Ninja:**
   ```cmd
   mkdir build
   cd build
   cmake -G "Ninja" -DCMAKE_PREFIX_PATH="C:/Qt/6.9.1/msvc2019_64" -DCMAKE_BUILD_TYPE=Release ..
   ```

2. **Build:**
   ```cmd
   ninja
   ```

## Building on Linux

1. **Install dependencies:**
   ```bash
   # Ubuntu/Debian
   sudo apt install cmake build-essential qt6-base-dev qt6-svg-dev libgl1-mesa-dev
   
   # Fedora
   sudo dnf install cmake gcc-c++ qt6-qtbase-devel qt6-qtsvg-devel mesa-libGL-devel
   
   # Arch Linux
   sudo pacman -S cmake gcc qt6-base qt6-svg mesa
   ```

2. **Configure and build:**
   ```bash
   mkdir build
   cd build
   cmake -DCMAKE_BUILD_TYPE=Release ..
   cmake --build . -j$(nproc)
   ```

3. **Executable location:**
   - The compiled executable will be in `build/bin/SpikeGLX`

## Building on macOS

1. **Install dependencies:**
   ```bash
   # Using Homebrew
   brew install cmake qt@6
   ```

2. **Configure and build:**
   ```bash
   mkdir build
   cd build
   cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$(brew --prefix qt@6)" ..
   cmake --build . -j$(sysctl -n hw.ncpu)
   ```

3. **Executable location:**
   - The application bundle will be in `build/bin/SpikeGLX.app`

## Build Types

CMake supports different build configurations:

- **Release** (default, optimized): `-DCMAKE_BUILD_TYPE=Release`
- **Debug** (with debug symbols): `-DCMAKE_BUILD_TYPE=Debug`
- **RelWithDebInfo** (optimized with debug info): `-DCMAKE_BUILD_TYPE=RelWithDebInfo`
- **MinSizeRel** (optimized for size): `-DCMAKE_BUILD_TYPE=MinSizeRel`

## Disabling Optional Features

To build without certain hardware support:

```bash
# Build without IMEC support
cmake -DHAVE_IMEC=OFF ..

# Build without NI-DAQ support (creates SpikeGLX_NISIM target)
cmake -DHAVE_NIDAQmx=OFF ..

# Build without VISA support
cmake -DHAVE_VISA=OFF ..

# Combine multiple options
cmake -DHAVE_IMEC=OFF -DHAVE_VISA=OFF -DHAVE_NIDAQmx=OFF ..
```

## Deployment

### Windows Deployment

After building, you need to deploy Qt dependencies:

1. **Using windeployqt (recommended):**
   ```cmd
   cd build/bin/Release
   windeployqt SpikeGLX.exe
   ```

2. **Manual deployment:**
   - Copy required Qt DLLs from Qt installation
   - Copy NeuropixAPI DLL from `IMEC/` directory
   - Copy NIDAQmx DLLs if using hardware support

### Linux Deployment

Use `linuxdeployqt` or similar tools:
```bash
linuxdeployqt build/bin/SpikeGLX
```

### macOS Deployment

Use `macdeployqt` to create a deployable app bundle:
```bash
macdeployqt build/bin/SpikeGLX.app
```

## Troubleshooting

### Qt Not Found

If CMake cannot find Qt, explicitly set the Qt path:
```bash
cmake -DCMAKE_PREFIX_PATH="/path/to/Qt/6.9.1/msvc2019_64" ..
```

### Library Not Found (Windows)

Ensure that:
- NeuropixAPI libraries are in `IMEC/` directory
- NIDAQmx is properly installed
- Library architecture (x86/x64) matches your build configuration

### OpenGL Issues

On some systems, you may need to install OpenGL development packages:
```bash
# Ubuntu/Debian
sudo apt install libgl1-mesa-dev libglu1-mesa-dev

# Fedora
sudo dnf install mesa-libGL-devel mesa-libGLU-devel
```

### Header Files Not Found

If you see errors about missing headers, ensure all `Src-*` directories are properly included. This should be automatic with the provided `CMakeLists.txt`.

## Cleaning Build Directory

To start fresh:
```bash
# Remove build directory completely
rm -rf build

# Or use CMake clean
cd build
cmake --build . --target clean
```

## IDE Integration

### Visual Studio Code

1. Install CMake Tools extension
2. Open the project folder
3. Configure with CMake: Ctrl+Shift+P → "CMake: Configure"
4. Build with CMake: Ctrl+Shift+P → "CMake: Build"

### CLion

CLion has built-in CMake support:
1. Open the project folder
2. CLion will automatically detect `CMakeLists.txt`
3. Use the Run/Debug configurations to build and run

### Qt Creator

Qt Creator can open CMake projects directly:
1. File → Open File or Project
2. Select `CMakeLists.txt`
3. Configure build settings
4. Build and run normally

## Comparing with qmake Build

Key differences from the qmake build system:

| Aspect | qmake (old) | CMake (new) |
|--------|-------------|-------------|
| Build system | Qt-specific | Cross-platform standard |
| Configuration | `.pro` and `.pri` files | `CMakeLists.txt` |
| IDE support | Qt Creator native | All major IDEs |
| Generator support | qmake only | Multiple (Ninja, MSBuild, Make, etc.) |
| Dependency management | Manual INCLUDEPATH | Automatic with `target_link_libraries` |

## Advanced Options

### Custom Installation Path

```bash
cmake -DCMAKE_INSTALL_PREFIX=/custom/path ..
cmake --build .
cmake --install .
```

### Verbose Build Output

```bash
cmake --build . --verbose
```

### Parallel Builds

```bash
# Windows (MSVC)
cmake --build . --config Release -- /m

# Linux/macOS (Make)
cmake --build . -j$(nproc)

# Ninja (any platform)
ninja -j4
```

### Generate Compile Commands (for LSP/IDE)

```bash
cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON ..
```

This creates `compile_commands.json` for use with clangd, LSP servers, and IDEs.

## Migration Notes

If you're migrating from the qmake build system:

1. **Build directories**: CMake uses out-of-source builds by default (recommended)
2. **Configuration**: Options are now set via CMake options instead of editing `.pro` files
3. **Platform detection**: Automatic in CMake vs manual `win32{}` blocks in qmake
4. **No more `.pri` files**: Source lists are now in `CMakeLists.txt`
5. **Qt tools**: MOC, UIC, RCC are automatically invoked via `CMAKE_AUTOMOC`, `CMAKE_AUTOUIC`, `CMAKE_AUTORCC`

## Support

For issues related to:
- **CMake build system**: Check this document and CMake documentation
- **SpikeGLX functionality**: See main README.md and project documentation
- **Qt-related issues**: Check Qt 6.9 documentation

## See Also

- [AGENTS.md](AGENTS.md) - Development guidelines for AI coding agents
- [README.md](README.md) - General project information
- [Agenda.txt](Agenda.txt) - Release notes and changelog
