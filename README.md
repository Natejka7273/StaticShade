# StaticShade

Experimental static spatial dithering shaders for
ShaderGlass, designed for people who suspect they
are sensitive to temporal dithering, FRC or other
forms of display-related temporal modulation.

Free and open source. No additional drivers,
registry modifications or administrator privileges
required by the shaders.

**[Download the latest release](https://github.com/Natejka7273/StaticShade/releases/latest)**

**[Download ShaderGlass](https://github.com/mausimus/ShaderGlass/releases/latest)**

---

## What does this do?

Some displays reproduce intermediate colors by
rapidly alternating between different brightness
levels over time.

These shaders take a different approach: they
represent intermediate shades using a fixed spatial
distribution of pixels.

In the strictest mode, every RGB channel is restricted
to either its minimum or maximum digital value.

Intermediate shades are approximated using neighboring
pixels rather than deliberately changing the pattern
between frames.

This is similar in principle to traditional newspaper
halftoning.

The result is a grainier image, but one that may eliminate
temporal dithering in some display systems.

## Important limitations

These shaders do not directly disable:

- GPU hardware dithering
- Panel-level FRC
- LCD polarity inversion
- Backlight PWM
- Display-internal color processing

They attempt to avoid requesting colors that may
require temporal dithering.

Windows, graphics drivers and display electronics
may still modify the output.

Effectiveness and visual comfort will differ between
devices and individuals.

This is an experimental project, not a medical
treatment or a guarantee of flicker-free output.

Some high-contrast spatial patterns can themselves
cause discomfort or increase visible LCD inversion
artifacts. Stop using the shaders if uncomfortable.

## Requirements

- Windows 10 or Windows 11
- ShaderGlass
- A compatible DirectX 11 graphics device

## Installation

1. Download ShaderGlass from its official GitHub page.
2. Download the latest StaticShade ZIP release.
3. Extract the entire ZIP into a folder.
4. Launch ShaderGlass.
5. Select Desktop Glass mode.
6. Select the desired monitor under Input.
7. Set Input Pixel Size to 1x.
8. Select Shader > Import custom.
9. Open the desired .slangp file.
10. Adjust Shader > Parameters as desired.
11. Use Ctrl + Shift + G to toggle fullscreen.

Keep the shader and texture folders together.

Do not import the .slang file directly when the
shader requires an external noise texture.

Try the shader in a window before enabling fullscreen.

## Available shaders

### BlueNoise_Original_Fixed

Uses a fixed blue-noise pattern to approximate
intermediate shades. Implements texture coordinate 
wrapping, but otherwise preserves original code.

The noise pattern does not animate between frames.

### BlueNoise_Improved

Designed for text and general productivity.

Uses synchronized RGB thresholds to reduce
colored speckling in neutral areas.

### StablePixel

Allows additional RGB intensity levels to be
specified manually.

Intended for experimental testing of displays
that may have temporally stable intermediate
intensity levels.

This mode is not guaranteed to reduce temporal
dithering unless the selected levels have been
verified on the specific display.

## Recommended starting configuration

- Native screen resolution
- ShaderGlass pixel size: 1x
- Fixed refresh rate
- HDR disabled
- Windows Night Light disabled
- GPU custom color adjustments disabled
- Adaptive brightness disabled where applicable
- Intermediate RGB levels disabled initially

Normal Windows DPI scaling can still be used.

## Testing and feedback

Feedback from users with different displays,
graphics cards and sensitivity symptoms is welcome.

Please include, where possible:

- Laptop or monitor model
- Exact panel model, if known
- Graphics processor
- Windows version
- Display resolution and refresh rate
- Display color depth
- Shader and parameters used
- Whether the image appears more or less comfortable
- Any microscope or high-speed camera observations

Please distinguish subjective comfort from measured
or observed physical display behavior.

Open an issue here:

https://github.com/YourUsername/StaticShade/issues

## Privacy

The shaders contain no networking or telemetry
functionality. They operate locally within ShaderGlass.

ShaderGlass itself is a separate application.

## Contributing

Suggestions, improvements, bug reports,
alternative spatial patterns and independent
testing are welcome.

## Credits

See [CREDITS.md](CREDITS.md).

## License

Shader code is distributed under the GNU General
Public License version 3 or later, unless otherwise
noted.

Third-party assets retain their respective licenses.

See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
