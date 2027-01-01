& {
    # Select "RGB", "Mono", or "Reset"
    $Mode = "RGB"

    # Automatically restore after this many seconds (or press any key). Set 0 to run indefinitely
    $Duration = 30

    # Set to $true to always restore the default identity matrix instead of $Original
    $RestoreIdentity = $false

    if (-not ("BinaryDisplay.Mag" -as [type])) {
        Add-Type -Namespace BinaryDisplay -Name Mag -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("Magnification.dll", SetLastError = true)]
public static extern bool MagInitialize();

[System.Runtime.InteropServices.DllImport("Magnification.dll", SetLastError = true)]
public static extern bool MagUninitialize();

[System.Runtime.InteropServices.DllImport("Magnification.dll", SetLastError = true)]
public static extern bool MagSetFullscreenColorEffect(
    [System.Runtime.InteropServices.In] float[] matrix);

[System.Runtime.InteropServices.DllImport("Magnification.dll", SetLastError = true)]
public static extern bool MagGetFullscreenColorEffect(
    [System.Runtime.InteropServices.Out] float[] matrix);
'@
    }

    [single[]]$Identity = @(
        1, 0, 0, 0, 0,
        0, 1, 0, 0, 0,
        0, 0, 1, 0, 0,
        0, 0, 0, 1, 0,
        0, 0, 0, 0, 1
    )

    switch ($Mode) {
        "RGB" {
            # Steeper threshold so 8-bit and 10-bit midpoints clip cleanly
            [single[]]$Matrix = @(
                2048,     0,     0, 0, 0,
                   0,  2048,     0, 0, 0,
                   0,     0,  2048, 0, 0,
                   0,     0,     0, 1, 0,
             -1023.5, -1023.5, -1023.5, 0, 1
            )
        }
        "Mono" {
            [single[]]$Matrix = @(
                 2040,  2040,  2040, 0, 0,
                 4080,  4080,  4080, 0, 0,
                 2040,  2040,  2040, 0, 0,
                    0,     0,     0, 1, 0,
              -4080.5, -4080.5, -4080.5, 0, 1
            )
        }
        "Reset" {
            $Matrix = $Identity
        }
        default {
            throw "Invalid Mode '$Mode'. Use 'RGB', 'Mono', or 'Reset'."
        }
    }

    [single[]]$Original = New-Object 'single[]' 25

    if (-not [BinaryDisplay.Mag]::MagInitialize()) {
        $err = [System.Runtime.InteropServices.Marshal]::GetLastWin32Error()
        throw "Unable to initialize Magnification API (Win32 error: $err)."
    }

    try {
        if ($Mode -eq "Reset") {
            if (-not [BinaryDisplay.Mag]::MagSetFullscreenColorEffect($Identity)) {
                $err = [System.Runtime.InteropServices.Marshal]::GetLastWin32Error()
                throw "Unable to reset color effect (Win32 error: $err)."
            }
            Write-Host "Color effect reset to identity."
            return
        }

        if (-not [BinaryDisplay.Mag]::MagGetFullscreenColorEffect($Original)) {
            Write-Warning "Could not read original color effect; will restore identity matrix."
            $RestoreTarget = $Identity
        } elseif ($RestoreIdentity) {
            $RestoreTarget = $Identity
        } else {
            $RestoreTarget = $Original
        }

        try {
            if (-not [BinaryDisplay.Mag]::MagSetFullscreenColorEffect($Matrix)) {
                $err = [System.Runtime.InteropServices.Marshal]::GetLastWin32Error()
                throw "Unable to apply color effect (Win32 error: $err)."
            }

	Write-Host "Binary color mode ($Mode) active."
            if ($Duration -gt 0) {
                Write-Host "Restoring in $Duration seconds (or press any key to restore now)..."
            } else {
                Write-Host "Press any key (or Ctrl+C) in this window to restore..."
            }

            # Clear any buffered keystrokes from pasting
            while ([Console]::KeyAvailable) {
                [void][Console]::ReadKey($true)
            }

            $deadline = if ($Duration -gt 0) { [DateTime]::UtcNow.AddSeconds($Duration) } else { [DateTime]::MaxValue }
            while ([DateTime]::UtcNow -lt $deadline) {
                if ([Console]::KeyAvailable) {
                    [void][Console]::ReadKey($true)
                    break
                }
                Start-Sleep -Milliseconds 100
            }
        }
        finally {
            if (-not [BinaryDisplay.Mag]::MagSetFullscreenColorEffect($RestoreTarget)) {
                Write-Warning "Could not restore color effect. Re-run with `$Mode = 'Reset'."
            } else {
                Write-Host "Color effect restored."
            }
        }
    }
    finally {
        [void][BinaryDisplay.Mag]::MagUninitialize()
    }
}