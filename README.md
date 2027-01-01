# StaticShade

**Free, open-source static spatial dithering shaders for
[ShaderGlass](https://github.com/mausimus/ShaderGlass).**

**(Update: also tested working on android using [ShaderVulkan](https://github.com/Eduzyrtin/ShaderVulkan). The shaders will possibly work on anything that accepts Retroarch slang presets. Test at your own risk.)**

**Update #2: Uploaded early version of a powershell script, natively implementing 1-bit RGB in Windows via the accessibility APIs. Hardened. No features or spatial shaders implemented yet**

StaticShade is an experimental project for people who
suspect they are sensitive to temporal dithering, frame
rate control (FRC), pixel inversion or other forms of
display-related temporal modulation.

It uses fixed spatial patterns to reproduce intermediate
shades instead of deliberately changing pixel values
between frames.

No additional drivers, registry modifications or
administrator privileges are required by these shaders.

**Project status: Experimental — community testing welcome.**

---

## Downloads

### [Download StaticShade (.zip)](https://github.com/Natejka7273/StaticShade/archive/refs/heads/main.zip)

### [Download ShaderGlass](https://github.com/mausimus/ShaderGlass/releases/latest)

Both are required.

StaticShade contains shader source files, presets and a
blue-noise texture. It does not include an executable
or installer.

ShaderGlass is a separate free and open-source application.

---

## How does it work?

Some displays and graphics processors reproduce
intermediate colors by rapidly alternating between
different intensity levels over time.

This is known as temporal dithering. One implementation
used by display panels is called frame rate control (FRC).

StaticShade explores a different approach: reproducing
intermediate shades using a fixed distribution of
neighboring pixels.

In endpoint-only mode, each red, green and blue channel
is restricted at the shader output to either its minimum
or maximum digital value.

This gives eight possible individual pixel colors:

- Black
- White
- Red
- Green
- Blue
- Cyan
- Magenta
- Yellow

Other perceived shades are approximated using static
patterns of these colors, similar in principle to
traditional newspaper halftoning.

The resulting image is grainier, but this approach may
reduce or eliminate temporal dithering in some display
pipelines.

Higher pixel density displays may make the resulting
spatial patterns less noticeable.

## What this does NOT do

These shaders do not directly disable:

- GPU hardware dithering
- Panel-level FRC
- LCD polarity inversion
- Backlight PWM
- Display-internal color processing

Windows, graphics drivers and display electronics may
still modify the shader output.

A static shader pattern does not guarantee temporally
stable physical pixels.

This project is experimental. It is not a medical
treatment, and no improvement in visual comfort or
elimination of flicker is guaranteed.

Some high-contrast spatial patterns may cause discomfort
or increase visible LCD inversion artifacts on certain
displays.

**Stop using the shaders if they cause discomfort.**

---

## Quick start

### Requirements

- Windows 10 version 2004 or newer, or Windows 11
- A DirectX 11 compatible graphics device
- ShaderGlass

### Installation

1. Download and extract ShaderGlass.
2. Download and extract the entire StaticShade ZIP.
3. Launch ShaderGlass.
4. Select Desktop Glass mode.
5. Under Input, select the desired desktop monitor.
6. Set Input Pixel Size to 1x.
7. Select **Shader > Import custom**.
8. Open `StaticShade.slangp` from the extracted folder.
9. Open **Shader > Parameters** to adjust settings.
10. Press `Ctrl + Shift + G` to toggle fullscreen.

Try the shader in a window before enabling fullscreen.

Keep the preset files, shader folder and texture folder
together. Do not move individual files out of the
extracted folder.

Import the `.slangp` preset, NOT the individual `.slang`
source file.

Once configured, you can save your ShaderGlass profile
to make future setup easier.

[ShaderGlass user manual](https://mausimus.github.io/ShaderGlass/MANUAL.html)

---

## Included shaders

| Shader | Purpose |
|---|---|
| StaticShade | Recommended starting point. Adjustable tone, noise and custom RGB levels. |
| BlueNoise_Improved | Simple spatial dithering with synchronized RGB thresholds. |
| BlueNoise_Original_Fixed | Corrected version of the original Libretro blue-noise shader. |

### 1. StaticShade — Recommended

File: `StaticShade.slangp`

A configurable static blue-noise shader developed
specifically for this project.

Features:

- One-bit-per-channel endpoint rendering.
- Fixed screen-space blue-noise patterns.
- Adjustable tone curve.
- Adjustable spatial dithering strength.
- Synchronized or independent RGB noise.
- Optional monochrome rendering.
- Up to seven additional configurable RGB intensity levels.
- Diagnostic gray and primary-color test patterns.

#### Recommended starting settings

| Parameter | Value |
|---|---:|
| Intermediate levels enabled | 0 |
| Tone curve | 1.6 |
| Spatial dither strength | 1.0 |
| Synchronize RGB noise | 1 |
| Monochrome | 0 |
| Test mode | 0 |

These are the default settings.

With intermediate levels and test mode disabled,
the shader restricts each output RGB channel to its
minimum or maximum value.

#### Parameter guide

**Intermediate levels enabled**

Controls how many additional intensity levels are
available to the shader.

Leave this at 0 for endpoint-only rendering.

**Tone curve**

Changes the relationship between the original image
brightness and the spatial distribution of output levels.

Higher values generally produce darker midtones.

Try values between 1.0 and 2.2 to find a preferred
appearance.

**Spatial dither strength**

- 1.0: Full spatial dithering.
- 0.5: Reduced dithering and greater local contrast.
- 0.0: Threshold-based color reduction without noise.

Reducing this value does not introduce additional
output intensity levels.

**Synchronize RGB noise**

- 1: All three RGB channels use the same noise threshold.
- 0: RGB channels use independent noise thresholds.

Enabling synchronization keeps neutral gray input areas
free from colored noise at the shader output.

**Monochrome**

- 0: Color output.
- 1: Grayscale conversion before spatial quantization.

#### Suggested settings to experiment with

| Use | Tone | Strength | Sync RGB | Mono |
|---|---:|---:|---:|---:|
| General desktop | 1.6 | 1.0 | 1 | 0 |
| Reading | 1.8 | 0.85 | 1 | 1 |
| Brighter image | 1.2 | 1.0 | 1 | 0 |
| Higher contrast | 1.4 | 0.6 | 1 | 0 |
| Independent color noise | 1.6 | 1.0 | 0 | 0 |
| Black-and-white threshold | 1.0 | 0.0 | 1 | 1 |

These are suggested starting points, not validated
comfort recommendations.

### 2. BlueNoise_Improved

File: `BlueNoise_Improved.slangp`

A modified version of the original Libretro blue-noise
shader.

It corrects texture coordinate wrapping and uses a
shared noise threshold for all three RGB channels.

This preserves color rendering while reducing colored
speckling in neutral input areas.

Recommended starting settings:

- Color depth in Bits: 1
- Tune dithering: 0
- Monochrome: 0
- EGA palette: 0

### 3. BlueNoise_Original_Fixed

File: `BlueNoise_Original_Fixed.slangp`

A minimally modified version of the original Libretro
static blue-noise shader.

The original shader used unwrapped texture coordinates
when reading its noise texture. This could cause proper
blue-noise rendering to occur only in the top-left
portion of the display.

This version corrects the texture coordinate wrapping
while preserving the original dithering algorithm.

Unlike BlueNoise_Improved, the RGB channels use
independent noise thresholds in color mode.

Recommended starting settings:

- Color depth in Bits: 1
- Tune dithering: 0
- Monochrome: 0
- EGA palette: 0

Increasing the color depth above one bit permits
intermediate RGB intensity levels.

---

## Experimental custom RGB levels

StaticShade includes an experimental feature for users
who wish to investigate whether their particular display
has temporally stable intermediate intensity levels.

If additional stable levels can be identified, it may
be possible to improve image quality while retaining
some of the benefits of endpoint-only rendering.

For example, setting:

- Intermediate levels enabled: 2
- Custom level 1: 85
- Custom level 2: 170

restricts the shader output to the following four
intensity values per channel:

`0, 85, 170, 255`

This provides 64 possible individual RGB colors instead
of eight, before spatial dithering.

The custom levels do not need to be entered in
ascending order.

The default custom levels are:

`128, 64, 192, 32, 96, 160, 224`

These values are experimental candidates only. They
have not been established as temporally stable across
displays.

Enabling intermediate levels may reintroduce temporal
dithering or increase other forms of pixel modulation.

Leave this feature disabled if you want strict
endpoint-only shader output.

---

## Diagnostic test patterns

StaticShade includes a diagnostic mode intended for
microscope or camera testing.

| Test mode | Output |
|---|---|
| 0 | Normal filtered desktop |
| 1 | Uniform gray |
| 2 | Red channel only |
| 3 | Green channel only |
| 4 | Blue channel only |

Use the Test RGB code parameter to select an intensity
between 0 and 255.

For example, gray mode with a test value of 85 requests
an RGB output of (85, 85, 85).

Diagnostic mode bypasses the spatial dithering and
palette settings.

It generates a requested digital output value; it
does not measure the actual display output or guarantee
that the value reaches the physical panel unchanged.

Start in windowed mode. Test patterns replace the
filtered desktop area with a solid color.

Set test mode back to 0 to restore normal operation.

Microscopes and cameras may introduce aliasing,
exposure artifacts and other measurement errors.

A stationary-looking camera image is not conclusive
proof of the absence of temporal modulation.

---

## Recommended display configuration

For initial testing, consider the following:

- Use the display's native resolution.
- Set ShaderGlass input pixel size to 1x.
- Use a fixed refresh rate.
- Disable HDR.
- Disable Windows Night Light and similar software.
- Disable GPU custom color adjustments.
- Disable adaptive brightness where applicable.
- Avoid additional scaling or interpolation after
  shader processing.

Normal Windows DPI scaling can still be used.

These are suggested testing conditions, not universal
requirements. Display behavior varies between systems.

---

## Troubleshooting

### The shader fails to import

Make sure you extracted the complete ZIP and selected
the `.slangp` file.

The following folder structure must be preserved:

```
StaticShade/
├── BlueNoise_Original_Fixed.slangp
├── BlueNoise_Improved.slangp
├── StaticShade.slangp
└── shaders/
    ├── BlueNoise_Original_Fixed.slang
    ├── BlueNoise_Improved.slang
    ├── StaticShade.slang
    └── blue-noise/
        └── LDR_RGB1_0.png
```

### The image appears too dark or too bright

Try StaticShade and adjust the Tone curve parameter.

Lower values generally brighten midtones.

### Gray areas contain colored speckles

Try BlueNoise_Improved, or enable Synchronize RGB noise
in StaticShade.

### The image appears too grainy

Try reducing Spatial dither strength or adjusting the
tone curve.

Additional intermediate levels can also reduce grain,
but may reintroduce temporal modulation.

### The screen becomes a solid color

Check whether StaticShade's diagnostic test mode is
enabled. Set it back to 0.

### How do I exit fullscreen?

Press `Ctrl + Shift + G` to toggle ShaderGlass
fullscreen mode.

---

## Testing and feedback

Community testing is very welcome.

If possible, include:

- Laptop or monitor manufacturer and model.
- Exact display panel model, if known.
- Graphics processor and driver version.
- Windows version.
- Display resolution and refresh rate.
- Windows-reported color depth.
- ShaderGlass version.
- Shader name and parameters.
- Whether the result appears more or less comfortable.
- Any microscope or high-speed camera observations.

Please distinguish subjective comfort from measured
or observed physical display behavior.

[Report a bug or share testing results](https://github.com/Natejka7273/StaticShade/issues)

## Privacy

The included shaders contain no networking or telemetry
functionality. They operate locally within ShaderGlass.

ShaderGlass itself is a separate application.

## Contributions

Suggestions, improvements, bug reports, alternative
spatial patterns and independent testing are welcome.

## Credits

This project builds upon the work of the ShaderGlass
and Libretro shader communities and uses blue-noise
textures by Christoph Peters.

Portions of the project were developed with AI assistance.

See [Credits and acknowledgments](CREDITS.md).

## License

StaticShade is free and open-source software.

Unless otherwise noted, shader code, presets and project
documentation are distributed under the GNU General
Public License version 3 or later.

SPDX-License-Identifier: GPL-3.0-or-later

Third-party materials retain their respective licenses.
The included blue-noise texture is CC0.

This software is provided without warranty.

See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
