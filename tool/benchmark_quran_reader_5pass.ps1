$AdbPath = "C:\Users\hegazy\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$DeviceSerial = "988dd641513857525130"
$results = @()
$extResults = @()

for ($i = 1; $i -le 5; $i++) {
    & $AdbPath -s $DeviceSerial logcat -c
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    & $AdbPath -s $DeviceSerial shell input tap 720 1690
    Start-Sleep -Milliseconds 800
    $sw.Stop()

    $logs = & $AdbPath -s $DeviceSerial logcat -d
    $pattern = '\[PERF_FINISH\] OpenQuranReader_Surah2: TOTAL (\d+)ms'
    $val = $null
    foreach ($line in ($logs -split "`n")) {
        if ($line -match $pattern) { $val = [int]$Matches[1] }
    }
    Write-Host "Pass ${i}: In-App = $val ms | Dispatch+Ext = $($sw.ElapsedMilliseconds) ms"
    if ($val) { $results += $val }
    $extResults += $sw.ElapsedMilliseconds

    & $AdbPath -s $DeviceSerial shell input keyevent 4
    Start-Sleep -Milliseconds 600
}

$sorted = $results | Sort-Object
$mid = [math]::Floor($sorted.Count / 2)
$medianInApp = if ($sorted.Count % 2 -eq 1) { $sorted[$mid] } else { [math]::Round(($sorted[$mid-1] + $sorted[$mid]) / 2.0, 1) }

$sortedExt = $extResults | Sort-Object
$midExt = [math]::Floor($sortedExt.Count / 2)
$medianExt = if ($sortedExt.Count % 2 -eq 1) { $sortedExt[$midExt] } else { [math]::Round(($sortedExt[$midExt-1] + $sortedExt[$midExt]) / 2.0, 1) }

Write-Host "`nMedian Surah 2 Reader Open (In-App): $medianInApp ms"
Write-Host "Median Surah 2 Reader Open (Dispatch+Ext): $medianExt ms"
