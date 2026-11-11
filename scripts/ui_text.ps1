param([string]$Adb = "C:\Users\LAPTOP WORLD\AppData\Local\Android\Sdk\platform-tools\adb.exe")
& $Adb shell uiautomator dump /sdcard/window.xml | Out-Null
$xml = & $Adb shell cat /sdcard/window.xml
[regex]::Matches($xml, '(?:text|content-desc)="([^"]+)"') |
    ForEach-Object { $_.Groups[1].Value } |
    Where-Object { $_ -ne '' } |
    Select-Object -Unique
