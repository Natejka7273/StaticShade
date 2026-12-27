# Credits and acknowledgments

StaticShade is an independent experimental collection of
static spatial dithering shaders for ShaderGlass.

Project maintainer: [Natejka7273](https://github.com/Natejka7273)

https://github.com/Natejka7273/StaticShade

## ShaderGlass

StaticShade is designed for use with
[ShaderGlass](https://github.com/mausimus/ShaderGlass),
an open-source desktop shader application developed by
mausimus and contributors.

ShaderGlass is distributed separately and is not included
in this repository.

StaticShade is not affiliated with or endorsed by ShaderGlass
or its developers.

## Original RetroArch blue-noise shader

The following files are modified versions of the blue-noise
dithering shader and preset from the Libretro Slang shader
collection:

- `shaders/BlueNoise_Original_Fixed.slang`
- `BlueNoise_Original_Fixed.slangp`
- `shaders/BlueNoise_Improved.slang`
- `BlueNoise_Improved.slangp`

Original shader:

[blue_noise.slang](https://github.com/libretro/slang-shaders/blob/master/dithering/shaders/blue_noise.slang)

Original preset:

[blue_noise.slangp](https://github.com/libretro/slang-shaders/blob/master/dithering/blue_noise.slangp)

Original shader copyright (C) 2023 gizmo98.

Original shader license: GNU General Public License
version 2 or later.

The original shader also acknowledges texture anti-aliasing
code by Ikaros:

https://www.shadertoy.com/view/ldsSRX

Original copyright and attribution notices have been retained
in the respective shader source files.

### StaticShade modifications

Modified by Natejka7273, December 2026.

`BlueNoise_Original_Fixed`:

- Added explicit blue-noise texture coordinate wrapping
  to prevent out-of-bounds texture reads.
- Updated the preset to reference the modified shader.
- Changed the default color depth to one bit per channel.

`BlueNoise_Improved`:

- Includes the texture coordinate wrapping correction.
- Synchronizes RGB noise thresholds to reduce colored
  speckling in neutral areas.
- Updates the accompanying preset and default color depth.

These modified versions are distributed under the GNU
General Public License version 3 or later, as permitted
by the original shader's license.

## StablePixel

The following files were developed for the StaticShade
project with AI assistance:

- `shaders/StablePixel.slang`
- `StablePixel.slangp`

StablePixel is a custom implementation of static spatial
quantization with configurable intensity levels, tone
adjustment, RGB threshold synchronization, monochrome
rendering and diagnostic test patterns.

It uses the RetroArch Slang shader format and the
blue-noise texture credited below.

License: GNU General Public License version 3 or later.

## Blue-noise texture

The following texture is included in this repository:

`shaders/blue-noise/LDR_RGB1_0.png`

Blue-noise texture by Christoph Peters.

Original texture collection:

[Free blue noise textures — Moments in Graphics](https://momentsingraphics.de/BlueNoise.html)

License:

[CC0 1.0 Universal — Public Domain Dedication](https://creativecommons.org/publicdomain/zero/1.0/)

The texture retains its original CC0 status and is not
subject to the GPL licensing terms of the shader code.

## Inspiration and community

This project was inspired by discussions about temporal
dithering, FRC, pixel inversion and display sensitivity
in the following communities:

- [LEDStrain](https://ledstrain.org/)
- [r/PWM_Sensitive](https://www.reddit.com/r/PWM_Sensitive/)
- [r/screensensitive](https://www.reddit.com/r/screensensitive/)

StaticShade is an independent project. It does not use
unmentioned software or source code and is not affiliated
with or endorsed by any other developers.

## AI-assisted development

AI assistance was used in researching, developing and
documenting portions of this project.

The shader source code is provided publicly to allow
independent inspection, testing and improvement.

## Licensing

Unless otherwise noted, StaticShade shader code, presets
and project documentation are distributed under the
GNU General Public License version 3 or later
(SPDX: GPL-3.0-or-later).

Third-party materials retain their applicable licenses
and attribution notices.

See [LICENSE](LICENSE) for the full GNU GPL version 3 text.
