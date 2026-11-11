# Records the emulator/device screen with adb (max 180 s per clip) and copies it to the project folder.
# Usage:  .\scripts\record_demo.ps1            (records up to 180 s; press Ctrl+C to stop early)
$ErrorActionPreference = "Stop"

$adb = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adb) {
  $candidate = Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"
  if (Test-Path $candidate) { $adb = $candidate } else {
    Write-Host "adb not found. Add %LOCALAPPDATA%\Android\Sdk\platform-tools to PATH." -ForegroundColor Red
    exit 1
  }
} else { $adb = $adb.Source }

$remote = "/sdcard/swiftdrop_demo.mp4"
Write-Host "Recording... run through the demo on the emulator now. Press Ctrl+C to stop." -ForegroundColor Cyan
try {
  & $adb shell screenrecord --time-limit 180 --bit-rate 8000000 $remote
} finally {
  Start-Sleep -Seconds 2   # let the device finalize the file
  & $adb pull $remote ".\swiftdrop_demo.mp4"
  & $adb shell rm $remote
  Write-Host "Saved .\swiftdrop_demo.mp4" -ForegroundColor Green
}
