# Analysis: `np_writeProbeConfiguration` `read_check` Parameter

This document analyzes all usages of the `read_check` parameter in the external library function `np_writeProbeConfiguration(int slotID, int portID, int dockID, bool read_check)`.

## Function Declaration

```cpp
// IMEC/NeuropixAPI.h:2314
NP_EXPORT NP_ErrorCode NP_APIC np_writeProbeConfiguration(int slotID, int portID, int dockID, bool read_check);
```

## Call Sites

There are **5 locations** where `np_writeProbeConfiguration` is called:

### 1. `Src-run/CimAcqImec_probes_1t.cpp` (line 377)

**Function:** `CimAcqImec::_1t_writeProbe()`

```cpp
bool check = !p.im.prbAll.srAtDetect || P.srDoCheck();
np_writeProbeConfiguration( P.slot, P.port, P.dock, check );
```

### 2. `Src-run/CimAcqImec_probes_mt.cpp` (line 466)

**Function:** `ImCfgWorker::_mt_writeProbe()`

```cpp
bool check = !acq->p.im.prbAll.srAtDetect || P.srDoCheck();
np_writeProbeConfiguration( P.slot, P.port, P.dock, check );
```

### 3. `Src-imro/IMROTbl.cpp` (line 802)

**Function:** `IMROTbl::selectSites()`

```cpp
int IMROTbl::selectSites(int slot, int port, int dock, bool write, bool check) const
{
    // ...
    if( write ) {
        np_writeProbeConfiguration( slot, port, dock, check );
    }
}
```

### 4. `Src-imro/IMROTbl_T1110.cpp` (line 486)

**Function:** `IMROTbl_T1110::selectSites()` (for T1110 probe type)

```cpp
int IMROTbl_T1110::selectSites(int slot, int port, int dock, bool write, bool check) const
{
    // ...
    if( write )
        np_writeProbeConfiguration( slot, port, dock, check );
}
```

### 5. `Src-imro/IMROTbl_T21base.cpp` (line 364)

**Function:** `IMROTbl_T21base::selectSites()` (for T21 probe types)

```cpp
int IMROTbl_T21base::selectSites(int slot, int port, int dock, bool write, bool check) const
{
    // ...
    if( write )
        np_writeProbeConfiguration( slot, port, dock, check );
}
```

---

## Callers of `selectSites()` and Their `check` Values

The `selectSites()` functions receive `check` from their callers:

| Caller | Location | `write` | `check` |
|--------|----------|---------|---------|
| `_1t_selectElectrodes()` | `CimAcqImec_probes_1t.cpp:274` | `false` | `true` |
| `_mt_selectElectrodes()` | `CimAcqImec_probes_mt.cpp:363` | `false` | `true` |
| `SvyPrb.cpp` | `SvyPrb.cpp:252-253` | `true` | `!p.im.prbAll.srAtDetect \|\| P.srDoCheck()` |

**Note:** When `write = false`, `np_writeProbeConfiguration` is never called, so the `_1t_selectElectrodes()` and `_mt_selectElectrodes()` paths do not result in actual calls to this function.

---

## Logic for Determining `check` Value

The `check` parameter is computed using the following expression:

```cpp
check = !srAtDetect || srDoCheck()
```

### Key Variables

| Variable | Type | Source | Description |
|----------|------|--------|-------------|
| `srAtDetect` | `bool` | `PrbAll` struct (`CimCfg.h:337`) | Configuration flag controlling sample rate detection at probe detection time. Default: `true` |
| `srDoCheck()` | `bool` | `ImProbeDat` method (`CimCfg.h:188`) | Returns `sr_nok >= sr_nshk` |
| `sr_nok` | `uint8_t` | `ImProbeDat` struct (`CimCfg.h:139`) | Number of OK (functional) shanks detected. Default: `1` |
| `sr_nshk` | `uint8_t` | `ImProbeDat` struct (`CimCfg.h:140`) | Total number of shanks on the probe. Default: `1` |

---

## Source of `srAtDetect` Value

The `srAtDetect` variable is a **hidden control** (not exposed in the GUI) that can only be modified through the Remote API or by manually editing the settings file.

### Sources (in order of precedence)

1. **Default Value** (`CimCfg.h:347`)
   ```cpp
   PrbAll() : ... srAtDetect(true), ...
   ```
   The default is `true`.

2. **Settings File** (`CimCfg.cpp:1239`)
   ```cpp
   srAtDetect = S.value( "imSRAtDetect", true ).toBool();
   ```
   Loaded from `[DAQ_Imec_All]` section of the settings file with key `imSRAtDetect`.

3. **Remote API** - `SETPARAMSIMALL` command (`CmdServer.cpp:1864`)
   
   The remote SDK can set this value by sending a parameter string containing `imSRAtDetect=true` or `imSRAtDetect=false` via the `SETPARAMSIMALL` command.

### Why is it hidden?

The comment in `Config_imtab.h:30` explicitly marks this as a "hidden 'control'":
```cpp
bool srAtDetect, // hidden 'control'
```

In `Config_imtab.cpp`, there is no GUI widget for this setting - it is simply passed through:
```cpp
// toGUI:
srAtDetect = p.im.prbAll.srAtDetect;    // edit from remote SDK

// fromGUI:
q.im.prbAll.srAtDetect = srAtDetect;    // edit from remote SDK
```

### Settings File Location

The value is stored in the INI file under:
```ini
[DAQ_Imec_All]
imSRAtDetect=true
```

### Summary

| Method | Can Set `srAtDetect`? |
|--------|----------------------|
| GUI (Configure Dialog) | **No** - Hidden control |
| Settings File (manual edit) | **Yes** - `imSRAtDetect` key |
| Remote API (`SETPARAMSIMALL`) | **Yes** - Send `imSRAtDetect=value` |
| Programmatic (code) | **Yes** - Direct assignment |

### Truth Table

| `srAtDetect` | `srDoCheck()` (sr_nok >= sr_nshk) | `check` Value |
|--------------|-----------------------------------|---------------|
| `false` | `false` | **`true`** |
| `false` | `true` | **`true`** |
| `true` | `false` | **`false`** |
| `true` | `true` | **`true`** |

---

## Summary: When is `read_check` True vs False?

### `read_check = true` (verification enabled)

The probe configuration readback verification is **enabled** when:

1. **`srAtDetect` is `false`** - Sample rate detection at probe detection time is disabled
   
   OR

2. **All shanks are functional** - `sr_nok >= sr_nshk` (number of OK shanks equals or exceeds total shanks)

### `read_check = false` (verification disabled)

The probe configuration readback verification is **disabled** when:

1. **`srAtDetect` is `true`** - Sample rate detection at probe detection time is enabled
   
   AND

2. **Some shanks are broken/failed** - `sr_nok < sr_nshk` (fewer OK shanks than total shanks)

---

## Interpretation

The `read_check` parameter controls whether the probe configuration should be read back and verified after writing to the hardware.

The verification is **skipped** for probes with broken/failed shanks because:
- Damaged shanks may cause readback verification to fail even when the configuration was written successfully
- This allows the software to continue operating with partially functional probes
- The `srAtDetect` flag provides a global override to always perform verification regardless of shank status

This design supports the "Broken Shank Support" feature documented in `_Help/SpikeGLX_Broken_Shank_Support.html`.

---

## Control Flow: When Are These Functions Called?

The functions that call `np_writeProbeConfiguration` are invoked in three distinct scenarios:

### 1. Initial Probe Configuration (Run Startup)

When starting an acquisition run, the application configures all probes:

```
User starts run
    └── GateBase::baseStartReaders()
            └── IMReader::configure()
                    └── CimAcqImec::run()
                            └── CimAcqImec::configure()
                                    └── CimAcqImec::_1t_configProbes()  [or _mt_configProbes for multi-threaded]
                                            │
                                            │   For each probe:
                                            ├── _1t_openProbe()
                                            ├── _1t_calibrateADC()
                                            ├── _1t_calibrateGain()
                                            ├── _1t_calibrateOpto()
                                            ├── _1t_setLEDs()
                                            ├── _1t_selectElectrodes()  ──► selectSites(write=false) [NO np_writeProbeConfiguration call]
                                            ├── _1t_selectReferences()
                                            ├── _1t_selectGains()
                                            ├── _1t_selectAPFilters()
                                            ├── _1t_setStandby()
                                            └── _1t_writeProbe()        ──► np_writeProbeConfiguration(check)
```

**Note:** During initial configuration, `selectSites()` is called with `write=false`, so it does NOT call `np_writeProbeConfiguration`. The write is deferred to `_1t_writeProbe()` which consolidates all configuration writes.

### 2. Live Probe Update (Runtime IMRO Changes)

When the user changes probe settings during an active run:

```
User changes IMRO settings
    └── CimAcqImec::update( ip )
            │
            │   For the specific probe:
            ├── _1t_selectElectrodes()  ──► selectSites(write=false)
            ├── _1t_selectReferences()
            ├── _1t_selectGains()
            ├── _1t_selectAPFilters()
            ├── _1t_setStandby()
            └── _1t_writeProbe()        ──► np_writeProbeConfiguration(check)
```

### 3. Survey Run (Bank Switching)

During a survey run that cycles through different electrode banks:

```
Survey run in progress
    └── SvyPrbRun::nextBank()
            │
            │   For each probe:
            └── selectSites(write=true, check)  ──► np_writeProbeConfiguration(check)
```

This is the **only path** where `selectSites()` is called with `write=true`, directly triggering `np_writeProbeConfiguration`.

---

## Summary of Call Contexts

| Context | Function Path | `write` | Calls `np_writeProbeConfiguration`? |
|---------|---------------|---------|-------------------------------------|
| **Initial Config** | `_1t_configProbes` → `_1t_selectElectrodes` → `selectSites` | `false` | No |
| **Initial Config** | `_1t_configProbes` → `_1t_writeProbe` | N/A | **Yes** |
| **Live Update** | `update` → `_1t_selectElectrodes` → `selectSites` | `false` | No |
| **Live Update** | `update` → `_1t_writeProbe` | N/A | **Yes** |
| **Survey Run** | `nextBank` → `selectSites` | `true` | **Yes** |

---

## Related Files

- `Src-params/CimCfg.h` - Defines `ImProbeDat`, `PrbAll` structs
- `Src-params/CimCfg.cpp` - Shank detection logic (lines 2965-3000)
- `IMEC/NeuropixAPI.h` - External API declaration
- `Src-run/CimAcqImec.cpp` - Main acquisition implementation
- `Src-run/CimAcqImec_probes_1t.cpp` - Single-threaded probe configuration
- `Src-run/CimAcqImec_probes_mt.cpp` - Multi-threaded probe configuration
- `Src-run/SvyPrb.cpp` - Survey run implementation
- `Src-gates/GateBase.cpp` - Gate/reader startup

