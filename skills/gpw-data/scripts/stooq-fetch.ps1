# stooq-fetch.ps1 - fetch a stooq.pl page through their anti-bot proof-of-work.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File stooq-fetch.ps1 -Path '/q/?s=pkn'
# Prints raw HTML/CSV to stdout. Solves the SHA-256 challenge when the gate is up;
# passes straight through when it is not.
# NOTE: the CSV endpoint /q/d/l/ now returns "Odmowa dostępu" even after verify
# (account-gated) - use biznesradar.pl/notowania-historyczne/<TICKER> instead.
param([Parameter(Mandatory=$true)][string]$Path)

$ErrorActionPreference = 'Stop'
$ua = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36'
$url = "https://stooq.pl$Path"

$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
$resp = Invoke-WebRequest -Uri $url -WebSession $session -UserAgent $ua

if ($resp.Content -notmatch '/__verify') { $resp.Content; exit 0 }

$m = [regex]::Match($resp.Content, 'const c="([^"]+)",d=(\d+)')
if (-not $m.Success) { Write-Error "unrecognized challenge format"; exit 1 }
$c = $m.Groups[1].Value
$target = '0' * [int]$m.Groups[2].Value

$sha = [System.Security.Cryptography.SHA256]::Create()
$n = 0
while ($true) {
  $hash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("$c$n"))).Replace('-','')
  if ($hash.StartsWith($target)) { break }
  $n++
}

$body = "c=$([uri]::EscapeDataString($c))&n=$n"
Invoke-WebRequest -Uri 'https://stooq.pl/__verify' -Method POST -WebSession $session `
  -Body $body -ContentType 'application/x-www-form-urlencoded' -UserAgent $ua | Out-Null

(Invoke-WebRequest -Uri $url -WebSession $session -UserAgent $ua).Content
