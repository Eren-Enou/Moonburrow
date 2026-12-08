param([string]$Godot = '.tools/godot/Godot_v4.5.2-stable_win64_console.exe', [switch]$Render)
$ErrorActionPreference = 'Stop'
function Invoke-GodotCheck([string[]]$GodotArgs) {
	$ErrorActionPreference = 'Continue'
    $checkOutput = & $Godot @GodotArgs 2>&1
    $checkExit = $LASTEXITCODE
    $checkOutput | ForEach-Object { Write-Output $_ }
    if ($checkExit -ne 0 -or ($checkOutput -join "`n") -match '(SCRIPT ERROR:|ERROR:)') {
        throw "Godot check failed (exit $checkExit): $($GodotArgs -join ' ')"
    }
}
Invoke-GodotCheck @('--headless', '--editor', '--path', '.', '--import')
foreach ($testFile in @('test_runner.gd', 'progression_test.gd', 'save_safety_test.gd', 'baseline_save_test.gd', 'asset_audit.gd', 'input_test.gd', 'touch_scroll_test.gd', 'audio_test.gd', 'audio_compatibility_test.gd', 'back_navigation_test.gd', 'launcher_icon_review.gd')) {
    Invoke-GodotCheck @('--headless', '--path', '.', '--script', "tests/$testFile")
}
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/persistence_process.gd', '--', 'write')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/persistence_process.gd', '--', 'read')
if ($Render) {
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/launcher_icon_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/input_test.gd', '--', '--tall')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/input_test.gd', '--', '--wide')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/ui_smoke.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/guidance_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/grimoire_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/ambience_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/ingredient_art_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/offering_art_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/decoration_art_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/decoration_edge_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/supporting_art_review.gd')
    Invoke-GodotCheck @('--path', '.', '--script', 'tests/effects_review.gd')
}
Write-Output 'All requested Moonburrow checks passed without Godot error logs.'
