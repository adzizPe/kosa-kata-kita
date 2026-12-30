param([switch]$Check)
$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot)
$server='ubuntu@129.226.88.24'
$stage='k3-play-'+[guid]::NewGuid().ToString('N')
New-Item -ItemType Directory -Force .work/play |Out-Null
foreach($name in 'play-key.sh','play-check.mjs'){
  [IO.File]::WriteAllText("$pwd/.work/play/$name",[IO.File]::ReadAllText("$pwd/backend/$name").Replace("`r",""))
}
if($Check){exit 0}
Write-Host '1. Siapkan sertifikat publik K3 di VPS'
Write-Host '2. Periksa akses Google Play sesudah sertifikat diunggah'
$mode=Read-Host 'Pilih 1 atau 2'
if($mode -notin '1','2'){throw 'Dibatalkan'}
$file=if($mode -eq '1'){'play-key.sh'}else{'play-check.mjs'}
$runner=if($mode -eq '1'){'bash'}else{'node'}
$hash=(Get-FileHash ".work/play/$file").Hash.ToLowerInvariant()
scp -o StrictHostKeyChecking=yes ".work/play/$file" "${server}:${stage}.$file"
if($LASTEXITCODE){throw 'Unggah skrip gagal'}
ssh -t -o StrictHostKeyChecking=yes $server "set -e; echo '$hash  ${stage}.$file' | sha256sum -c -; sudo $runner ./${stage}.$file"
if($LASTEXITCODE){throw 'Pemeriksaan di VPS belum berhasil'}
if($mode -eq '1'){
  scp -o StrictHostKeyChecking=yes "${server}:/opt/k3/k3-play-public.crt" .work/play/k3-play-public.crt
  if($LASTEXITCODE){throw 'Unduh sertifikat publik gagal'}
  $pem=[IO.File]::ReadAllText("$pwd/.work/play/k3-play-public.crt")
  if($pem -notmatch '\A-----BEGIN CERTIFICATE-----[A-Za-z0-9+/=\r\n]+-----END CERTIFICATE-----\s*\z'){throw 'Sertifikat tidak sesuai'}
  Write-Host 'Unggah hanya k3-play-public.crt di Google Cloud > K3 Play Billing > Keys > Add key > Upload existing key.'
  Start-Process explorer.exe -ArgumentList "/select,`"$pwd\.work\play\k3-play-public.crt`""
}
