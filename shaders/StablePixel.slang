#version 450

/*
 * StaticShade - StablePixel
 *
 * Experimental static blue-noise desktop quantization
 * shader for ShaderGlass / RetroArch Slang.
 *
 * Developed for the StaticShade project by Natejka7273
 * with AI assistance, December 2026.
 *
 * Project:
 * https://github.com/Natejka7273/StaticShade
 *
 * Features:
 * - Static screen-space blue-noise dithering.
 * - Optional endpoint-only RGB quantization.
 * - Configurable intermediate RGB intensity levels.
 * - Adjustable tone curve and dithering strength.
 * - Optional synchronized RGB thresholds.
 * - Optional monochrome rendering.
 * - Diagnostic RGB test patterns.
 *
 * Requires LDR_RGB1_0.png via the associated preset.
 * Blue-noise texture by Christoph Peters, CC0.
 * https://momentsingraphics.de/BlueNoise.html
 *
 * This program is free software: you can redistribute it
 * and/or modify it under the terms of the GNU General
 * Public License as published by the Free Software
 * Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will
 * be useful, but WITHOUT ANY WARRANTY; without even the
 * implied warranty of MERCHANTABILITY or FITNESS FOR A
 * PARTICULAR PURPOSE. See the GNU General Public License
 * for more details.
 *
 * No guarantee is made regarding physical display flicker,
 * temporal dithering elimination or visual comfort.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

layout(push_constant) uniform Push
{
    vec4 SourceSize;
    vec4 OriginalSize;
    vec4 OutputSize;

    float PALETTE;
    float GAMMA;
    float STRENGTH;
    float SYNC_RGB;
    float MONO;

    float LEVEL1;
    float LEVEL2;
    float LEVEL3;
    float LEVEL4;
    float LEVEL5;
    float LEVEL6;
    float LEVEL7;

    float TEST_MODE;
    float TEST_VALUE;

} params;

layout(std140, set = 0, binding = 0) uniform UBO
{
    mat4 MVP;
} global;

#pragma parameter PALETTE "Intermediate levels enabled" 0.0 0.0 7.0 1.0

#pragma parameter GAMMA "Tone curve" 1.6 0.5 3.0 0.05

#pragma parameter STRENGTH "Spatial dither strength" 1.0 0.0 1.0 0.05

#pragma parameter SYNC_RGB "Synchronize RGB noise" 1.0 0.0 1.0 1.0

#pragma parameter MONO "Monochrome" 0.0 0.0 1.0 1.0

#pragma parameter LEVEL1 "Custom level 1" 128.0 1.0 254.0 1.0
#pragma parameter LEVEL2 "Custom level 2" 64.0 1.0 254.0 1.0
#pragma parameter LEVEL3 "Custom level 3" 192.0 1.0 254.0 1.0
#pragma parameter LEVEL4 "Custom level 4" 32.0 1.0 254.0 1.0
#pragma parameter LEVEL5 "Custom level 5" 96.0 1.0 254.0 1.0
#pragma parameter LEVEL6 "Custom level 6" 160.0 1.0 254.0 1.0
#pragma parameter LEVEL7 "Custom level 7" 224.0 1.0 254.0 1.0

#pragma parameter TEST_MODE "Test: 0 off 1 gray 2 red 3 green 4 blue" 0.0 0.0 4.0 1.0

#pragma parameter TEST_VALUE "Test RGB code" 128.0 0.0 255.0 1.0

#pragma stage vertex

layout(location = 0) in vec4 Position;
layout(location = 1) in vec2 TexCoord;

layout(location = 0) out vec2 vTexCoord;

void main()
{
    gl_Position = global.MVP * Position;
    vTexCoord = TexCoord;
}

#pragma stage fragment

layout(location = 0) in vec2 vTexCoord;
layout(location = 0) out vec4 FragColor;

layout(set = 0, binding = 2)
uniform sampler2D Source;

layout(set = 0, binding = 3)
uniform sampler2D BlueNoiseTexture;


// Update the nearest available lower and upper
// palette entries for each RGB component.

void addLevel(
    vec3 inputRGB,
    float code,
    inout vec3 lower,
    inout vec3 upper
)
{
    vec3 level = vec3(round(code) / 255.0);

    lower = mix(
        lower,
        max(lower, level),
        step(level, inputRGB)
    );

    upper = mix(
        upper,
        min(upper, level),
        step(inputRGB, level)
    );
}


// Quantize to a configurable set of RGB levels.

vec3 quantizeStable(vec3 inputRGB, vec3 noise)
{
    vec3 lower = vec3(0.0);
    vec3 upper = vec3(1.0);

    if (params.PALETTE >= 1.0)
        addLevel(inputRGB, params.LEVEL1, lower, upper);

    if (params.PALETTE >= 2.0)
        addLevel(inputRGB, params.LEVEL2, lower, upper);

    if (params.PALETTE >= 3.0)
        addLevel(inputRGB, params.LEVEL3, lower, upper);

    if (params.PALETTE >= 4.0)
        addLevel(inputRGB, params.LEVEL4, lower, upper);

    if (params.PALETTE >= 5.0)
        addLevel(inputRGB, params.LEVEL5, lower, upper);

    if (params.PALETTE >= 6.0)
        addLevel(inputRGB, params.LEVEL6, lower, upper);

    if (params.PALETTE >= 7.0)
        addLevel(inputRGB, params.LEVEL7, lower, upper);

    vec3 exponent = vec3(params.GAMMA);

    vec3 x  = pow(inputRGB, exponent);
    vec3 lo = pow(lower, exponent);
    vec3 hi = pow(upper, exponent);

    vec3 fraction = clamp(
        (x - lo) / max(hi - lo, vec3(0.0000001)),
        0.0,
        1.0
    );

    vec3 threshold = mix(
        vec3(0.5),
        noise,
        params.STRENGTH
    );

    return mix(
        lower,
        upper,
        step(threshold, fraction)
    );
}


void main()
{
    // Diagnostic mode bypasses shader quantization
    // and requests an exact digital channel code.
    // Downstream display processing may alter it.

    if (params.TEST_MODE > 0.5)
    {
        float v = round(params.TEST_VALUE) / 255.0;

        vec3 testColor = vec3(v);

        if (params.TEST_MODE > 1.5)
            testColor = vec3(v, 0.0, 0.0);

        if (params.TEST_MODE > 2.5)
            testColor = vec3(0.0, v, 0.0);

        if (params.TEST_MODE > 3.5)
            testColor = vec3(0.0, 0.0, v);

        FragColor = vec4(testColor, 1.0);
        return;
    }


    // Read the original desktop image.

    vec3 rgb = clamp(
        texture(Source, vTexCoord).rgb,
        0.0,
        1.0
    );


    // Optional grayscale conversion.

    if (params.MONO > 0.5)
    {
        float luminance = dot(
            rgb,
            vec3(0.2126, 0.7152, 0.0722)
        );

        rgb = vec3(luminance);
    }


    // Screen-space blue-noise coordinates.
    // Static: no FrameCount, time or animation.

    ivec2 pixel = ivec2(gl_FragCoord.xy);

    ivec2 noiseSize = textureSize(
        BlueNoiseTexture,
        0
    );

    ivec2 noisePixel = pixel % noiseSize;

    vec3 noise = texelFetch(
        BlueNoiseTexture,
        noisePixel,
        0
    ).rgb;


    // Convert 8-bit noise values to bin centers,
    // keeping thresholds strictly between 0 and 1.

    noise = (noise * 255.0 + 0.5) / 256.0;


    // Shared thresholds keep neutral grays neutral.

    if (params.SYNC_RGB > 0.5 || params.MONO > 0.5)
        noise = noise.rrr;


    vec3 result = quantizeStable(rgb, noise);

    FragColor = vec4(result, 1.0);
}
