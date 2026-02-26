cmake_minimum_required(VERSION 3.21)

# Project information
project(SpikeGLX VERSION 20260115 LANGUAGES CXX C)

# C++ Standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Build options
option(HAVE_IMEC "Enable IMEC probe support" ON)
option(HAVE_VISA "Enable VISA library support" OFF)
option(HAVE_NIDAQmx "Enable National Instruments DAQ support" OFF)
option(DO_SNAPSHOTS "Enable snapshot diagnostics" OFF)

# Set output directories
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)

# Qt configuration
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)

# Tell AUTOUIC where to find .ui files
set(CMAKE_AUTOUIC_SEARCH_PATHS ${CMAKE_CURRENT_SOURCE_DIR}/Forms)

# Find Qt6
find_package(Qt6 6.9 REQUIRED COMPONENTS
    Core
    Gui
    Widgets
    OpenGLWidgets
    Network
    Svg
)

# Find OpenGL
find_package(OpenGL REQUIRED)

# Platform-specific configurations
if(WIN32)
    # Windows-specific definitions
    add_compile_definitions(
        _CRT_SECURE_NO_WARNINGS
        WIN32
        OPENGL54
        __WINDOWS_DS__
    )
    
    # Add /FS flag for MSVC to allow parallel compilation
    # Add /MP flag for MSVC to enable multi-processor compilation
    if(MSVC)
        add_compile_options(/FS /MP)
    endif()

    # Set target name based on NIDAQmx support
    if(HAVE_NIDAQmx)
        set(TARGET_NAME "SpikeGLX")
    else()
        set(TARGET_NAME "SpikeGLX_NISIM")
    endif()
    
    # Enable large address awareness for 32-bit builds
    if(CMAKE_SIZEOF_VOID_P EQUAL 4)
        if(MSVC)
            set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} /LARGEADDRESSAWARE")
        elseif(MINGW)
            set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,--large-address-aware")
        endif()
    endif()
    
elseif(APPLE)
    add_compile_definitions(MACX OPENGL54)
    set(TARGET_NAME "SpikeGLX")
    
elseif(UNIX)
    add_compile_definitions(OPENGL54)
    set(TARGET_NAME "SpikeGLX")
endif()

# Optional defines
if(HAVE_IMEC)
    add_compile_definitions(HAVE_IMEC)
endif()

if(HAVE_VISA)
    add_compile_definitions(HAVE_VISA)
endif()

if(HAVE_NIDAQmx)
    add_compile_definitions(HAVE_NIDAQmx)
endif()

if(DO_SNAPSHOTS)
    add_compile_definitions(DO_SNAPSHOTS)
endif()

# Include directories
include_directories(
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-audio
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-datafile
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-filters
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-gates
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-graphs
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-gui_tools
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-imro
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-main
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-params
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-remote
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-run
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-shank
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-triggers
    ${CMAKE_CURRENT_SOURCE_DIR}/Src-verify
)

# Windows-only third-party includes
if(WIN32)
    include_directories(
        ${CMAKE_CURRENT_SOURCE_DIR}/RtAudio
        ${CMAKE_CURRENT_SOURCE_DIR}/Samplerate
    )
endif()

# Source files - Main modules
set(SOURCES_AUDIO
    Src-audio/AOCtl.cpp
    Src-audio/AODevRtAudio.cpp
)

set(HEADERS_AUDIO
    Src-audio/AOCtl.h
    Src-audio/AODevBase.h
    Src-audio/AODevRtAudio.h
    Src-audio/AODevSim.h
)

set(SOURCES_DATAFILE
    Src-datafile/DataFile.cpp
    Src-datafile/DataFile_Helpers.cpp
    Src-datafile/DataFileIMAP.cpp
    Src-datafile/DataFileIMLF.cpp
    Src-datafile/DataFileNI.cpp
    Src-datafile/DataFileOB.cpp
    Src-datafile/DFName.cpp
    Src-datafile/ExportCtl.cpp
    Src-datafile/SampleBufQ.cpp
)

set(HEADERS_DATAFILE
    Src-datafile/DataFile.h
    Src-datafile/DataFile_Helpers.h
    Src-datafile/DataFileIMAP.h
    Src-datafile/DataFileIMLF.h
    Src-datafile/DataFileNI.h
    Src-datafile/DataFileOB.h
    Src-datafile/DFName.h
    Src-datafile/ExportCtl.h
    Src-datafile/SampleBufQ.h
)

set(SOURCES_FILTERS
    Src-filters/Biquad.cpp
    Src-filters/CAR.cpp
)

set(HEADERS_FILTERS
    Src-filters/Biquad.h
    Src-filters/CAR.h
)

set(SOURCES_GATES
    Src-gates/GateBase.cpp
    Src-gates/GateImmed.cpp
    Src-gates/GateTCP.cpp
)

set(HEADERS_GATES
    Src-gates/GateBase.h
    Src-gates/GateImmed.h
    Src-gates/GateTCP.h
)

set(SOURCES_GRAPHS
    Src-graphs/ColorTTLCtl.cpp
    Src-graphs/FileViewerWindow.cpp
    Src-graphs/FVScanGrp.cpp
    Src-graphs/FVToolbar.cpp
    Src-graphs/GraphFetcher.cpp
    Src-graphs/GraphStats.cpp
    Src-graphs/GraphsWindow.cpp
    Src-graphs/GWLEDWidget.cpp
    Src-graphs/GWSelectWidget.cpp
    Src-graphs/MGraph.cpp
    Src-graphs/MNavbar.cpp
    Src-graphs/RunToolbar.cpp
    Src-graphs/SOCtl.cpp
    Src-graphs/SOGraph.cpp
    Src-graphs/SVGrafsM.cpp
    Src-graphs/SVGrafsM_Im.cpp
    Src-graphs/SVGrafsM_Ni.cpp
    Src-graphs/SVGrafsM_Ob.cpp
    Src-graphs/SView.cpp
    Src-graphs/SVToolsM.cpp
    Src-graphs/WrapBuffer.cpp
)

set(HEADERS_GRAPHS
    Src-graphs/ColorTTLCtl.h
    Src-graphs/FileViewerWindow.h
    Src-graphs/FVScanGrp.h
    Src-graphs/FVToolbar.h
    Src-graphs/GraphFetcher.h
    Src-graphs/GraphStats.h
    Src-graphs/GraphsWindow.h
    Src-graphs/GWLEDWidget.h
    Src-graphs/GWSelectWidget.h
    Src-graphs/MGraph.h
    Src-graphs/MNavbar.h
    Src-graphs/RunToolbar.h
    Src-graphs/SOCtl.h
    Src-graphs/SOGraph.h
    Src-graphs/SVGrafsM.h
    Src-graphs/SVGrafsM_Im.h
    Src-graphs/SVGrafsM_Ni.h
    Src-graphs/SVGrafsM_Ob.h
    Src-graphs/SView.h
    Src-graphs/SVToolsM.h
    Src-graphs/Vec2.h
    Src-graphs/WrapBuffer.h
)

set(SOURCES_GUI_TOOLS
    Src-gui_tools/ClickableLabel.cpp
    Src-gui_tools/QLED.cpp
    Src-gui_tools/TimedTextUpdate.cpp
)

set(HEADERS_GUI_TOOLS
    Src-gui_tools/ClickableLabel.h
    Src-gui_tools/QLED.h
    Src-gui_tools/SignalBlocker.h
    Src-gui_tools/TabPage.h
    Src-gui_tools/TimedTextUpdate.h
)

set(SOURCES_IMRO
    Src-imro/IMROEditor_T0.cpp
    Src-imro/IMROEditor_T1110.cpp
    Src-imro/IMROEditor_T21.cpp
    Src-imro/IMROEditor_T24.cpp
    Src-imro/IMROEditorLaunch.cpp
    Src-imro/IMROTbl.cpp
    Src-imro/IMROTbl_T0base.cpp
    Src-imro/IMROTbl_T1100.cpp
    Src-imro/IMROTbl_T1110.cpp
    Src-imro/IMROTbl_T1120.cpp
    Src-imro/IMROTbl_T1121.cpp
    Src-imro/IMROTbl_T1122.cpp
    Src-imro/IMROTbl_T1123.cpp
    Src-imro/IMROTbl_T1200.cpp
    Src-imro/IMROTbl_T1221.cpp
    Src-imro/IMROTbl_T2003.cpp
    Src-imro/IMROTbl_T2013.cpp
    Src-imro/IMROTbl_T2020.cpp
    Src-imro/IMROTbl_T21.cpp
    Src-imro/IMROTbl_T21base.cpp
    Src-imro/IMROTbl_T24.cpp
    Src-imro/IMROTbl_T24base.cpp
    Src-imro/IMROTbl_T3010base.cpp
    Src-imro/IMROTbl_T3020base.cpp
    Src-imro/IMROTbl_T3A.cpp
    Src-imro/ProbeTable.cpp
)

set(HEADERS_IMRO
    Src-imro/IMROEditor_T0.h
    Src-imro/IMROEditor_T1110.h
    Src-imro/IMROEditor_T21.h
    Src-imro/IMROEditor_T24.h
    Src-imro/IMROEditorLaunch.h
    Src-imro/IMROTbl.h
    Src-imro/IMROTbl_T0.h
    Src-imro/IMROTbl_T0base.h
    Src-imro/IMROTbl_T1020.h
    Src-imro/IMROTbl_T1030.h
    Src-imro/IMROTbl_T1100.h
    Src-imro/IMROTbl_T1110.h
    Src-imro/IMROTbl_T1120.h
    Src-imro/IMROTbl_T1121.h
    Src-imro/IMROTbl_T1122.h
    Src-imro/IMROTbl_T1123.h
    Src-imro/IMROTbl_T1200.h
    Src-imro/IMROTbl_T1221.h
    Src-imro/IMROTbl_T1300.h
    Src-imro/IMROTbl_T2003.h
    Src-imro/IMROTbl_T2013.h
    Src-imro/IMROTbl_T2020.h
    Src-imro/IMROTbl_T21.h
    Src-imro/IMROTbl_T21base.h
    Src-imro/IMROTbl_T24.h
    Src-imro/IMROTbl_T24base.h
    Src-imro/IMROTbl_T3010.h
    Src-imro/IMROTbl_T3010base.h
    Src-imro/IMROTbl_T3020.h
    Src-imro/IMROTbl_T3020base.h
    Src-imro/IMROTbl_T3A.h
    Src-imro/ProbeTable.h
)

set(SOURCES_MAIN
    Src-main/ConsoleWindow.cpp
    Src-main/DataDirCtl.cpp
    Src-main/main.cpp
    Src-main/Main_Actions.cpp
    Src-main/Main_Msg.cpp
    Src-main/Main_WinMenu.cpp
    Src-main/MainApp.cpp
    Src-main/MetricsWindow.cpp
    Src-main/MXLEDWidget.cpp
    Src-main/Util.cpp
    Src-main/Util_osdep.cpp
)

set(HEADERS_MAIN
    Src-main/ConsoleWindow.h
    Src-main/DataDirCtl.h
    Src-main/Main_Actions.h
    Src-main/Main_Msg.h
    Src-main/Main_WinMenu.h
    Src-main/MainApp.h
    Src-main/MetricsWindow.h
    Src-main/MXLEDWidget.h
    Src-main/Util.h
    Src-main/Version.h
)

set(SOURCES_PARAMS
    Src-params/ChanMap.cpp
    Src-params/ChanMapCtl.cpp
    Src-params/CimCfg.cpp
    Src-params/CniCfg.cpp
    Src-params/Config_devtab.cpp
    Src-params/Config_gatetab.cpp
    Src-params/Config_imtab.cpp
    Src-params/Config_nitab.cpp
    Src-params/Config_obxtab.cpp
    Src-params/Config_snstab.cpp
    Src-params/Config_synctab.cpp
    Src-params/Config_trigtab.cpp
    Src-params/ConfigCtl.cpp
    Src-params/ConfigSlotsCtl.cpp
    Src-params/DAQ.cpp
    Src-params/GeomMap.cpp
    Src-params/KVParams.cpp
    Src-params/SaveChansCtl.cpp
    Src-params/ShankMap.cpp
    Src-params/ShankMapCtl.cpp
    Src-params/SimProbes.cpp
    Src-params/SimProbesCtl.cpp
    Src-params/SnsMaps.cpp
    Src-params/Subset.cpp
    Src-params/WavePlanCtl.cpp
)

set(HEADERS_PARAMS
    Src-params/ChanMap.h
    Src-params/ChanMapCtl.h
    Src-params/CimCfg.h
    Src-params/CniCfg.h
    Src-params/Config_devtab.h
    Src-params/Config_gatetab.h
    Src-params/Config_imtab.h
    Src-params/Config_nitab.h
    Src-params/Config_obxtab.h
    Src-params/Config_snstab.h
    Src-params/Config_synctab.h
    Src-params/Config_trigtab.h
    Src-params/ConfigCtl.h
    Src-params/ConfigSlotsCtl.h
    Src-params/DAQ.h
    Src-params/GeomMap.h
    Src-params/KVParams.h
    Src-params/SaveChansCtl.h
    Src-params/SGLTypes.h
    Src-params/ShankMap.h
    Src-params/ShankMapCtl.h
    Src-params/SimProbes.h
    Src-params/SimProbesCtl.h
    Src-params/SnsMaps.h
    Src-params/Subset.h
    Src-params/WavePlanCtl.h
)

set(SOURCES_REMOTE
    Src-remote/CmdSrvDlg.cpp
    Src-remote/CmdServer.cpp
    Src-remote/RgtServer.cpp
    Src-remote/RgtSrvDlg.cpp
    Src-remote/SockUtil.cpp
)

set(HEADERS_REMOTE
    Src-remote/CmdSrvDlg.h
    Src-remote/CmdServer.h
    Src-remote/RgtServer.h
    Src-remote/RgtSrvDlg.h
    Src-remote/SockUtil.h
)

set(SOURCES_RUN
    Src-run/AIQ.cpp
    Src-run/CalSRate.cpp
    Src-run/CalSRateCtl.cpp
    Src-run/CimAcqImec.cpp
    Src-run/CimAcqImec_aux.cpp
    Src-run/CimAcqImec_probes_1t.cpp
    Src-run/CimAcqImec_probes_mt.cpp
    Src-run/CimAcqImec_start.cpp
    Src-run/CimAcqSim.cpp
    Src-run/CniAcqDmx.cpp
    Src-run/CniAcqSim.cpp
    Src-run/IMBISTCtl.cpp
    Src-run/IMFirmCtl.cpp
    Src-run/IMHSTCtl.cpp
    Src-run/IMReader.cpp
    Src-run/NIReader.cpp
    Src-run/Run.cpp
    Src-run/Stim.cpp
    Src-run/SvyPrb.cpp
    Src-run/Sync.cpp
)

set(HEADERS_RUN
    Src-run/AIQ.h
    Src-run/CalSRate.h
    Src-run/CalSRateCtl.h
    Src-run/CimAcq.h
    Src-run/CimAcqImec.h
    Src-run/CimAcqSim.h
    Src-run/CniAcq.h
    Src-run/CniAcqDmx.h
    Src-run/CniAcqSim.h
    Src-run/IMBISTCtl.h
    Src-run/IMFirmCtl.h
    Src-run/IMHSTCtl.h
    Src-run/IMReader.h
    Src-run/NIReader.h
    Src-run/Run.h
    Src-run/Stim.h
    Src-run/SvyPrb.h
    Src-run/Sync.h
)

set(SOURCES_SHANK
    Src-shank/Anatomy.cpp
    Src-shank/FVShankCtl.cpp
    Src-shank/FVShankCtl_Im.cpp
    Src-shank/FVShankCtl_Ni.cpp
    Src-shank/FVShankViewTab.cpp
    Src-shank/Heatmap.cpp
    Src-shank/ShankCtlBase.cpp
    Src-shank/ShankEditTab.cpp
    Src-shank/ShankView.cpp
    Src-shank/ShankViewLut.cpp
    Src-shank/ShankViewUtils.cpp
    Src-shank/SVShankCtl.cpp
    Src-shank/SVShankCtl_Im.cpp
    Src-shank/SVShankCtl_Ni.cpp
    Src-shank/SVShankViewTab.cpp
)

set(HEADERS_SHANK
    Src-shank/Anatomy.h
    Src-shank/FVShankCtl.h
    Src-shank/FVShankCtl_Im.h
    Src-shank/FVShankCtl_Ni.h
    Src-shank/FVShankViewTab.h
    Src-shank/Heatmap.h
    Src-shank/ShankCtlBase.h
    Src-shank/ShankEditTab.h
    Src-shank/ShankView.h
    Src-shank/ShankViewLut.h
    Src-shank/ShankViewUtils.h
    Src-shank/SVShankCtl.h
    Src-shank/SVShankCtl_Im.h
    Src-shank/SVShankCtl_Ni.h
    Src-shank/SVShankViewTab.h
)

set(SOURCES_TRIGGERS
    Src-triggers/TrigBase.cpp
    Src-triggers/TrigImmed.cpp
    Src-triggers/TrigSpike.cpp
    Src-triggers/TrigTCP.cpp
    Src-triggers/TrigTimed.cpp
    Src-triggers/TrigTTL.cpp
)

set(HEADERS_TRIGGERS
    Src-triggers/TrigBase.h
    Src-triggers/TrigImmed.h
    Src-triggers/TrigSpike.h
    Src-triggers/TrigTCP.h
    Src-triggers/TrigTimed.h
    Src-triggers/TrigTTL.h
)

set(SOURCES_VERIFY
    Src-verify/Par2Window.cpp
    Src-verify/SHA1.cpp
    Src-verify/Sha1Verifier.cpp
)

set(HEADERS_VERIFY
    Src-verify/Par2Window.h
    Src-verify/SHA1.h
    Src-verify/Sha1Verifier.h
)

# Windows-only third-party sources
if(WIN32)
    set(SOURCES_RTAUDIO
        RtAudio/asio.cpp
        RtAudio/asiodrivers.cpp
        RtAudio/asiolist.cpp
        RtAudio/iasiothiscallresolver.cpp
        RtAudio/RtAudio.cpp
    )
    
    set(HEADERS_RTAUDIO
        RtAudio/asio.h
        RtAudio/asiodrivers.h
        RtAudio/asiodrvr.h
        RtAudio/asiolist.h
        RtAudio/asiosys.h
        RtAudio/dsound.h
        RtAudio/FunctionDiscoveryKeys_devpkey.h
        RtAudio/ginclude.h
        RtAudio/iasiodrv.h
        RtAudio/iasiothiscallresolver.h
        RtAudio/RtAudio.h
    )
    
    set(SOURCES_SAMPLERATE
        Samplerate/samplerate.c
        Samplerate/src_linear.c
        Samplerate/src_sinc.c
        Samplerate/src_zoh.c
    )
    
    set(HEADERS_SAMPLERATE
        Samplerate/fastest_coeffs.h
        Samplerate/float_cast.h
        Samplerate/high_qual_coeffs.h
        Samplerate/mid_qual_coeffs.h
        Samplerate/samplerate.h
        Samplerate/samplerate_common.h
        Samplerate/samplerate_config.h
    )
endif()

# UI Forms
set(UI_FORMS
    Forms/AOWindow.ui
    Forms/CalSRateDlg.ui
    Forms/ChanListDialog.ui
    Forms/ChanMappingDlg.ui
    Forms/CmdSrvDialog.ui
    Forms/ColorTTLDialog.ui
    Forms/ConfigSlotsDialog.ui
    Forms/ConfigureDialog.ui
    Forms/DataDirDialog.ui
    Forms/DevTab.ui
    Forms/ExportDialog.ui
    Forms/FVShankViewTab.ui
    Forms/FVW_LinkDialog.ui
    Forms/FVW_MapDialog.ui
    Forms/FVW_OptionsDialog.ui
    Forms/FVW_NotesDialog.ui
    Forms/GateImmedPanel.ui
    Forms/GateTab.ui
    Forms/GateTCPPanel.ui
    Forms/HSSNDialog.ui
    Forms/IMBISTDlg.ui
    Forms/IMTab.ui
    Forms/IMFirmDlg.ui
    Forms/IMForceDlg.ui
    Forms/IMROEditor_T0.ui
    Forms/IMROEditor_T1110.ui
    Forms/IMROEditor_T21.ui
    Forms/IMROEditor_T24.ui
    Forms/IMSaveChansDlg.ui
    Forms/MetricsWindow.ui
    Forms/NITab.ui
    Forms/NISourceDlg.ui
    Forms/ObxTab.ui
    Forms/Par2Window.ui
    Forms/PsvPNDialog.ui
    Forms/RgtSrvDialog.ui
    Forms/RunStartupWin.ui
    Forms/SNSTab.ui
    Forms/ShankEditTab.ui
    Forms/ShankMappingDlg.ui
    Forms/ShankWindow.ui
    Forms/SimProbesDialog.ui
    Forms/SpikesWindow.ui
    Forms/SVShankViewTab.ui
    Forms/SyncTab.ui
    Forms/TrigImmedPanel.ui
    Forms/TrigSpikePanel.ui
    Forms/TrigTab.ui
    Forms/TrigTCPPanel.ui
    Forms/TrigTimedPanel.ui
    Forms/TrigTTLPanel.ui
    Forms/WavePlanDialog.ui
)

# Resource files
set(QRC_RESOURCES
    Resources/CommonResources.qrc
    Resources/QLED.qrc
)

if(WIN32)
    list(APPEND QRC_RESOURCES Resources/WindowsResources.qrc)
    set(WIN_RC_FILE Resources/WindowsResources/WinResources.rc)
endif()

# Combine all sources
set(ALL_SOURCES
    ${SOURCES_AUDIO}
    ${SOURCES_DATAFILE}
    ${SOURCES_FILTERS}
    ${SOURCES_GATES}
    ${SOURCES_GRAPHS}
    ${SOURCES_GUI_TOOLS}
    ${SOURCES_IMRO}
    ${SOURCES_MAIN}
    ${SOURCES_PARAMS}
    ${SOURCES_REMOTE}
    ${SOURCES_RUN}
    ${SOURCES_SHANK}
    ${SOURCES_TRIGGERS}
    ${SOURCES_VERIFY}
)

set(ALL_HEADERS
    ${HEADERS_AUDIO}
    ${HEADERS_DATAFILE}
    ${HEADERS_FILTERS}
    ${HEADERS_GATES}
    ${HEADERS_GRAPHS}
    ${HEADERS_GUI_TOOLS}
    ${HEADERS_IMRO}
    ${HEADERS_MAIN}
    ${HEADERS_PARAMS}
    ${HEADERS_REMOTE}
    ${HEADERS_RUN}
    ${HEADERS_SHANK}
    ${HEADERS_TRIGGERS}
    ${HEADERS_VERIFY}
)

# Add Windows-only sources
if(WIN32)
    list(APPEND ALL_SOURCES ${SOURCES_RTAUDIO} ${SOURCES_SAMPLERATE})
    list(APPEND ALL_HEADERS ${HEADERS_RTAUDIO} ${HEADERS_SAMPLERATE})
endif()

# Create executable
if(WIN32)
    add_executable(${TARGET_NAME} WIN32
        ${ALL_SOURCES}
        ${ALL_HEADERS}
        ${UI_FORMS}
        ${QRC_RESOURCES}
        ${WIN_RC_FILE}
    )
elseif(APPLE)
    add_executable(${TARGET_NAME} MACOSX_BUNDLE
        ${ALL_SOURCES}
        ${ALL_HEADERS}
        ${UI_FORMS}
        ${QRC_RESOURCES}
    )
    set_target_properties(${TARGET_NAME} PROPERTIES
        MACOSX_BUNDLE_ICON_FILE SpikeGL.icns
    )
    set_source_files_properties(Resources/MacResources/SpikeGL.icns PROPERTIES
        MACOSX_PACKAGE_LOCATION "Resources"
    )
else()
    add_executable(${TARGET_NAME}
        ${ALL_SOURCES}
        ${ALL_HEADERS}
        ${UI_FORMS}
        ${QRC_RESOURCES}
    )
endif()

# Link Qt libraries
target_link_libraries(${TARGET_NAME} PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::OpenGLWidgets
    Qt6::Network
    Qt6::Svg
    OpenGL::GL
)

# Platform-specific libraries
if(WIN32)
    # Set library directories based on architecture
    if(CMAKE_SIZEOF_VOID_P EQUAL 8)
        # 64-bit
        link_directories(
            ${CMAKE_CURRENT_SOURCE_DIR}/IMEC
            ${CMAKE_CURRENT_SOURCE_DIR}/NI/lib64/msvc
        )
        
        if(HAVE_IMEC)
            target_link_libraries(${TARGET_NAME} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/IMEC/NeuropixAPI_x64_4_1_3.lib")
        endif()
        
        if(HAVE_VISA)
            target_link_libraries(${TARGET_NAME} PRIVATE nivisa64)
        endif()
    else()
        # 32-bit
        link_directories(
            ${CMAKE_CURRENT_SOURCE_DIR}/IMEC
            ${CMAKE_CURRENT_SOURCE_DIR}/NI/lib32/msvc
        )
        
        if(HAVE_IMEC)
            target_link_libraries(${TARGET_NAME} PRIVATE NeuropixAPI_x86_1_20)
        endif()
    endif()
    
    if(HAVE_NIDAQmx)
        target_link_libraries(${TARGET_NAME} PRIVATE NIDAQmx)
    endif()
    
    # Windows system libraries
    target_link_libraries(${TARGET_NAME} PRIVATE
        Ws2_32
        User32
        opengl32
        glu32
        ole32
        winmm
        ksuser
        uuid
        dsound
        advapi32
        psapi
    )
    
elseif(APPLE)
    target_link_libraries(${TARGET_NAME} PRIVATE
        "-framework CoreServices"
    )
endif()

# Set output name
set_target_properties(${TARGET_NAME} PROPERTIES
    OUTPUT_NAME ${TARGET_NAME}
)

# Installation rules (optional)
install(TARGETS ${TARGET_NAME}
    BUNDLE DESTINATION .
    RUNTIME DESTINATION bin
)

# Copy NeuropixAPI DLL and Qt6 DLLs to output directory (Windows only)
if(WIN32)
    # Copy all DLL files from IMEC directory after build
    if(CMAKE_SIZEOF_VOID_P EQUAL 8)
        file(GLOB IMEC_DLLS "${CMAKE_CURRENT_SOURCE_DIR}/IMEC/*.dll")
        foreach(DLL_FILE ${IMEC_DLLS})
            get_filename_component(DLL_NAME "${DLL_FILE}" NAME)
            add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
                COMMAND ${CMAKE_COMMAND} -E copy_if_different
                    "${DLL_FILE}"
                    "$<TARGET_FILE_DIR:${TARGET_NAME}>/${DLL_NAME}"
                COMMENT "Copying ${DLL_NAME} to output directory"
            )
        endforeach()
    endif()

    # Copy required Qt6 DLLs after build
    # Get Qt6 installation directory from the Core component
    get_target_property(QT6_QMAKE_EXECUTABLE Qt6::qmake IMPORTED_LOCATION)
    get_filename_component(QT6_BIN_DIR "${QT6_QMAKE_EXECUTABLE}" DIRECTORY)

    # List of Qt6 modules to copy (without .dll extension or 'd' suffix)
    set(QT6_MODULES
        Qt6Core
        Qt6Gui
        Qt6Widgets
        Qt6OpenGL
        Qt6OpenGLWidgets
        Qt6Network
        Qt6Svg
    )

    foreach(MODULE ${QT6_MODULES})
        # Copy the appropriate DLL based on build configuration
        # Debug builds use DLLs with 'd' suffix (e.g., Qt6Cored.dll)
        # Release builds use DLLs without suffix (e.g., Qt6Core.dll)
        add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                "${QT6_BIN_DIR}/$<IF:$<CONFIG:Debug>,${MODULE}d.dll,${MODULE}.dll>"
                "$<TARGET_FILE_DIR:${TARGET_NAME}>/$<IF:$<CONFIG:Debug>,${MODULE}d.dll,${MODULE}.dll>"
            COMMENT "Copying ${MODULE}$<$<CONFIG:Debug>:d>.dll to output directory"
        )
    endforeach()

    # Copy Qt6 platform plugin (required for Qt applications)
    # Create platforms directory in output
    add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory
            "$<TARGET_FILE_DIR:${TARGET_NAME}>/platforms"
        COMMENT "Creating platforms directory"
    )

    # Copy the Windows platform plugin
    add_custom_command(TARGET ${TARGET_NAME} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${QT6_BIN_DIR}/../plugins/platforms/$<IF:$<CONFIG:Debug>,qwindowsd.dll,qwindows.dll>"
            "$<TARGET_FILE_DIR:${TARGET_NAME}>/platforms/$<IF:$<CONFIG:Debug>,qwindowsd.dll,qwindows.dll>"
        COMMENT "Copying qwindows$<$<CONFIG:Debug>:d>.dll platform plugin"
    )
endif()
