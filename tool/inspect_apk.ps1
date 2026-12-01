param(
    [string]$ApkPath = "c:\noor3\noor-flutter-scaffold-fixed\noor\build\app\outputs\flutter-apk\app-profile.apk"
)

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($ApkPath)
$audio = $zip.Entries | Where-Object { $_.FullName -match '\.(mp3|ogg|wav|m4a|aac)$' }
Write-Host "Audio files in APK count: $($audio.Count)"
foreach ($a in $audio) {
    Write-Host "  Found audio: $($a.FullName) ($($a.Length) bytes)"
}

Write-Host "`nLargest 15 entries in APK:"
$largest = $zip.Entries | Sort-Object Length -Descending | Select-Object -First 15
foreach ($e in $largest) {
    Write-Host ("{0,8:N2} MB : {1}" -f ($e.Length / 1MB), $e.FullName)
}
$zip.Dispose()
