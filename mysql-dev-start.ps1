$mysqlBase = 'C:\Program Files\MySQL\MySQL Server 8.4'
$mysqlData = 'D:\smart gadgets\mysql-data'
$outLog = 'D:\smart gadgets\mysql-dev.out.log'
$errLog = 'D:\smart gadgets\mysql-dev.err.log'

$existing = Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue
if ($existing) {
  Write-Host 'MySQL is already running on 127.0.0.1:3306'
  exit 0
}

$fso = New-Object -ComObject Scripting.FileSystemObject
$shortBase = $fso.GetFolder($mysqlBase).ShortPath
$shortData = $fso.GetFolder($mysqlData).ShortPath

Start-Process `
  -WindowStyle Hidden `
  -FilePath "$mysqlBase\bin\mysqld.exe" `
  -ArgumentList @(
    "--basedir=$shortBase",
    "--datadir=$shortData",
    '--bind-address=127.0.0.1',
    '--port=3306'
  ) `
  -RedirectStandardOutput $outLog `
  -RedirectStandardError $errLog

Start-Sleep -Seconds 5

if (Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue) {
  Write-Host 'MySQL started on 127.0.0.1:3306'
} else {
  Write-Host 'MySQL did not start. Check mysql-dev.err.log'
  exit 1
}
