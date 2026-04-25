$apiDir = 'D:\smart gadgets\smart_gadgets_api'
$outLog = Join-Path $apiDir 'api-dev.out.log'
$errLog = Join-Path $apiDir 'api-dev.err.log'

$existing = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if ($existing) {
  Write-Host 'Smart Gadgets API is already running on http://127.0.0.1:8080'
  exit 0
}

Start-Process `
  -WindowStyle Hidden `
  -FilePath 'node' `
  -ArgumentList @('src/server.js') `
  -WorkingDirectory $apiDir `
  -RedirectStandardOutput $outLog `
  -RedirectStandardError $errLog

Start-Sleep -Seconds 4

if (Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue) {
  Write-Host 'Smart Gadgets API started on http://127.0.0.1:8080'
} else {
  Write-Host 'Smart Gadgets API did not start. Check smart_gadgets_api\api-dev.err.log'
  exit 1
}
