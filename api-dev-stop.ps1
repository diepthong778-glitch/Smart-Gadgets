$connections = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue

if (!$connections) {
  Write-Host 'Smart Gadgets API is not running.'
  exit 0
}

$processIds = $connections | Select-Object -ExpandProperty OwningProcess -Unique
foreach ($processId in $processIds) {
  Stop-Process -Id $processId -Force
}

Write-Host 'Smart Gadgets API stopped.'
