param(
    [string]$DeviceSerial = "988dd641513857525130",
    [string]$OutputDir = "C:\noor3\noor-flutter-scaffold-fixed\noor\benchmark_sustained"
)

$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"

if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

function Run-Adb([string]$cmd) {
    & $adb -s $DeviceSerial shell $cmd
}

function Wake-Device {
    Run-Adb "svc power stayon true" | Out-Null
    Run-Adb "input keyevent 224" | Out-Null
    Run-Adb "input keyevent 82" | Out-Null
    Run-Adb "settings put system pointer_location 0" | Out-Null
    Run-Adb "settings put system accelerometer_rotation 0" | Out-Null
    Run-Adb "settings put system user_rotation 0" | Out-Null
    Start-Sleep -Milliseconds 400
}

function Ensure-AppRunning {
    Wake-Device
    Run-Adb "am start -n org.noor.noor/.MainActivity" | Out-Null
    Start-Sleep -Milliseconds 2000
}

function Capture-Verification([string]$name) {
    Run-Adb "screencap -p /sdcard/bench_$name.png" | Out-Null
    & $adb -s $DeviceSerial pull /sdcard/bench_$name.png "$OutputDir\$name.png" 2>&1 | Out-Null
}

function Measure-SustainedScroll([string]$screenName) {
    # Reset gfxinfo buffer
    Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
    
    # Execute 3 repeatable swipes down (from y=2100 to y=700 over 320ms each)
    for ($i = 0; $i -lt 3; $i++) {
        Run-Adb "input swipe 720 2100 720 700 320" | Out-Null
        Start-Sleep -Milliseconds 180
    }
    # Wait for inertial fling physics to settle
    Start-Sleep -Milliseconds 600

    $out = (Run-Adb "dumpsys gfxinfo org.noor.noor") -join "`n"

    $total = 0; $janky = 0; $jankPct = 0.0; $p50 = 0; $p90 = 0; $p95 = 0; $p99 = 0; $slowUi = 0; $missedDeadline = 0

    $m = [regex]::Matches($out, 'Total frames rendered:\s*(\d+)')
    if ($m.Count -gt 0) { $total = [int]$m[$m.Count - 1].Groups[1].Value }

    $m = [regex]::Matches($out, 'Janky frames:\s*(\d+)\s*\(([\d\.]+)%\)')
    if ($m.Count -gt 0) {
        $janky = [int]$m[$m.Count - 1].Groups[1].Value
        $jankPct = [double]$m[$m.Count - 1].Groups[2].Value
    }

    $m = [regex]::Matches($out, '50th percentile:\s*(\d+)ms')
    if ($m.Count -gt 0) { $p50 = [int]$m[$m.Count - 1].Groups[1].Value }

    $m = [regex]::Matches($out, '90th percentile:\s*(\d+)ms')
    if ($m.Count -gt 0) { $p90 = [int]$m[$m.Count - 1].Groups[1].Value }

    $m = [regex]::Matches($out, '95th percentile:\s*(\d+)ms')
    if ($m.Count -gt 0) { $p95 = [int]$m[$m.Count - 1].Groups[1].Value }

    $m = [regex]::Matches($out, '99th percentile:\s*(\d+)ms')
    if ($m.Count -gt 0) { $p99 = [int]$m[$m.Count - 1].Groups[1].Value }

    $m = [regex]::Matches($out, 'Number Slow UI thread:\s*(\d+)')
    if ($m.Count -gt 0) { $slowUi = [int]$m[$m.Count - 1].Groups[1].Value }

    $m = [regex]::Matches($out, 'Number Frame deadline missed:\s*(\d+)')
    if ($m.Count -gt 0) { $missedDeadline = [int]$m[$m.Count - 1].Groups[1].Value }

    $res = [PSCustomObject]@{
        Screen = $screenName
        TotalFrames = $total
        JankyFrames = $janky
        JankPct = $jankPct
        P50_ms = $p50
        P90_ms = $p90
        P95_ms = $p95
        SlowUi = $slowUi
        MissedDeadline = $missedDeadline
    }

    Write-Output "   [$screenName] Total Frames: $total | Janky: $janky ($jankPct%) | P50: ${p50}ms | P90: ${p90}ms | SlowUI: $slowUi"
    return $res
}

Write-Output "=== Starting Accurate Sustained Scroll Benchmark ==="
Ensure-AppRunning

$allResults = @()

# -------------------------------------------------------------
# 1. Home Feed
# -------------------------------------------------------------
Write-Output "`n1. Measuring Home Feed..."
Run-Adb "input tap 1260 2650" | Out-Null
Start-Sleep -Milliseconds 600
# Scroll to top first
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
Capture-Verification "01_home_feed"
$allResults += Measure-SustainedScroll "Home Feed"

# -------------------------------------------------------------
# 2. Quran Surah List (114 Surahs)
# -------------------------------------------------------------
Write-Output "`n2. Measuring Quran Surah List..."
Run-Adb "input tap 900 2650" | Out-Null
Start-Sleep -Milliseconds 1000
# Scroll to top
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
Capture-Verification "02_quran_list"
$allResults += Measure-SustainedScroll "Quran Surah List"

# -------------------------------------------------------------
# 3. Quran Reader - Ayah Mode (Surah 2 Al-Baqarah, 286 verses)
# -------------------------------------------------------------
Write-Output "`n3. Measuring Quran Reader (Ayah-by-Ayah Mode)..."
# Scroll to top of Surah list to ensure Al-Baqarah card is visible
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
# Tap Al-Baqarah (card 2) at 720, 1680
Run-Adb "input tap 720 1680" | Out-Null
Start-Sleep -Milliseconds 2000
Capture-Verification "03_reader_ayah_mode"
$allResults += Measure-SustainedScroll "Quran Reader (Ayah Mode)"

# -------------------------------------------------------------
# 4. Quran Reader - Mushaf Mode (Switch mode and scroll continuous pages)
# -------------------------------------------------------------
Write-Output "`n4. Measuring Quran Reader (Continuous Mushaf Mode)..."
# Tap mode switch icon in AppBar (x=650, y=175)
Run-Adb "input tap 650 175" | Out-Null
Start-Sleep -Milliseconds 1500
Capture-Verification "04_reader_mushaf_mode"
$allResults += Measure-SustainedScroll "Quran Reader (Mushaf Mode)"

# Pop back from reader to Quran tab using back arrow in AppBar (x=1350, y=175 in RTL)
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 800

# -------------------------------------------------------------
# 5. Worship Hub
# -------------------------------------------------------------
Write-Output "`n5. Measuring Worship Hub..."
Run-Adb "input tap 540 2650" | Out-Null
Start-Sleep -Milliseconds 800
# Scroll to top
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
Capture-Verification "05_worship_hub"
$allResults += Measure-SustainedScroll "Worship Hub"

# -------------------------------------------------------------
# 6. Adhkar Screen (50+ Remembrance items)
# -------------------------------------------------------------
Write-Output "`n6. Measuring Adhkar Screen..."
# Scroll to top of Worship hub
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
# Tap Adhkar card in Worship tab at x=720, y=2200
Run-Adb "input tap 720 2200" | Out-Null
Start-Sleep -Milliseconds 1500
Capture-Verification "06_adhkar_screen"
$allResults += Measure-SustainedScroll "Adhkar Screen"
# Pop back to Worship tab
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 600

# -------------------------------------------------------------
# 7. Library Hub
# -------------------------------------------------------------
Write-Output "`n7. Measuring Library Hub..."
Run-Adb "input tap 180 2650" | Out-Null
Start-Sleep -Milliseconds 800
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
Capture-Verification "07_library_hub"
$allResults += Measure-SustainedScroll "Library Hub"

# -------------------------------------------------------------
# 8. Hadith Screen (42 An-Nawawi Hadith Cards)
# -------------------------------------------------------------
Write-Output "`n8. Measuring Hadith Screen..."
# Scroll to top of Library
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
# Tap Hadith card in Library (first grid item right: x=1050, y=1150 in RTL)
Run-Adb "input tap 1050 1150" | Out-Null
Start-Sleep -Milliseconds 1500
Capture-Verification "08_hadith_screen"
$allResults += Measure-SustainedScroll "Hadith 42 Screen"
# Pop back to Library tab
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 600

# -------------------------------------------------------------
# 9. Ruqyah Screen
# -------------------------------------------------------------
Write-Output "`n9. Measuring Ruqyah Screen..."
# Scroll to top of Library
Run-Adb "input swipe 720 700 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
# Tap Ruqyah card in Library (second row right: x=1050, y=1600)
Run-Adb "input tap 1050 1600" | Out-Null
Start-Sleep -Milliseconds 1500
Capture-Verification "09_ruqyah_screen"
$allResults += Measure-SustainedScroll "Ruqyah Screen"
# Pop back to Library tab
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 600

# -------------------------------------------------------------
# 10. Settings Screen
# -------------------------------------------------------------
Write-Output "`n10. Measuring Settings Screen..."
# Tap settings icon in top app bar (x=75, y=175)
Run-Adb "input tap 75 175" | Out-Null
Start-Sleep -Milliseconds 1200
Capture-Verification "10_settings_screen"
$allResults += Measure-SustainedScroll "Settings Screen"
# Pop back to Library
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 400

# Return to Home tab cleanly
Run-Adb "input tap 1260 2650" | Out-Null

Write-Output "`n=== BENCHMARK COMPLETE ==="
$allResults | Format-Table -AutoSize
$allResults | Export-Clixml -Path "$OutputDir\sustained_benchmark_results.xml"
