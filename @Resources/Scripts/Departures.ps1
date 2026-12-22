param([string]$ConfigPath,[string]$FallbackPath,[string]$ExamplePath)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$root = Join-Path $env:LOCALAPPDATA 'AnlexDesktop'
try {
  if (!(Test-Path -LiteralPath $ConfigPath)) { $ConfigPath = if(Test-Path -LiteralPath $FallbackPath){$FallbackPath}else{$ExamplePath} }
  $cfg = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $token = [Environment]::GetEnvironmentVariable('GOLEMIO_API_TOKEN','User')
  if (-not $token) { throw 'Chybi API token GOLEMIO_API_TOKEN.' }
  $stops = @($cfg.stops | Where-Object { $_ })
  if ($stops.Count -eq 0) { throw 'Chybi zastavka.' }
  $cacheDir = Join-Path $root 'Cache'
  New-Item -ItemType Directory -Force -Path $cacheDir | Out-Null
  $key = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($stops -join '|'))).Replace('/','_').Replace('+','-').TrimEnd('=')
  $cache = Join-Path $cacheDir ($key + '.json')
  $stale = $false
  $fresh = (Test-Path $cache) -and ((Get-Date) - (Get-Item $cache).LastWriteTime).TotalSeconds -lt 25
  if ($fresh) { $data = Get-Content $cache -Raw -Encoding UTF8 | ConvertFrom-Json }
  else {
    $query = ($stops | ForEach-Object { 'names=' + [uri]::EscapeDataString($_) }) -join '&'
    $url = 'https://api.golemio.cz/v2/pid/departureboards?' + $query + '&minutesBefore=0&minutesAfter=120&limit=100&total=100'
    try {
    $data = Invoke-RestMethod -Uri $url -Headers @{'x-access-token'=$token} -TimeoutSec 12
    $data | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $cache -Encoding UTF8
    } catch { if (!(Test-Path $cache)) { throw }; $data = Get-Content $cache -Raw -Encoding UTF8 | ConvertFrom-Json; $stale = $true }
  }
  $rows = foreach ($d in @($data.departures)) {
    $scheduled = $d.departure_timestamp.scheduled
    if (-not $scheduled) { $scheduled = $d.departure.timestamp.scheduled }
    $predicted = $d.departure_timestamp.predicted
    if (-not $predicted) { $predicted = $d.departure.timestamp.predicted }
    $stamp = if ($predicted) { $predicted } else { $scheduled }
    if (-not $stamp) { continue }
    $when = [DateTimeOffset]::Parse([string]$stamp).ToLocalTime()
    $min = [math]::Ceiling(($when - [DateTimeOffset]::Now).TotalMinutes)
    if ($when -lt [DateTimeOffset]::Now) { continue }
    [pscustomobject]@{when=$when;scheduled=$(if ($scheduled) {[DateTimeOffset]::Parse([string]$scheduled).ToLocalTime().ToString('HH:mm')} else {'--:--'});line=$d.route.short_name;head=$d.trip.headsign;platform=$(if ($d.stop.platform_code) {$d.stop.platform_code} else {$d.stop.platform});minutes=$min;live=[bool]$predicted;delay=$d.delay.minutes;type=$d.route.type;vehicle=$(if($d.trip.vehicle_registration_number){$d.trip.vehicle_registration_number}elseif($d.vehicle.registration_number){$d.vehicle.registration_number}elseif($d.trip.vehicle_id){$d.trip.vehicle_id}else{""});vehicleType=$(if($d.trip.vehicle_type){$d.trip.vehicle_type}else{$d.vehicle.type});stopName=$d.stop.name}
  }
  $rows = @($rows | Sort-Object when | Select-Object -First 100)
  function Clean($v) { ([string]$v) -replace '[\r\n\t]', ' ' }
  Write-Output ((@('HEADER',(Clean ($stops -join ' / ')),(Get-Item $cache).LastWriteTime.ToString('HH:mm:ss'),(Clean ($cfg.platforms -join ', ')),([int]$stale)) -join [char]9))
  foreach ($r in $rows) {
    $delay = if ($null -ne $r.delay -and $r.delay -gt 0) { '+' + $r.delay } else { '' }
    Write-Output ((@('ROW',(Clean $r.line),(Clean $r.head),(Clean $r.platform),$r.scheduled,$r.minutes,([int]$r.live),$delay,$r.type,$r.when.ToUnixTimeSeconds(),(Clean $r.vehicle),"",(Clean $r.stopName)) -join [char]9))
  }
} catch { Write-Output 'ERROR' }
