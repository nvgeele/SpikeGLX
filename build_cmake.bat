@echo off
REM Build script for SpikeGLX using CMake on Windows
REM This script helps configure and build SpikeGLX with common settings

echo ========================================
echo SpikeGLX CMake Build Script for Windows
echo ========================================
echo.

REM Check for Qt installation path
set QT_PATH=C:\Qt\6.9.1\msvc2019_64
if not exist "%QT_PATH%" (
    echo ERROR: Qt not found at %QT_PATH%
    echo Please edit this script and set QT_PATH to your Qt installation
    echo Example: set QT_PATH=C:\Qt\6.9.1\msvc2019_64
    pause
    exit /b 1
)

REM Ask for build configuration
echo.
echo Select build configuration:
echo [1] Release (optimized, recommended)
echo [2] Debug (with debug symbols)
echo [3] RelWithDebInfo (optimized + debug symbols)
echo.
set /p BUILD_CONFIG="Enter choice [1-3]: "

if "%BUILD_CONFIG%"=="1" set CMAKE_BUILD_TYPE=Release
if "%BUILD_CONFIG%"=="2" set CMAKE_BUILD_TYPE=Debug
if "%BUILD_CONFIG%"=="3" set CMAKE_BUILD_TYPE=RelWithDebInfo

if not defined CMAKE_BUILD_TYPE (
    echo Invalid choice, using Release
    set CMAKE_BUILD_TYPE=Release
)

echo.
echo Selected: %CMAKE_BUILD_TYPE%
echo.

REM Ask for generator
echo Select build system:
echo [1] Visual Studio 2022 (recommended)
echo [2] Visual Studio 2019
echo [3] MinGW Makefiles
echo [4] Ninja (fast builds)
echo.
set /p GEN_CHOICE="Enter choice [1-4]: "

if "%GEN_CHOICE%"=="1" (
    set CMAKE_GENERATOR="Visual Studio 17 2022"
    set CMAKE_ARCH=-A x64
)
if "%GEN_CHOICE%"=="2" (
    set CMAKE_GENERATOR="Visual Studio 16 2019"
    set CMAKE_ARCH=-A x64
)
if "%GEN_CHOICE%"=="3" (
    set CMAKE_GENERATOR="MinGW Makefiles"
    set CMAKE_ARCH=
    set QT_PATH=C:\Qt\6.9.1\mingw_64
)
if "%GEN_CHOICE%"=="4" (
    set CMAKE_GENERATOR="Ninja"
    set CMAKE_ARCH=
)

if not defined CMAKE_GENERATOR (
    echo Invalid choice, using Visual Studio 2022
    set CMAKE_GENERATOR="Visual Studio 17 2022"
    set CMAKE_ARCH=-A x64
)

echo.
echo Selected: %CMAKE_GENERATOR%
echo.

REM Ask for hardware support options
echo.
echo Hardware support options:
echo.
set /p HAVE_IMEC="Enable IMEC probe support? [Y/n]: "
set /p HAVE_NIDAQMX="Enable NI-DAQmx support? [Y/n]: "
set /p HAVE_VISA="Enable VISA library support? [Y/n]: "

REM Default to ON if not specified
if /i "%HAVE_IMEC%"=="" set HAVE_IMEC=Y
if /i "%HAVE_NIDAQMX%"=="" set HAVE_NIDAQMX=Y
if /i "%HAVE_VISA%"=="" set HAVE_VISA=Y

REM Convert to CMake boolean
if /i "%HAVE_IMEC%"=="Y" (set IMEC_OPT=-DHAVE_IMEC=ON) else (set IMEC_OPT=-DHAVE_IMEC=OFF)
if /i "%HAVE_NIDAQMX%"=="Y" (set NIDAQMX_OPT=-DHAVE_NIDAQmx=ON) else (set NIDAQMX_OPT=-DHAVE_NIDAQmx=OFF)
if /i "%HAVE_VISA%"=="Y" (set VISA_OPT=-DHAVE_VISA=ON) else (set VISA_OPT=-DHAVE_VISA=OFF)

REM Create build directory
if not exist build mkdir build
cd build

echo.
echo ========================================
echo Configuring CMake...
echo ========================================
echo.
echo Qt Path: %QT_PATH%
echo Generator: %CMAKE_GENERATOR%
echo Build Type: %CMAKE_BUILD_TYPE%
echo IMEC Support: %HAVE_IMEC%
echo NI-DAQmx Support: %HAVE_NIDAQMX%
echo VISA Support: %HAVE_VISA%
echo.

REM Configure with CMake
cmake -G %CMAKE_GENERATOR% %CMAKE_ARCH% ^
      -DCMAKE_PREFIX_PATH="%QT_PATH%" ^
      -DCMAKE_BUILD_TYPE=%CMAKE_BUILD_TYPE% ^
      %IMEC_OPT% ^
      %NIDAQMX_OPT% ^
      %VISA_OPT% ^
      ..

if errorlevel 1 (
    echo.
    echo ========================================
    echo ERROR: CMake configuration failed!
    echo ========================================
    cd ..
    pause
    exit /b 1
)

echo.
echo ========================================
echo Configuration successful!
echo ========================================
echo.

REM Ask if user wants to build now
set /p BUILD_NOW="Build now? [Y/n]: "
if /i "%BUILD_NOW%"=="n" (
    echo.
    echo To build later, run:
    echo   cd build
    if "%CMAKE_GENERATOR%"=="Visual Studio 17 2022" (
        echo   cmake --build . --config %CMAKE_BUILD_TYPE%
    ) else if "%CMAKE_GENERATOR%"=="Visual Studio 16 2019" (
        echo   cmake --build . --config %CMAKE_BUILD_TYPE%
    ) else if "%CMAKE_GENERATOR%"=="MinGW Makefiles" (
        echo   cmake --build .
    ) else (
        echo   ninja
    )
    echo.
    cd ..
    pause
    exit /b 0
)

echo.
echo ========================================
echo Building...
echo ========================================
echo.

REM Build the project
if "%CMAKE_GENERATOR%"=="Visual Studio 17 2022" (
    cmake --build . --config %CMAKE_BUILD_TYPE%
) else if "%CMAKE_GENERATOR%"=="Visual Studio 16 2019" (
    cmake --build . --config %CMAKE_BUILD_TYPE%
) else if "%CMAKE_GENERATOR%"=="MinGW Makefiles" (
    cmake --build .
) else (
    ninja
)

if errorlevel 1 (
    echo.
    echo ========================================
    echo ERROR: Build failed!
    echo ========================================
    cd ..
    pause
    exit /b 1
)

echo.
echo ========================================
echo Build successful!
echo ========================================
echo.
echo Executable location:
if "%CMAKE_BUILD_TYPE%"=="Debug" (
    echo   build\bin\Debug\SpikeGLX.exe
) else (
    echo   build\bin\Release\SpikeGLX.exe
)
echo.

REM Ask if user wants to deploy Qt dependencies
set /p DEPLOY_NOW="Deploy Qt dependencies now? [Y/n]: "
if /i "%DEPLOY_NOW%"=="n" (
    echo.
    echo To deploy later, run:
    echo   cd build\bin\%CMAKE_BUILD_TYPE%
    echo   windeployqt SpikeGLX.exe
    echo.
    cd ..
    pause
    exit /b 0
)

echo.
echo ========================================
echo Deploying Qt dependencies...
echo ========================================
echo.

cd bin\%CMAKE_BUILD_TYPE%
windeployqt SpikeGLX.exe

if errorlevel 1 (
    echo.
    echo ========================================
    echo WARNING: Deployment may have issues
    echo ========================================
    echo Make sure windeployqt is in your PATH
    echo.
) else (
    echo.
    echo ========================================
    echo Deployment successful!
    echo ========================================
    echo.
    echo Ready to run: build\bin\%CMAKE_BUILD_TYPE%\SpikeGLX.exe
    echo.
)

cd ..\..\..
pause
