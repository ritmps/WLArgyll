# WLArgyll

A robust Wolfram Language interface for Argyll CMS colorimetric IO, optimized for high-end instruments like the Calibrite Display Plus HL and Photo Research spectroradiometers.

## Setup

The package automatically attempts to find `spotread` in common locations (Homebrew, `/usr/local/bin`, etc.). You can manually override the path if necessary:

```wolfram
Argyll`$ArgyllPath = "/custom/path/to/spotread";
Needs["Argyll`"]
```

## Core Usage: `ArgyllRead`

The primary interface follows the Wolfram `DeviceRead` pattern.

```wolfram
(* Basic XYZ measurement *)
ArgyllRead["XYZ"]

(* Lab measurement with specific display technology and refresh sync *)
ArgyllRead["Lab", DisplayType -> "OLED", RefreshSync -> True]

(* Ambient light reading *)
ArgyllRead["Ambient"]
```

### Supported `DisplayType` Options:
- `"WhiteLED"` (Default, `-y L`)
- `"OLED"` (`-y o`)
- `"LCD"` (CCFL, `-y l`)
- `"RGPhosphor"` (`-y G`)
- `"CRT"` (`-y c`)
- `"Projector"` (`-y p`)

---

## Custom Calibration Workflow (PR-655 / Spectrometers)

If you have a reference spectroradiometer (like a Photo Research PR-655), you can create your own `.ccss` (Spectral Sample) files for maximum accuracy on specific displays.

### 1. Export Spectrum from Wolfram
Use `ArgyllExportSpectrum` to convert your instrument readings into an Argyll-compatible `.sp` file.

```wolfram
(* data can be a list of values or {nm, value} pairs *)
ArgyllExportSpectrum["my_display.sp", spectralData, "SpectralStep" -> 1]
```

### 2. Create the CCSS File
In your terminal, use the Argyll `ccxxmake` tool:
```bash
ccxxmake -f my_display.sp MyCustomDisplay.ccss
```

### 3. Use the Calibration with your Colorimeter
```wolfram
ArgyllRead["XYZ", CalibrationFile -> "MyCustomDisplay.ccss"]
```

---

## Legacy Support
The old `ArgyllControll.wl` functions are still supported for backward compatibility:
- `getXYZ[]`
- `getLab[]`
- `getAmbient[]`

---
Questions to <flip.phillips@rit.edu>
