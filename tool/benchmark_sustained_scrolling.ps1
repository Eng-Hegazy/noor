# Sustained Repeatable Scrolling Benchmark Suite for NOOR
param(
    [string]$DeviceSerial = "988dd641513857525130",
    [string]$OutputFile = "benchmark_sustained_results.xml"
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
    }
}

function Perform-SustainedScroll {
    Reset-Gfx
    # 3 continuous swipes with realistic fling duration
    for ($i = 0; $i -lt 3; $i++) {
        Run-Adb "input swipe 720 2200 720 600 350" | Out-Null
        Start-Sleep -Milliseconds 200
    }
    Start-Sleep -Milliseconds 600
    return Get-GfxMetrics
}

Write-Output "=== Starting Sustained Scrolling Benchmark on $DeviceSerial ==="

# Wake up screen and ensure stayon
Run-Adb "svc power stayon true" | Out-Null
Run-Adb "input keyevent 224" | Out-Null
Run-Adb "input keyevent 82" | Out-Null
Start-Sleep -Milliseconds 500

# Ensure app is in foreground
Run-Adb "am start -n org.noor.noor/.MainActivity" | Out-Null
Start-Sleep -Milliseconds 1500

$results = @()

# 1. Home Feed Scrolling
Write-Output "1. Measuring Home Feed Sustained Scroll..."
Run-Adb "input tap 1260 2800" | Out-Null
Start-Sleep -Milliseconds 500
Run-Adb "input swipe 720 600 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Home Feed"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"

# 2. Prayer Times Screen Scrolling
Write-Output "2. Measuring Prayer Screen Sustained Scroll..."
# Scroll back to top of Home to see Prayer card
Run-Adb "input swipe 720 600 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 300
Run-Adb "input swipe 720 600 720 2200 200" | Out-Null
Start-Sleep -Milliseconds 400
Run-Adb "input tap 720 700" | Out-Null
Start-Sleep -Milliseconds 1200
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Prayer Times Screen"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 3. Quran Surah List Scrolling
Write-Output "3. Measuring Quran Surah List Sustained Scroll..."
Run-Adb "input tap 900 2800" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Quran Surah List"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"

# 4. Quran Reader Continuous Scroll (Surah 2 Al-Baqarah)
Write-Output "4. Measuring Quran Reader Sustained Scroll..."
# Open Surah Al-Baqarah (card 2)
Run-Adb "input tap 500 1650" | Out-Null
Start-Sleep -Milliseconds 1800
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Quran Reader (Ayah Mode)"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 5. Adhkar Screen Scrolling
Write-Output "5. Measuring Adhkar Screen Sustained Scroll..."
Run-Adb "input tap 540 2800" | Out-Null
Start-Sleep -Milliseconds 800
# Scroll down Worship tab to find Adhkar
Run-Adb "input swipe 720 2200 720 800 250" | Out-Null
Start-Sleep -Milliseconds 400
Run-Adb "input tap 720 2000" | Out-Null
Start-Sleep -Milliseconds 1200
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Adhkar Screen"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 6. Hadith Screen Scrolling (42 Nawawi)
Write-Output "6. Measuring Hadith Screen Sustained Scroll..."
Run-Adb "input tap 200 2800" | Out-Null
Start-Sleep -Milliseconds 800
Run-Adb "input tap 1000 1150" | Out-Null
Start-Sleep -Milliseconds 1200
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Hadith 42 Screen"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 7. Ruqyah Screen Scrolling
Write-Output "7. Measuring Ruqyah Screen Sustained Scroll..."
Run-Adb "input tap 1000 1550" | Out-Null
Start-Sleep -Milliseconds 1200
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Ruqyah Screen"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 600

# 8. Settings Screen Scrolling
Write-Output "8. Measuring Settings Screen Sustained Scroll..."
Run-Adb "input tap 110 170" | Out-Null
Start-Sleep -Milliseconds 1000
$m = Perform-SustainedScroll
$results += [PSCustomObject]@{
    Screen = "Settings Screen"
    TotalFrames = $m.Total
    JankyFrames = $m.Janky
    JankPct = $m.JankPct
    P50 = $m.P50
    P90 = $m.P90
    P95 = $m.P95
    SlowUi = $m.SlowUi
    MissedDeadlines = $m.MissedDeadline
}
Write-Output "   Frames: $($m.Total), Janky: $($m.Janky) ($($m.JankPct)%), P50: $($m.P50)ms, P90: $($m.P90)ms"
Run-Adb "input keyevent 4" | Out-Null
Start-Sleep -Milliseconds 400

# Return to Home tab
Run-Adb "input tap 1260 2800" | Out-Null
Start-Sleep -Milliseconds 400

Write-Output "`n=== SUSTAINED SCROLLING BENCHMARK COMPLETE ==="
$results | Format-Table -AutoSize
$results | Export-Clixml -Path "C:\noor3\noor-flutter-scaffold-fixed\noor\$OutputFile"
