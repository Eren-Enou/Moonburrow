param(
    [string]$AvdName = 'Moonburrow_API35',
    [string]$JavaHome = $env:JAVA_HOME,
    [int]$Port = 5554
)
$ErrorActionPreference = 'Stop'
$moonWorkspace = Split-Path $PSScriptRoot -Parent
$moonSdk = Join-Path $moonWorkspace '.tools/android-sdk'
$moonEmulator = Join-Path $moonSdk 'emulator/emulator.exe'
if (-not (Test-Path -LiteralPath $moonEmulator)) {
    throw 'Run tools/bootstrap_android_emulator.py first; tools are local and excluded from Git.'
}
if ($AvdName -notmatch '^[A-Za-z0-9_-]+$' -or $Port -lt 5554 -or $Port -gt 5682 -or $Port % 2 -ne 0) {
    throw 'Use a simple AVD name and an even emulator port from 5554 through 5682.'
}
# Fail before any guest launch rather than silently relying on unsupported TCG.
$moonAcceleration = & $moonEmulator -accel-check 2>&1
$moonAccelerationExit = $LASTEXITCODE
$moonAcceleration | Write-Output
if ($moonAccelerationExit -ne 0) {
    throw 'No usable Android hypervisor. Connect a compatible phone, or enable firmware virtualization and Windows Hypervisor Platform, reboot, then rerun. This script changes neither firmware nor Windows features.'
}
$env:ANDROID_HOME = $moonSdk
$env:ANDROID_SDK_ROOT = $moonSdk
$env:ANDROID_AVD_HOME = Join-Path $moonWorkspace '.tools/android-avd'
New-Item -ItemType Directory -Force -Path $env:ANDROID_AVD_HOME | Out-Null
$moonAvdPath = Join-Path $env:ANDROID_AVD_HOME "$AvdName.avd"
if (-not (Test-Path -LiteralPath (Join-Path $moonAvdPath 'config.ini'))) {
    if (-not $JavaHome) { throw 'Set JAVA_HOME or pass -JavaHome to create the isolated AVD.' }
    $env:JAVA_HOME = $JavaHome
    'no' | & (Join-Path $moonSdk 'cmdline-tools/latest/bin/avdmanager.bat') create avd --name $AvdName --package 'system-images;android-35;default;x86_64' --path $moonAvdPath --device pixel
    if ($LASTEXITCODE -ne 0) { throw 'AVD creation failed. Register the emulator package with SDK Manager if requested.' }
    $moonConfig = Join-Path $moonAvdPath 'config.ini'
    $moonDimensions = [ordered]@{
        'hw.lcd.width'='540'; 'hw.lcd.height'='960'; 'hw.lcd.density'='240';
        'hw.ramSize'='2048'; 'hw.cpu.ncore'='4'; 'showDeviceFrame'='no';
        'skin.name'='540x960'; 'skin.path'='_no_skin'; 'fastboot.forceColdBoot'='yes'
    }
    $moonLines = @(Get-Content -LiteralPath $moonConfig | Where-Object {
        -not $moonDimensions.Contains(($_ -split '=',2)[0].Trim())
    })
    foreach ($moonKey in $moonDimensions.Keys) { $moonLines += "$moonKey=$($moonDimensions[$moonKey])" }
    [IO.File]::WriteAllLines($moonConfig, $moonLines, [Text.UTF8Encoding]::new($false))
}
# Foreground process keeps the host session/handle observable. No visible window.
& $moonEmulator -avd $AvdName -accel on -gpu auto -no-window -no-audio -no-boot-anim -no-snapshot -port $Port
if ($LASTEXITCODE -ne 0) { throw "Android emulator exited with code $LASTEXITCODE" }
