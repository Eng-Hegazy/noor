param(
    [string]$DeviceSerial = "988dd641513857525130",
    [string]$OutputDir = "C:\noor3\noor-flutter-scaffold-fixed\noor\benchmark_profile_suite"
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
    Start-Sleep -Milliseconds 300
}

function Get-Median([double[]]$values) {
    if ($values.Count -eq 0) { return 0 }
    $sorted = $values | Sort-Object
    $mid = [math]::Floor($sorted.Count / 2)
    if ($sorted.Count % 2 -eq 0) {
        return [math]::Round(($sorted[$mid - 1] + $sorted[$mid]) / 2.0, 1)
    } else {
        return [math]::Round($sorted[$mid], 1)
    }
}

Wake-Device

# ==============================================================================
# TEST 1: Cold Launch Until Screen Usable (5 repeated runs)
# ==============================================================================
Write-Output "`n========================================================"
Write-Output "TEST 1: Cold Launch Until Screen Usable (5 Runs)"
Write-Output "========================================================"
$coldLaunchTimes = @()
for ($run = 1; $run -le 5; $run++) {
    Run-Adb "am force-stop org.noor.noor" | Out-Null
    Start-Sleep -Milliseconds 1200
    
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $amOut = (Run-Adb "am start -W -n org.noor.noor/.MainActivity") -join "`n"
    $sw.Stop()
    
    # Parse TotalTime from am start
    $totalTime = 0
    $m = [regex]::Match($amOut, 'TotalTime:\s*(\d+)')
    if ($m.Success) {
        $totalTime = [double]$m.Groups[1].Value
    } else {
        $totalTime = $sw.ElapsedMilliseconds
    }
    
    # Wait for the Flutter view to finish post-frame rendering
    Start-Sleep -Milliseconds 1500
    $coldLaunchTimes += $totalTime
    Write-Output "  Run $($run): ${totalTime} ms"
}
$medianColdLaunch = Get-Median $coldLaunchTimes
Write-Output ">>> MEDIAN Cold Launch: $medianColdLaunch ms`n"

# ==============================================================================
# TEST 2: Opening Main Tabs and Returning (5 repeated runs)
# ==============================================================================
Write-Output "========================================================"
Write-Output "TEST 2: Opening Each Main Tab and Returning (5 Runs)"
Write-Output "========================================================"
# Navigation tab coordinates:
# Today/Home: 1260 2650 | Quran: 900 2650 | Worship: 540 2650 | Library: 180 2650

$tabResults = @{
    "HomeToQuran" = @()
    "QuranToHome" = @()
    "HomeToWorship" = @()
    "WorshipToHome" = @()
    "HomeToLibrary" = @()
    "LibraryToHome" = @()
}

for ($run = 1; $run -le 5; $run++) {
    Write-Output "--- Tab Run $run ---"
    
    # Ensure starting on Home
    Run-Adb "input tap 1260 2650" | Out-Null
    Start-Sleep -Milliseconds 600

    # 1. Home -> Quran
    Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 900 2650" | Out-Null
    Start-Sleep -Milliseconds 600
    $sw.Stop()
    $tabResults["HomeToQuran"] += $sw.ElapsedMilliseconds
    
    # Quran -> Home
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1260 2650" | Out-Null
    Start-Sleep -Milliseconds 600
    $sw.Stop()
    $tabResults["QuranToHome"] += $sw.ElapsedMilliseconds

    # 2. Home -> Worship
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 540 2650" | Out-Null
    Start-Sleep -Milliseconds 600
    $sw.Stop()
    $tabResults["HomeToWorship"] += $sw.ElapsedMilliseconds

    # Worship -> Home
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1260 2650" | Out-Null
    Start-Sleep -Milliseconds 600
    $sw.Stop()
    $tabResults["WorshipToHome"] += $sw.ElapsedMilliseconds

    # 3. Home -> Library
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 180 2650" | Out-Null
    Start-Sleep -Milliseconds 600
    $sw.Stop()
    $tabResults["HomeToLibrary"] += $sw.ElapsedMilliseconds

    # Library -> Home
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1260 2650" | Out-Null
    Start-Sleep -Milliseconds 600
    $sw.Stop()
    $tabResults["LibraryToHome"] += $sw.ElapsedMilliseconds
}

foreach ($k in $tabResults.Keys) {
    $med = Get-Median $tabResults[$k]
    Write-Output ">>> MEDIAN $($k): $med ms (Runs: $($tabResults[$k] -join ', '))"
}

# ==============================================================================
# TEST 3: Representative Feature Screens Open & Pop (5 repeated runs)
# ==============================================================================
Write-Output "`n========================================================"
Write-Output "TEST 3: Opening Representative Feature Screens & Pop (5 Runs)"
Write-Output "========================================================"

$featureResults = @{
    "Home_Settings_Open" = @()
    "Home_Settings_Pop" = @()
    "Quran_Reader_Open" = @()
    "Quran_Reader_Pop" = @()
    "Worship_Adhkar_Open" = @()
    "Worship_Adhkar_Pop" = @()
    "Worship_Tasbeeh_Open" = @()
    "Worship_Tasbeeh_Pop" = @()
    "Library_Hadith_Open" = @()
    "Library_Hadith_Pop" = @()
}

for ($run = 1; $run -le 5; $run++) {
    Write-Output "--- Feature Screen Run $run ---"
    
    # 1. Home -> Settings -> Pop
    Run-Adb "input tap 1260 2650" | Out-Null
    Start-Sleep -Milliseconds 500
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 75 175" | Out-Null
    Start-Sleep -Milliseconds 800
    $sw.Stop()
    $featureResults["Home_Settings_Open"] += $sw.ElapsedMilliseconds

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1350 175" | Out-Null
    Start-Sleep -Milliseconds 500
    $sw.Stop()
    $featureResults["Home_Settings_Pop"] += $sw.ElapsedMilliseconds

    # 2. Quran -> Reader (Surah 2) -> Pop
    Run-Adb "input tap 900 2650" | Out-Null
    Start-Sleep -Milliseconds 500
    Run-Adb "input swipe 720 700 720 2200 150" | Out-Null
    Start-Sleep -Milliseconds 300
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 720 1680" | Out-Null
    Start-Sleep -Milliseconds 1200
    $sw.Stop()
    $featureResults["Quran_Reader_Open"] += $sw.ElapsedMilliseconds

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1350 175" | Out-Null
    Start-Sleep -Milliseconds 500
    $sw.Stop()
    $featureResults["Quran_Reader_Pop"] += $sw.ElapsedMilliseconds

    # 3. Worship -> Adhkar -> Pop
    Run-Adb "input tap 540 2650" | Out-Null
    Start-Sleep -Milliseconds 500
    Run-Adb "input swipe 720 700 720 2200 150" | Out-Null
    Start-Sleep -Milliseconds 300
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 720 2200" | Out-Null
    Start-Sleep -Milliseconds 800
    $sw.Stop()
    $featureResults["Worship_Adhkar_Open"] += $sw.ElapsedMilliseconds

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1350 175" | Out-Null
    Start-Sleep -Milliseconds 500
    $sw.Stop()
    $featureResults["Worship_Adhkar_Pop"] += $sw.ElapsedMilliseconds

    # 4. Worship -> Tasbeeh -> Pop
    Run-Adb "input tap 540 2650" | Out-Null
    Start-Sleep -Milliseconds 500
    Run-Adb "input swipe 720 700 720 2200 150" | Out-Null
    Start-Sleep -Milliseconds 300
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 720 2500" | Out-Null
    Start-Sleep -Milliseconds 800
    $sw.Stop()
    $featureResults["Worship_Tasbeeh_Open"] += $sw.ElapsedMilliseconds

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1350 175" | Out-Null
    Start-Sleep -Milliseconds 500
    $sw.Stop()
    $featureResults["Worship_Tasbeeh_Pop"] += $sw.ElapsedMilliseconds

    # 5. Library -> Hadith -> Pop
    Run-Adb "input tap 180 2650" | Out-Null
    Start-Sleep -Milliseconds 500
    Run-Adb "input swipe 720 700 720 2200 150" | Out-Null
    Start-Sleep -Milliseconds 300
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1050 1150" | Out-Null
    Start-Sleep -Milliseconds 800
    $sw.Stop()
    $featureResults["Library_Hadith_Open"] += $sw.ElapsedMilliseconds

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1350 175" | Out-Null
    Start-Sleep -Milliseconds 500
    $sw.Stop()
    $featureResults["Library_Hadith_Pop"] += $sw.ElapsedMilliseconds
}

foreach ($k in $featureResults.Keys) {
    $med = Get-Median $featureResults[$k]
    Write-Output ">>> MEDIAN $($k): $med ms (Runs: $($featureResults[$k] -join ', '))"
}

# ==============================================================================
# TEST 4: Tap-to-Response Latency for Common Controls (5 repeated runs)
# ==============================================================================
Write-Output "`n========================================================"
Write-Output "TEST 4: Tap-to-Response Latency for Common Controls (5 Runs)"
Write-Output "========================================================"

# Control A: Tasbeeh Counter Button Tap
Run-Adb "input tap 540 2650" | Out-Null
Start-Sleep -Milliseconds 500
Run-Adb "input swipe 720 700 720 2200 150" | Out-Null
Start-Sleep -Milliseconds 300
Run-Adb "input tap 720 2500" | Out-Null
Start-Sleep -Milliseconds 800

$tasbeehTapTimes = @()
for ($run = 1; $run -le 5; $run++) {
    Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    # Large counter button at x=720, y=1600
    Run-Adb "input tap 720 1600" | Out-Null
    $sw.Stop()
    $tasbeehTapTimes += $sw.ElapsedMilliseconds
    Start-Sleep -Milliseconds 300
}
$medTasbeeh = Get-Median $tasbeehTapTimes
Write-Output ">>> MEDIAN Tasbeeh Tap Response: $medTasbeeh ms (Runs: $($tasbeehTapTimes -join ', '))"
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 500

# Control B: Quran Reader Mode Switch (Ayah <-> Mushaf)
Run-Adb "input tap 900 2650" | Out-Null
Start-Sleep -Milliseconds 500
Run-Adb "input swipe 720 700 720 2200 150" | Out-Null
Start-Sleep -Milliseconds 300
Run-Adb "input tap 720 1680" | Out-Null
Start-Sleep -Milliseconds 1200

$readerToggleTimes = @()
for ($run = 1; $run -le 5; $run++) {
    Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    # Mode switch icon at x=650, y=175
    Run-Adb "input tap 650 175" | Out-Null
    Start-Sleep -Milliseconds 800
    $sw.Stop()
    $readerToggleTimes += $sw.ElapsedMilliseconds
    Start-Sleep -Milliseconds 500
}
$medToggle = Get-Median $readerToggleTimes
Write-Output ">>> MEDIAN Quran Reader Mode Toggle: $medToggle ms (Runs: $($readerToggleTimes -join ', '))"
Run-Adb "input tap 1350 175" | Out-Null
Start-Sleep -Milliseconds 500

# ==============================================================================
# TEST 5: Dialog & Bottom Sheet Opening (5 repeated runs)
# ==============================================================================
Write-Output "`n========================================================"
Write-Output "TEST 5: Bottom Sheet Opening & Closing (5 Runs)"
Write-Output "========================================================"
# Sheet A: Customize Cards Sheet on Home (Tune icon at x=1220, y=175)
Run-Adb "input tap 1260 2650" | Out-Null
Start-Sleep -Milliseconds 500

$customizeSheetTimes = @()
for ($run = 1; $run -le 5; $run++) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Run-Adb "input tap 1220 175" | Out-Null
    Start-Sleep -Milliseconds 700
    $sw.Stop()
    $customizeSheetTimes += $sw.ElapsedMilliseconds
    # Close sheet by tapping Done button at bottom (y=2600) or barrier at top
    Run-Adb "input tap 720 2650" | Out-Null
    Start-Sleep -Milliseconds 400
}
$medCustomSheet = Get-Median $customizeSheetTimes
Write-Output ">>> MEDIAN Customize Sheet Open: $medCustomSheet ms (Runs: $($customizeSheetTimes -join ', '))"

# ==============================================================================
# TEST 6: First Screen Immediately After Cold Launch vs. Warmed Up
# ==============================================================================
Write-Output "`n========================================================"
Write-Output "TEST 6: First Screen (Cold) vs. Warmed Up"
Write-Output "========================================================"
# Measure cold launch first frame scroll
Run-Adb "am force-stop org.noor.noor" | Out-Null
Start-Sleep -Milliseconds 1200
Run-Adb "am start -W -n org.noor.noor/.MainActivity" | Out-Null
Start-Sleep -Milliseconds 2000

# Immediate first scroll (cold)
Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
Run-Adb "input swipe 720 2100 720 700 320" | Out-Null
Start-Sleep -Milliseconds 600
$coldGfx = (Run-Adb "dumpsys gfxinfo org.noor.noor") -join "`n"
$mColdP50 = [regex]::Match($coldGfx, '50th percentile:\s*(\d+)ms')
$mColdP90 = [regex]::Match($coldGfx, '90th percentile:\s*(\d+)ms')
$mColdJank = [regex]::Match($coldGfx, 'Janky frames:\s*(\d+)\s*\(([\d\.]+)%\)')

Write-Output "Cold First Screen Scroll: P50=$($mColdP50.Groups[1].Value)ms, P90=$($mColdP90.Groups[1].Value)ms, Jank=$($mColdJank.Groups[2].Value)%"

# Second scroll (warmed up)
Run-Adb "dumpsys gfxinfo org.noor.noor reset" | Out-Null
Run-Adb "input swipe 720 700 720 2100 200" | Out-Null
Start-Sleep -Milliseconds 400
Run-Adb "input swipe 720 2100 720 700 320" | Out-Null
Start-Sleep -Milliseconds 600
$warmGfx = (Run-Adb "dumpsys gfxinfo org.noor.noor") -join "`n"
$mWarmP50 = [regex]::Match($warmGfx, '50th percentile:\s*(\d+)ms')
$mWarmP90 = [regex]::Match($warmGfx, '90th percentile:\s*(\d+)ms')
$mWarmJank = [regex]::Match($warmGfx, 'Janky frames:\s*(\d+)\s*\(([\d\.]+)%\)')

Write-Output "Warmed-Up Screen Scroll:  P50=$($mWarmP50.Groups[1].Value)ms, P90=$($mWarmP90.Groups[1].Value)ms, Jank=$($mWarmJank.Groups[2].Value)%"

Write-Output "`n========================================================"
Write-Output "PROFILE SUITE COMPLETED"
Write-Output "========================================================"
