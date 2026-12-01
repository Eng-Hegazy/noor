# NOOR Full-App Automated Repeatable Benchmark
param(
    [string]$DeviceSerial = "988dd641513857525130",
    [string]$OutputFile = "benchmark_baseline_raw.txt"
)

$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"

function Run-Adb([string]$cmd) {
    & $adb -s $DeviceSerial shell $cmd
}

function Reset-Gfx {
    Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
}

function Get-GfxMetrics {
    $out = (Run-Adb "dumpsys gfxinfo org.noor.noor") -join "`n"
    $total = 0
    $janky = 0
    $jankPct = 0.0
    $p50 = 0
    $p90 = 0
    $p95 = 0
    $p99 = 0
    $slowUi = 0
    $missedDeadline = 0

    if ($out -match 'Total frames rendered:\s*(\d+)') { $total = [int]$Matches[1] }
    if ($out -match 'Janky frames:\s*(\d+)\s*\(([\d\.]+)%\)') { 
        $janky = [int]$Matches[1]
        $jankPct = [double]$Matches[2]
    }
    if ($out -match '50th percentile:\s*(\d+)ms') { $p50 = [int]$Matches[1] }
    if ($out -match '90th percentile:\s*(\d+)ms') { $p90 = [int]$Matches[1] }
    if ($out -match '95th percentile:\s*(\d+)ms') { $p95 = [int]$Matches[1] }
    if ($out -match '99th percentile:\s*(\d+)ms') { $p99 = [int]$Matches[1] }
    if ($out -match 'Number Slow UI thread:\s*(\d+)') { $slowUi = [int]$Matches[1] }
    if ($out -match 'Number Frame deadline missed:\s*(\d+)') { $missedDeadline = [int]$Matches[1] }

    return [PSCustomObject]@{
        Total = $total
        Janky = $janky
        JankPct = $jankPct
        P50 = $p50
        P90 = $p90
        P95 = $p95
        P99 = $p99
        SlowUi = $slowUi
        MissedDeadline = $missedDeadline
        Raw = $out
    }
}

$results = @()

Write-Output "=== Starting NOOR Full-App Benchmark on $DeviceSerial ==="

# 1. Cold Launch
Write-Output "1. Measuring Cold Launch..."
Run-Adb "am force-stop org.noor.noor" | Out-Null
Start-Sleep -Seconds 1
$startOutput = (Run-Adb "am start -W -n org.noor.noor/.MainActivity") -join "`n"
$totalTime = 0
if ($startOutput -match 'TotalTime:\s*(\d+)') { $totalTime = [int]$Matches[1] }
Start-Sleep -Milliseconds 1500
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Cold Launch & 1st Frame"
    TotalTimeMs = $totalTime
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}
Write-Output "   Cold Launch TotalTime: ${totalTime}ms, 1st frames P90: $($m.P90)ms, Jank: $($m.JankPct)%"

# 2. Tab Navigation
Write-Output "2. Tab Switching..."
# Home -> Quran
Reset-Gfx
Run-Adb "input tap 900 2560" | Out-Null
Start-Sleep -Milliseconds 800
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Tab Switch: Home -> Quran"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Quran -> Worship
Reset-Gfx
Run-Adb "input tap 540 2560" | Out-Null
Start-Sleep -Milliseconds 800
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Tab Switch: Quran -> Worship"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Worship -> Library
Reset-Gfx
Run-Adb "input tap 200 2560" | Out-Null
Start-Sleep -Milliseconds 800
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Tab Switch: Worship -> Library"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Library -> Home
Reset-Gfx
Run-Adb "input tap 1260 2560" | Out-Null
Start-Sleep -Milliseconds 800
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Tab Switch: Library -> Home"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# 3. Home Feed Scrolling
Write-Output "3. Home Feed Scrolling..."
Reset-Gfx
Run-Adb "input swipe 720 2000 720 600 300" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Home Feed Scroll Down"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Scroll back up Home
Run-Adb "input swipe 720 600 720 2000 300" | Out-Null
Start-Sleep -Milliseconds 600

# 4. Prayer Screen
Write-Output "4. Prayer Screen..."
Reset-Gfx
# Tap prayer card at top of Home (720, 700)
Run-Adb "input tap 720 700" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Prayer Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Scroll prayer screen
Reset-Gfx
Run-Adb "input swipe 720 1800 720 600 300" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Prayer Screen Scroll"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Home
Reset-Gfx
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Prayer Screen Pop Back"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# 5. Worship Section: Adhkar & Tasbeeh
Write-Output "5. Worship Section (Adhkar & Tasbeeh)..."
Run-Adb "input tap 540 2560" | Out-Null
Start-Sleep -Milliseconds 600

# Open Adhkar (card at 720, 2150)
Reset-Gfx
Run-Adb "input tap 720 2150" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Adhkar Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Scroll Adhkar
Reset-Gfx
Run-Adb "input swipe 720 2000 720 600 300" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Adhkar Screen Scroll"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Worship
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# Open Tasbeeh (card at 720, 2400)
Reset-Gfx
Run-Adb "input tap 720 2400" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Tasbeeh Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Tap Tasbeeh Counter
Reset-Gfx
Run-Adb "input tap 720 1400" | Out-Null
Start-Sleep -Milliseconds 400
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Tasbeeh Counter Tap"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Worship
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 6. Library Section: Hadith, Ruqyah, Calendar
Write-Output "6. Library Section (Hadith, Ruqyah, Calendar)..."
Run-Adb "input tap 200 2560" | Out-Null
Start-Sleep -Milliseconds 600

# Open Hadith (card at 1000, 1150)
Reset-Gfx
Run-Adb "input tap 1000 1150" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Hadith Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Scroll Hadith
Reset-Gfx
Run-Adb "input swipe 720 2000 720 600 300" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Hadith Screen Scroll"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Library
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# Open Ruqyah (card at 1000, 1550)
Reset-Gfx
Run-Adb "input tap 1000 1550" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Ruqyah Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Scroll Ruqyah
Reset-Gfx
Run-Adb "input swipe 720 2000 720 600 300" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Ruqyah Screen Scroll"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Library
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# Open Hijri Calendar (card at 380, 1950)
Reset-Gfx
Run-Adb "input tap 380 1950" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Calendar Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Library
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 7. Settings & Content Provenance
Write-Output "7. Settings & Provenance..."
Reset-Gfx
Run-Adb "input tap 110 170" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Settings Screen Open"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Scroll Settings
Reset-Gfx
Run-Adb "input swipe 720 2000 720 800 300" | Out-Null
Start-Sleep -Milliseconds 600
$m = Get-GfxMetrics
$results += [PSCustomObject]@{
    Journey = "Settings Screen Scroll"
    TotalTimeMs = "-"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
}

# Return to Home (2 back presses)
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 400
Run-Adb "input tap 1260 2560" | Out-Null
Start-Sleep -Milliseconds 400

Write-Output "`n=== BENCHMARK COMPLETE ==="
$results | Format-Table -AutoSize
$results | Export-Clixml -Path "C:\noor3\noor-flutter-scaffold-fixed\noor\$OutputFile.xml"
