# Run from the project root in PowerShell:  .\scripts\setup_windows.ps1
# Generates the Android platform folder (once), installs packages, runs checks.
$ErrorActionPreference = "Stop"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host "Flutter is not on PATH. Install it first (see README, section 'Install Flutter on Windows')." -ForegroundColor Red
  exit 1
}

if (-not (Test-Path "android")) {
  Write-Host "Generating Android platform files..." -ForegroundColor Cyan
  flutter create . --project-name swiftdrop_app --platforms=android
  # 'flutter create' must NOT replace our entry point; verify it is still ours.
  if (-not (Select-String -Path "lib\main.dart" -Pattern "SwiftDropApp" -Quiet)) {
    Write-Host "lib\main.dart was replaced by the template. Restore it from the ZIP (it should call SwiftDropApp)." -ForegroundColor Red
    exit 1
  }
}

flutter pub get
dart format .
flutter analyze
flutter test

Write-Host ""
Write-Host "Done. Start an emulator, then run:  flutter run --dart-define=USE_MOCK=true" -ForegroundColor Green
