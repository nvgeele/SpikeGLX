# SpikeGLX Agent Guidelines

This document provides guidelines for AI coding agents working on the SpikeGLX codebase.

## Project Overview

SpikeGLX is a Qt-based C++ desktop application for extracellular neural probe recording, supporting Neuropixels probes (IMEC), OneBoxes, and NI-DAQ devices. The application handles high-channel-count data acquisition with real-time visualization and filtering.

**Current Version:** v20260115 with NeuropixAPI v4.1.3  
**Qt Version:** 6.9.1  
**Build Systems:** CMake (recommended) or qmake (legacy)

## Build Commands

### CMake Build (Recommended)

**Windows with Visual Studio:**
```cmd
mkdir build
cd build
cmake -G "Visual Studio 17 2022" -A x64 -DCMAKE_PREFIX_PATH="C:/Qt/6.9.1/msvc2019_64" ..
cmake --build . --config Release
```

**Windows with MinGW:**
```cmd
mkdir build
cd build
cmake -G "MinGW Makefiles" -DCMAKE_PREFIX_PATH="C:/Qt/6.9.1/mingw_64" -DCMAKE_BUILD_TYPE=Release ..
cmake --build .
```

**Linux:**
```bash
mkdir build
cd build
cmake -DCMAKE_BUILD_TYPE=Release ..
cmake --build . -j$(nproc)
```

**macOS:**
```bash
mkdir build
cd build
cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$(brew --prefix qt@6)" ..
cmake --build . -j$(sysctl -n hw.ncpu)
```

**CMake Build Options:**
- `-DHAVE_IMEC=ON/OFF` - Enable IMEC probe support (default: ON)
- `-DHAVE_VISA=ON/OFF` - Enable VISA library support (default: ON)
- `-DHAVE_NIDAQmx=ON/OFF` - Enable National Instruments DAQ support (default: ON)
- `-DDO_SNAPSHOTS=ON/OFF` - Enable snapshot diagnostics (default: OFF)

See [BUILD_CMAKE.md](BUILD_CMAKE.md) for complete CMake build instructions.

### qmake Build (Legacy)

```bash
# Configure and build (Unix/Linux)
qmake SpikeGLX40.pro
make

# Configure and build (Windows with MinGW)
qmake SpikeGLX40.pro
mingw32-make

# Configure and build (Windows with MSVC)
qmake SpikeGLX40.pro
nmake
```

**Build Targets:**
```bash
# Clean build artifacts
make clean         # Unix/Linux
mingw32-make clean # Windows MinGW
nmake clean        # Windows MSVC

# Debug build (configured via CONFIG in .pro file)
qmake CONFIG+=debug SpikeGLX40.pro
make

# Release build
qmake CONFIG+=release SpikeGLX40.pro
make
```

### Windows Deployment

```bash
# Deploy Qt dependencies (Windows only)
deploy_6.bat

# Or with CMake build:
cd build/bin/Release
windeployqt SpikeGLX.exe
```

### Build Configuration

The build supports these important defines:
- `HAVE_IMEC` - Enable IMEC probe support
- `HAVE_VISA` - Enable VISA library support
- `HAVE_NIDAQmx` - Enable National Instruments DAQ support
- `OPENGL54` - Enable OpenGL widget support
- `__WINDOWS_DS__` - Enable Windows DirectSound for audio

## Testing

**Note:** This project does not have a formal automated testing framework. Testing is performed manually through the application interface and with real hardware.

When making changes:
1. Build the application and verify no compilation errors
2. Test affected functionality manually through the GUI
3. If touching data acquisition code, test with appropriate hardware (IMEC/NI-DAQ)
4. Verify changes don't break existing workflows

## Code Style Guidelines

### General Conventions

- **Indentation:** 4 spaces (no tabs) - enforced by `.editorconfig`
- **Line endings:** CRLF for Windows compatibility
- **Encoding:** UTF-8
- **File organization:** One class per .h/.cpp file pair typically

### Naming Conventions

**Classes:**
- PascalCase for class names: `MainApp`, `DataFile`, `GraphsWindow`
- Qt classes often have descriptive suffixes: `Window`, `Ctl` (Controller), `Dlg` (Dialog)

**Variables:**
- camelCase for local variables: `sampCt`, `binFile`, `trgChan`
- Member variables: no special prefix/suffix (direct camelCase)
- Constants/Enums: Use descriptive names, often with uppercase for preprocessor defines

**Functions:**
- camelCase for methods: `openForRead()`, `makePathAbsolute()`, `dataDirDlg()`
- Getters often use "get" prefix: `getDataDir()`, `getRun()`
- Qt slots/signals follow Qt conventions

**Namespaces:**
- Used sparingly, typically PascalCase: `namespace Util`

### Headers and Includes

**Include guards:** Use traditional `#ifndef` guards
```cpp
#ifndef MAINAPP_H
#define MAINAPP_H
// ...
#endif  // MAINAPP_H
```

**Include order:**
1. Generated UI headers (from Qt Designer)
2. Project headers (local includes)
3. Qt headers
4. Standard library headers

Example:
```cpp
#include "ui_RunStartupWin.h"

#include "Util.h"
#include "MainApp.h"
#include "ConsoleWindow.h"

#include <QApplication>
#include <QMessageBox>
#include <QSettings>
```

**Include paths:** All source directories are in `INCLUDEPATH`, so use direct filenames:
```cpp
#include "DataFile.h"  // Not "../Src-datafile/DataFile.h"
```

### Types and Qt Integration

**Qt types:** Prefer Qt types for Qt-related code
- `QString` over `std::string`
- `QVector`, `QList` over STL containers when working with Qt APIs
- `qint16`, `qint64` for explicit sized integers

**Smart pointers:** Manual memory management is common (Qt's parent-child ownership)
```cpp
Run *run;  // Owned by MainApp, deleted in destructor
```

### Comments and Documentation

**Comment style:**
- Use C++ style `//` for single-line comments
- Use block comments `/* */` for section headers and multi-line explanations
- Section dividers are common:
```cpp
/* ---------------------------------------------------------------- */
/* MainApp -------------------------------------------------------- */
/* ---------------------------------------------------------------- */
```

**Function comments:** Not required but helpful for complex algorithms. Focus on "why" not "what".

### Error Handling

**Logging system:** Use the `Util::Log` classes
```cpp
Error() << "openForRead error: " << error;
Warning() << "Configuration issue detected";
Debug() << "Processing sample " << sampCt;
```

**Return values:** 
- Functions return `bool` for success/failure with error strings passed by reference
- Qt signals/slots for asynchronous error handling
```cpp
bool openForRead( QString &error, const QString &filename );
```

**Qt error handling:** Use Qt's error mechanisms (signals, error strings) rather than exceptions

### Qt-Specific Patterns

**Signals and Slots:**
- Use Qt's signal-slot mechanism for communication between components
- Helper macros: `ConnectUI()`, `Connect()` (see Util.h)

**UI files:**
- Use Qt Designer (.ui files) for complex dialogs and windows
- Access via `Ui::` namespace

**Settings:**
- Use `QSettings` for persistent configuration
- Macro helper: `STDSETTINGS( S, name )`

### Memory Management

**Qt parent-child ownership:** Qt objects with parents are auto-deleted
```cpp
new RunToolbar( this, p );  // 'this' owns the toolbar
```

**Manual management:** Check for null before delete
```cpp
if( dfw ) {
    delete dfw;
    dfw = 0;
}
```

### Threading and Synchronization

**Qt threading:** Use `QThread`, `QMutex`, `QMutexLocker`
```cpp
QMutexLocker ml( &remoteMtx );
```

**Worker objects:** Common pattern for background processing with Qt signals

## Directory Structure

```
SpikeGLX/
├── Src-main/           # Application entry and core (MainApp, Util)
├── Src-datafile/       # Data file I/O (DataFile, DFName)
├── Src-graphs/         # Visualization (GraphsWindow, GraphFetcher)
├── Src-params/         # Parameter management (DAQ::Params, Subset)
├── Src-run/            # Runtime/acquisition (Run, CimAcqImec, CniAcqDmx)
├── Src-audio/          # Audio output (AOCtl, RtAudio integration)
├── Src-filters/        # Signal processing (CAR, Biquad)
├── Src-gates/          # Gate/timing control
├── Src-triggers/       # Trigger systems (TTL, TCP, Spike, Timed)
├── Src-gui_tools/      # GUI utilities (QLED, ClickableLabel)
├── Src-imro/           # IMEC probe configuration (IMROTbl_*)
├── Src-shank/          # Shank visualization
├── Src-remote/         # Remote control API (CmdServer, RgtServer)
├── Src-verify/         # SHA1 and Par2 verification
├── Forms/              # Qt Designer UI files (*.ui)
├── Resources/          # Qt resources (*.qrc)
└── IMEC/, NI/          # Hardware API libraries
```

## Important Files

- `CMakeLists.txt` - Main CMake build configuration (recommended)
- `SpikeGLX40.pro` - Main qmake project file (legacy)
- `Src-*/*.pri` - Module-specific source lists (qmake only)
- `Src-main/Version.h` - Version and API information
- `Src-main/Util.h` - Global utilities and logging
- `Agenda.txt` - Release notes and changelog
- `BUILD_CMAKE.md` - Detailed CMake build instructions

## Common Pitfalls

1. **Include paths:** Don't use relative paths; all Src-* dirs are in INCLUDEPATH
2. **Qt ownership:** Be aware of parent-child relationships to avoid double-deletion
3. **Thread safety:** UI updates must happen on main thread; use signals/slots
4. **Settings:** Always use `QSettings` for persistence, not manual file I/O
5. **Platform differences:** Code must work on Windows, Linux, and macOS
6. **Hardware dependencies:** Some code is conditional on HAVE_IMEC, HAVE_NIDAQmx defines

## Additional Resources

- [SpikeGLX Documentation](http://billkarsh.github.io/SpikeGLX)
- [Qt 6.9 Documentation](https://doc.qt.io/qt-6/)
- [Neuropixels Discord](https://discord.gg/jmnneS85CY)
