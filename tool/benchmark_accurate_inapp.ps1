# Automated 5-pass performance benchmark script measuring in-app latency, external dispatch, and gfxinfo scrolling
param(
    [string]$DeviceSerial = "988dd641513857525130",
    [string]$AdbPath = "C:\Users\hegazy\AppData\Local\Android\Sdk\platform-tools\adb.exe",
    [int]$Iterations = 5
)

$ErrorActionPreference = "Stop"

function Adb-Run([string[]]$cmdArgs) {
    & $AdbPath -s $DeviceSerial @cmdArgs
}

function Tap-Target([int]$x, [int]$y) {
    Adb-Run @("shell", "input", "tap", "$x", "$y") | Out-Null
}

function Press-Back() {
    Adb-Run @("shell", "input", "keyevent", "4") | Out-Null
}

function Get-PerfFinish([string]$journeyName) {
    $logs = Adb-Run @("logcat", "-d")
    $pattern = "\[PERF_FINISH\] " + [regex]::Escape($journeyName) + ": TOTAL (\d+)ms"
    $matchVal = $null
    foreach ($line in ($logs -split "`n")) {
        if ($line -match $pattern) {
            $matchVal = [int]$Matches[1]
        }
    }
    return $matchVal
}

function Measure-Scroll([string]$label) {
    Adb-Run @("shell", "dumpsys", "gfxinfo", "org.noor.noor", "reset") | Out-Null
    # 3 repeatable swipes down
    for ($i = 0; $i -lt 3; $i++) {
        Adb-Run @("shell", "input", "swipe", "720", "2100", "720", "700", "320") | Out-Null
        Start-Sleep -Milliseconds 180
    }
    Start-Sleep -Milliseconds 600

    $out = (Adb-Run @("shell", "dumpsys", "gfxinfo", "org.noor.noor")) -join "`n"

    $total = 0; $janky = 0; $jankPct = 0.0; $p50 = 0; $p90 = 0; $p95 = 0; $p99 = 0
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

    return [PSCustomObject]@{
        Label = $label
        TotalFrames = $total
        JankyFrames = $janky
        JankPct = $jankPct
        P50_ms = $p50
        P90_ms = $p90
        P95_ms = $p95
        P99_ms = $p99
    }
}

Write-Host "=========================================================="
Write-Host "   NOOR Full-Scope Performance Benchmark ($Iterations passes)"
Write-Host "   Device: Samsung Galaxy Note 8 ($DeviceSerial)"
Write-Host "=========================================================="

# Ensure screen is on and unlocked
Adb-Run @("shell", "svc", "power", "stayon", "true") | Out-Null
Adb-Run @("shell", "input", "keyevent", "82") | Out-Null

$results = @{
    ColdLaunch_InApp = @()
    ColdLaunch_AmStart = @()
    TabSwitch_Quran_InApp = @()
    TabSwitch_Worship_InApp = @()
    TabSwitch_Library_InApp = @()
    TabSwitch_Home_InApp = @()
    QuranReader_Surah2_InApp = @()
    QuranReader_Surah2_Ext = @()
    ModeToggle_Mushaf_InApp = @()
    ModeToggle_Ayah_InApp = @()
    Settings_InApp = @()
    Settings_Ext = @()
    Prayer_InApp = @()
    Hadith_InApp = @()
    CustomizeSheet_InApp = @()
    CrescentDialog_InApp = @()
    Scroll_HomeCold_Total = @()
    Scroll_HomeCold_JankPct = @()
    Scroll_HomeCold_P90 = @()
    Scroll_HomeWarm_Total = @()
    Scroll_HomeWarm_JankPct = @()
    Scroll_HomeWarm_P90 = @()
    Scroll_QuranList_Total = @()
    Scroll_QuranList_JankPct = @()
    Scroll_QuranList_P90 = @()
}

for ($i = 1; $i -le $Iterations; $i++) {
    Write-Host "`n--- Running Pass $i of $Iterations ---"

    # 1. Cold Launch
    Adb-Run @("shell", "am", "force-stop", "org.noor.noor") | Out-Null
    Start-Sleep -Milliseconds 800
    Adb-Run @("logcat", "-c") | Out-Null
    
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $amStartLines = Adb-Run @("shell", "am", "start", "-W", "-n", "org.noor.noor/.MainActivity")
    Start-Sleep -Milliseconds 600
    $sw.Stop()

    $inAppCold = Get-PerfFinish "ColdLaunch"
    $amStartTotal = $sw.ElapsedMilliseconds
    foreach ($line in $amStartLines) {
        if ($line -match "TotalTime:\s*(\d+)") {
            $amStartTotal = [int]$Matches[1]
        }
    }
    
    Write-Host "  Cold Launch: In-App = $inAppCold ms | OS/am start Total = $amStartTotal ms"
    if ($inAppCold) { $results["ColdLaunch_InApp"] += $inAppCold }
    if ($amStartTotal) { $results["ColdLaunch_AmStart"] += $amStartTotal }

    # 2. First Screen (Home) Cold Scrolling
    $homeCold = Measure-Scroll "Home_Cold"
    Write-Host "  Home (Cold) Scroll: Total=$($homeCold.TotalFrames) frames | Jank=$($homeCold.JankPct)% | p90=$($homeCold.P90_ms)ms"
    $results["Scroll_HomeCold_Total"] += $homeCold.TotalFrames
    $results["Scroll_HomeCold_JankPct"] += $homeCold.JankPct
    $results["Scroll_HomeCold_P90"] += $homeCold.P90_ms

    # Scroll back to top
    for ($s = 0; $s -lt 3; $s++) {
        Adb-Run @("shell", "input", "swipe", "720", "700", "720", "2100", "200") | Out-Null
        Start-Sleep -Milliseconds 100
    }
    Start-Sleep -Milliseconds 400

    # 3. Same Screen (Home) Warm Scrolling
    $homeWarm = Measure-Scroll "Home_Warm"
    Write-Host "  Home (Warm) Scroll: Total=$($homeWarm.TotalFrames) frames | Jank=$($homeWarm.JankPct)% | p90=$($homeWarm.P90_ms)ms"
    $results["Scroll_HomeWarm_Total"] += $homeWarm.TotalFrames
    $results["Scroll_HomeWarm_JankPct"] += $homeWarm.JankPct
    $results["Scroll_HomeWarm_P90"] += $homeWarm.P90_ms

    # Scroll back to top
    for ($s = 0; $s -lt 3; $s++) {
        Adb-Run @("shell", "input", "swipe", "720", "700", "720", "2100", "200") | Out-Null
        Start-Sleep -Milliseconds 100
    }
    Start-Sleep -Milliseconds 400

    # 4. Customize Cards Sheet
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 308 182 # Customize button in RTL
    Start-Sleep -Milliseconds 600
    $inAppCustomize = Get-PerfFinish "OpenCustomizeCardsSheet"
    Write-Host "  Customize Sheet: In-App = $inAppCustomize ms"
    if ($inAppCustomize) { $results["CustomizeSheet_InApp"] += $inAppCustomize }
    Press-Back # close sheet
    Start-Sleep -Milliseconds 400

    # 5. Settings Screen from Home
    Adb-Run @("logcat", "-c") | Out-Null
    $swSettings = [System.Diagnostics.Stopwatch]::StartNew()
    Tap-Target 112 182 # Settings icon in RTL
    Start-Sleep -Milliseconds 700
    $swSettings.Stop()
    $inAppSettings = Get-PerfFinish "OpenSettings"
    Write-Host "  Settings Screen: In-App = $inAppSettings ms | Dispatch+Ext = $($swSettings.ElapsedMilliseconds) ms"
    if ($inAppSettings) { $results["Settings_InApp"] += $inAppSettings }
    $results["Settings_Ext"] += $swSettings.ElapsedMilliseconds

    # 6. Crescent Adjustment Dialog inside Settings
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 720 2517 # Crescent adjustment tile
    Start-Sleep -Milliseconds 600
    $inAppCrescent = Get-PerfFinish "OpenCrescentDialog"
    Write-Host "  Crescent Dialog: In-App = $inAppCrescent ms"
    if ($inAppCrescent) { $results["CrescentDialog_InApp"] += $inAppCrescent }
    Press-Back # close dialog
    Start-Sleep -Milliseconds 300
    Press-Back # return to Home
    Start-Sleep -Milliseconds 400

    # 7. Prayer Screen from Home timeline card
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 720 865 # Prayer card
    Start-Sleep -Milliseconds 600
    $inAppPrayer = Get-PerfFinish "OpenPrayerScreen"
    Write-Host "  Prayer Screen: In-App = $inAppPrayer ms"
    if ($inAppPrayer) { $results["Prayer_InApp"] += $inAppPrayer }
    Press-Back # return to Home
    Start-Sleep -Milliseconds 400

    # 8. Tab Switch: Home (0) -> Quran (1)
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 900 2670
    Start-Sleep -Milliseconds 500
    $inAppTabQuran = Get-PerfFinish "TabSwitch_0_to_1"
    Write-Host "  Tab Switch Home->Quran: In-App = $inAppTabQuran ms"
    if ($inAppTabQuran) { $results["TabSwitch_Quran_InApp"] += $inAppTabQuran }

    # 9. Quran List Scrolling
    $quranScroll = Measure-Scroll "QuranList"
    Write-Host "  Quran List Scroll: Total=$($quranScroll.TotalFrames) frames | Jank=$($quranScroll.JankPct)% | p90=$($quranScroll.P90_ms)ms"
    $results["Scroll_QuranList_Total"] += $quranScroll.TotalFrames
    $results["Scroll_QuranList_JankPct"] += $quranScroll.JankPct
    $results["Scroll_QuranList_P90"] += $quranScroll.P90_ms

    # Scroll back to top
    for ($s = 0; $s -lt 3; $s++) {
        Adb-Run @("shell", "input", "swipe", "720", "700", "720", "2100", "200") | Out-Null
        Start-Sleep -Milliseconds 100
    }
    Start-Sleep -Milliseconds 400

    # 10. Quran Reader: Surah 2 (Al-Baqarah, 286 ayahs)
    Adb-Run @("logcat", "-c") | Out-Null
    $swReader = [System.Diagnostics.Stopwatch]::StartNew()
    Tap-Target 720 1690 # Surah 2
    Start-Sleep -Milliseconds 800
    $swReader.Stop()
    $inAppReader = Get-PerfFinish "OpenQuranReader_Surah2"
    Write-Host "  Quran Reader (Surah 2): In-App = $inAppReader ms | Dispatch+Ext = $($swReader.ElapsedMilliseconds) ms"
    if ($inAppReader) { $results["QuranReader_Surah2_InApp"] += $inAppReader }
    $results["QuranReader_Surah2_Ext"] += $swReader.ElapsedMilliseconds

    # 11. Mode Toggle: Ayah-by-Ayah -> Continuous Mushaf
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 658 182 # mode toggle
    Start-Sleep -Milliseconds 600
    $inAppToggleMushaf = Get-PerfFinish "ToggleReadingMode"
    Write-Host "  Mode Toggle to Mushaf: In-App = $inAppToggleMushaf ms"
    if ($inAppToggleMushaf) { $results["ModeToggle_Mushaf_InApp"] += $inAppToggleMushaf }

    # 12. Mode Toggle: Continuous Mushaf -> Ayah-by-Ayah
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 658 182 # mode toggle back
    Start-Sleep -Milliseconds 600
    $inAppToggleAyah = Get-PerfFinish "ToggleReadingMode"
    Write-Host "  Mode Toggle to Ayah: In-App = $inAppToggleAyah ms"
    if ($inAppToggleAyah) { $results["ModeToggle_Ayah_InApp"] += $inAppToggleAyah }

    Press-Back # return to Quran Tab
    Start-Sleep -Milliseconds 400

    # 13. Tab Switch: Quran (1) -> Worship (2)
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 540 2670
    Start-Sleep -Milliseconds 500
    $inAppTabWorship = Get-PerfFinish "TabSwitch_1_to_2"
    Write-Host "  Tab Switch Quran->Worship: In-App = $inAppTabWorship ms"
    if ($inAppTabWorship) { $results["TabSwitch_Worship_InApp"] += $inAppTabWorship }

    # 14. Tab Switch: Worship (2) -> Library (3)
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 180 2670
    Start-Sleep -Milliseconds 500
    $inAppTabLib = Get-PerfFinish "TabSwitch_2_to_3"
    Write-Host "  Tab Switch Worship->Library: In-App = $inAppTabLib ms"
    if ($inAppTabLib) { $results["TabSwitch_Library_InApp"] += $inAppTabLib }

    # 15. Hadith Screen from Library
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 1061 1150 # Hadith card
    Start-Sleep -Milliseconds 600
    $inAppHadith = Get-PerfFinish "OpenHadithScreen"
    Write-Host "  Hadith Screen: In-App = $inAppHadith ms"
    if ($inAppHadith) { $results["Hadith_InApp"] += $inAppHadith }
    Press-Back # return to Library
    Start-Sleep -Milliseconds 400

    # 16. Tab Switch: Library (3) -> Home (0)
    Adb-Run @("logcat", "-c") | Out-Null
    Tap-Target 1260 2670
    Start-Sleep -Milliseconds 500
    $inAppTabHome = Get-PerfFinish "TabSwitch_3_to_0"
    Write-Host "  Tab Switch Library->Home: In-App = $inAppTabHome ms"
    if ($inAppTabHome) { $results["TabSwitch_Home_InApp"] += $inAppTabHome }
}

function Get-Median($arr) {
    if (!$arr -or $arr.Count -eq 0) { return "N/A" }
    $sorted = $arr | Sort-Object
    $mid = [math]::Floor($sorted.Count / 2)
    if ($sorted.Count % 2 -eq 1) {
        return $sorted[$mid]
    } else {
        return [math]::Round(($sorted[$mid - 1] + $sorted[$mid]) / 2.0, 1)
    }
}

Write-Host "`n=========================================================="
Write-Host "   BENCHMARK SUMMARY (Medians over $Iterations passes)"
Write-Host "=========================================================="
$summary = [ordered]@{
    "Cold Launch (In-App Dart to Usable Frame)" = "$(Get-Median $results['ColdLaunch_InApp']) ms"
    "Cold Launch (am start Total: OS Zygote+ART+Engine)" = "$(Get-Median $results['ColdLaunch_AmStart']) ms"
    "Tab Switch Home -> Quran" = "$(Get-Median $results['TabSwitch_Quran_InApp']) ms"
    "Tab Switch Quran -> Worship" = "$(Get-Median $results['TabSwitch_Worship_InApp']) ms"
    "Tab Switch Worship -> Library" = "$(Get-Median $results['TabSwitch_Library_InApp']) ms"
    "Tab Switch Library -> Home" = "$(Get-Median $results['TabSwitch_Home_InApp']) ms"
    "Quran Reader Open (Surah 2, 286 ayahs) [In-App]" = "$(Get-Median $results['QuranReader_Surah2_InApp']) ms"
    "Quran Reader Open (Surah 2) [ADB Dispatch + Ext]" = "$(Get-Median $results['QuranReader_Surah2_Ext']) ms"
    "Mode Toggle: Ayah -> Mushaf [In-App]" = "$(Get-Median $results['ModeToggle_Mushaf_InApp']) ms"
    "Mode Toggle: Mushaf -> Ayah [In-App]" = "$(Get-Median $results['ModeToggle_Ayah_InApp']) ms"
    "Settings Screen Open [In-App]" = "$(Get-Median $results['Settings_InApp']) ms"
    "Settings Screen Open [ADB Dispatch + Ext]" = "$(Get-Median $results['Settings_Ext']) ms"
    "Prayer Screen Open [In-App]" = "$(Get-Median $results['Prayer_InApp']) ms"
    "Hadith Screen Open [In-App]" = "$(Get-Median $results['Hadith_InApp']) ms"
    "Customize Cards Bottom Sheet [In-App]" = "$(Get-Median $results['CustomizeSheet_InApp']) ms"
    "Crescent Sighting Dialog [In-App]" = "$(Get-Median $results['CrescentDialog_InApp']) ms"
    "Home Scroll (Cold): Total Frames" = "$(Get-Median $results['Scroll_HomeCold_Total'])"
    "Home Scroll (Cold): Jank %" = "$(Get-Median $results['Scroll_HomeCold_JankPct']) %"
    "Home Scroll (Cold): 90th percentile" = "$(Get-Median $results['Scroll_HomeCold_P90']) ms"
    "Home Scroll (Warm): Total Frames" = "$(Get-Median $results['Scroll_HomeWarm_Total'])"
    "Home Scroll (Warm): Jank %" = "$(Get-Median $results['Scroll_HomeWarm_JankPct']) %"
    "Home Scroll (Warm): 90th percentile" = "$(Get-Median $results['Scroll_HomeWarm_P90']) ms"
    "Quran List Scroll: Total Frames" = "$(Get-Median $results['Scroll_QuranList_Total'])"
    "Quran List Scroll: Jank %" = "$(Get-Median $results['Scroll_QuranList_JankPct']) %"
    "Quran List Scroll: 90th percentile" = "$(Get-Median $results['Scroll_QuranList_P90']) ms"
}

$summary.GetEnumerator() | Format-Table -AutoSize
