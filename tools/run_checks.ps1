param([string]$Godot = '.tools/godot/Godot_v4.5.2-stable_win64_console.exe', [switch]$Render, [string]$Python = 'python')
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Godot)) {
    # A linked worktree (e.g. the art worktree) has no untracked .tools; use the
    # main checkout's toolchain, found through the shared git directory.
    $common = (& git rev-parse --path-format=absolute --git-common-dir).Trim()
    $shared = Join-Path (Split-Path $common -Parent) $Godot
    if (Test-Path $shared) { $Godot = $shared }
}
function Invoke-GodotCheck([string[]]$GodotArgs) {
	$ErrorActionPreference = 'Continue'
    $checkOutput = & $Godot @GodotArgs 2>&1
    $checkExit = $LASTEXITCODE
    $checkOutput | ForEach-Object { Write-Output $_ }
    if ($checkExit -ne 0 -or ($checkOutput -join "`n") -match '(SCRIPT ERROR:|ERROR:)') {
        throw "Godot check failed (exit $checkExit): $($GodotArgs -join ' ')"
    }
}
$null = Get-Command $Python -ErrorAction Stop
& $Python tools/agent_session.py assert-owner
if ($LASTEXITCODE -ne 0) {
    throw 'Run checks under the exclusive Moonburrow agent session through agent_session.py run.'
}
function Invoke-HostSafetyChecks {
    # unittest writes normal progress to stderr. Windows PowerShell 5 wraps
    # that as NativeCommandError; decide success from the real exit status.
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = $null
    $hostCheckOutput = & $Python -m unittest discover -s tests -p 'test_*.py' 2>&1
    $hostCheckExit = $LASTEXITCODE
    $hostCheckOutput | ForEach-Object { Write-Output $_.ToString() }
    if ($null -eq $hostCheckExit -or $hostCheckExit -ne 0) {
        throw "Host Android safety tests failed (exit $hostCheckExit)"
    }
}
Invoke-HostSafetyChecks
Invoke-GodotCheck @('--headless', '--editor', '--path', '.', '--import')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/atelier_assets_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/atelier_state_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/atelier_ui_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/resident_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_portrait_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/native_atelier_fixture_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_sketchbook_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/sketchbook_pages_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_gallery_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_editor_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_pilot_v2_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_component_pack_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_ingest_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/wander_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/companions_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/journal_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/sanctuary_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/wardrobe_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/merge_flow_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/page_width_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/ideas_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/familiar_depth_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/exploration_depth_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/collection_preview_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_integration_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/playtest_entry_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/painted_atelier_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/living_sanctuary_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/aspirations_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/sanctuary_expression_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/interface_polish_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/player_experience_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/household_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/arrangements_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_session_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/memories_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tale_framework_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/route_probe.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/long_session_review.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tools/small_scenes.gd', '--', '--check')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/progression_audit.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/save_resilience_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/content_ledger_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/edge_cases_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/dye_mask_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/large_catalog_review.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/keeper_candidate_check_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tales_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tale_expression_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tale_retelling_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tale_lint_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/creative_evenings_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/idle_hands_review.gd', '--', '120')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/workshop_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/layer_kit_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tale_keeper_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/portrait_export_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/screen_fit_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/hex_practice_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/hex_stone_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/velvet_occasion_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/painted_scenes_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/wisp_moonwater_assets_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/familiar_drafts_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/redesign_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/garden_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/wisp_tale_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/cinder_tale_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/ending_art_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/settings_persistence_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/nyx_tale_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/selene_tale_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/tale_walk_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/makeup_test.gd')
Invoke-GodotCheck @('--headless', '--path', '.', '--script', 'tests/player_journey_review.gd')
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
# What passed, for tools/preflight.py: a build needs the suite's pass on exactly
# this game.
& $Python tools/preflight.py stamp
Write-Output 'All requested Moonburrow checks and host Android safety tests passed without Godot error logs.'
