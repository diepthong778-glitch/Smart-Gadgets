$mysqlBase = 'C:\Program Files\MySQL\MySQL Server 8.4'

& "$mysqlBase\bin\mysqladmin.exe" `
  --host=127.0.0.1 `
  --port=3306 `
  --user=root `
  --password=Root@123456 `
  shutdown

if ($LASTEXITCODE -eq 0) {
  Write-Host 'MySQL stopped.'
} else {
  Write-Host 'MySQL stop command failed. It may already be stopped.'
  exit $LASTEXITCODE
}
