# Renders every staging view of the village map to screenshots/map_<view>.png.
# Godot keeps the window alive after --shot on some drivers, so each run is
# bounded: wait for the PNG to be rewritten, then stop the process pair.

param(
    [string]$Godot = "C:\Users\Matthew\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
    [int]$TimeoutSeconds = 180
)

$views = @(
    'default', 'village_overview', 'home_ext', 'home_int', 'road', 'terrace',
    'post_office', 'recycling', 'school_gate', 'school_yard', 'corridor_view',
    'classroom', 'staff_room', 'bk_room', 'lab', 'warehouse', 'ewaste_shed',
    'indah_closeup', 'topdown', 'church', 'church_int'
)

$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
$failed = 0
foreach ($view in $views) {
    $relative = "screenshots/map_$view.png"
    $absolute = Join-Path $root $relative
    $before = $null
    if (Test-Path $absolute) { $before = (Get-Item $absolute).LastWriteTimeUtc }
    $arguments = @(
        '--path', '.', '--resolution', '1440x810', '--audio-driver', 'Dummy',
        '--quit-after', '40', '--', "--view=$view", "--shot=$relative"
    )
    $process = Start-Process -FilePath $Godot -ArgumentList $arguments -PassThru -NoNewWindow `
        -RedirectStandardOutput "$env:TEMP\ruang10_shot_$view.log" `
        -RedirectStandardError  "$env:TEMP\ruang10_shot_$view.err"
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 400
        if (Test-Path $absolute) {
            $stamp = (Get-Item $absolute).LastWriteTimeUtc
            if ($null -eq $before -or $stamp -gt $before) { break }
        }
        if ($process.HasExited) { break }
    }
    Start-Sleep -Milliseconds 900
    Get-Process -Id $process.Id -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Get-Process | Where-Object { $_.ProcessName -like 'Godot*' } | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 400
    $fresh = (Test-Path $absolute) -and ((Get-Item $absolute).LastWriteTimeUtc -ne $before)
    if ($fresh) {
        Write-Output "OK   $view"
    } else {
        Write-Output "FAIL $view"
        $failed++
    }
}
Pop-Location
Write-Output "RENDER DONE failures=$failed"
exit $failed
