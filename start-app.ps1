$ts = Get-Date -Format "yyyy-MM-dd_HH-mm"
$logFile = Join-Path $PSScriptRoot "logs\expo-$ts.log"
$appDir = Join-Path $PSScriptRoot "app"

Push-Location $appDir
try {
    npx expo start 2>&1 | Tee-Object -FilePath $logFile
}
finally {
    Pop-Location
}
