# WLArgyll

A robust Wolfram Language interface for Argyll CMS colorimetric IO, optimized for high-end instruments like the Calibrite Display Plus HL and Photo Research spectroradiometers.

## Setup

The package automatically attempts to find `spotread` in common locations (Homebrew, `/usr/local/bin`, etc.). You can manually override the path if necessary:

```wolfram
Argyll`$ArgyllPath = "/custom/path/to/spotread";
Needs["Argyll`"]
```

## Core Usage: `ArgyllRead`

The primary interface follows a pattern similar to `DeviceRead`, returning a rich `Association` of measurement data.

```wolfram
(* Default emissive measurement (returns Association) *)
ArgyllRead["Emissive"]

(* Ambient light reading *)
ArgyllRead["Ambient"]

(* Projector mode with refresh sync *)
ArgyllRead["Projector", RefreshSync -> True]
```

### Return Format
`ArgyllRead` returns an `Association` containing:
- `"XYZ"`: CIE XYZ values
- `"Yxy"`: Luminance and chromaticity
- `"Lab"`: CIE Lab values
- `"Luminance"`: Primary intensity (Lux or cd/m²)
- `"CCT"`, `"Duv"`: Color temperature metadata
- `"Planckian"`, `"Daylight"`: Closest matching temperatures
```

### Supported `DisplayType` Options:
- `"WhiteLED"` (Default, `-y e`)
- `"OLED"` (`-y o`)
- `"LCD"` (CCFL, `-y l`)
- `"RGPhosphor"` (`-y 2`)
- `"CRT"` (`-y c`)
- `"Projector"` (`-y p`)
- `"Plasma"` (`-y m`)

---

---

## Troubleshooting & Hardware Notes

### Ambient Shield Position
If the process appears to "hang" during a measurement, check the physical position of the instrument's sensor shield:
- **Ambient Mode**: Ensure the ambient diffuser is in place.
- **Emissive/Projector Mode**: Ensure the sensor is exposed and the ambient filter is removed/flipped away.

Argyll's `spotread` will wait indefinitely for the sensor to be in the correct position before taking a reading. Simply flipping the shield to the correct position will allow the measurement to complete immediately.

---
Questions to <flip.phillips@rit.edu>
