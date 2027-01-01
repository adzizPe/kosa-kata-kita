param([switch]$Check)
$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot)
$root=(Get-Location).Path
$target='ubuntu@129.226.88.24'
$folder='k3-stage-'+[guid]::NewGuid().ToString('N')
$archive=Join-Path $root '.work/k3-806.tar.gz'
New-Item -ItemType Directory -Force .work | Out-Null
node --test backend/*.test.mjs
if($LASTEXITCODE){throw 'Tes lokal gagal.'}
tar -czf $archive -C "$root/backend" upgrade.sh check-device.mjs server.mjs billing.mjs play-check.mjs api.mjs game.mjs boards.json package.json package-lock.json -C "$root/play-store" kebijakan-privasi.html -C "$root/assets/data" levels.json content_version.json
if($LASTEXITCODE){throw 'Gagal membuat paket.'}
$files=tar -tzf $archive
if(($files -join ',') -ne 'upgrade.sh,check-device.mjs,server.mjs,billing.mjs,play-check.mjs,api.mjs,game.mjs,boards.json,package.json,package-lock.json,kebijakan-privasi.html,levels.json,content_version.json'){throw 'Isi paket tidak sesuai'}
$hash=(Get-FileHash $archive).Hash.ToLowerInvariant()
Write-Host "Paket K3 siap. SHA256 $hash"
if($Check){exit 0}
Write-Host "Tujuan $target. Masukkan sandi hanya di prompt SSH dan sudo. Jangan kirim sandi ke chat."
scp -o StrictHostKeyChecking=yes $archive "${target}:$folder.tar.gz"
if($LASTEXITCODE){throw 'Unggah gagal. Gunakan terminal VPS sesuai backend/README.md.'}
$remote="set -e; umask 077; mkdir $folder; cd $folder; echo '$hash  ../$folder.tar.gz' | sha256sum -c -; tar -xzf ../$folder.tar.gz; npm ci --omit=dev --ignore-scripts --no-audit --no-fund; node check-device.mjs; sudo bash ./upgrade.sh; cd ..; rm -rf -- $folder $folder.tar.gz"
ssh -t -o StrictHostKeyChecking=yes $target $remote
if($LASTEXITCODE){throw 'Periksa keluaran pemasang di terminal.'}
$result=Invoke-RestMethod -Uri 'https://k3.azuriumstore.web.id/health' -TimeoutSec 12
if($result.service -ne 'k3' -or $result.status -ne 'ok' -or $result.levels -ne 500 -or !$result.accounts -or !$result.billing -or !$result.deviceWallet -or $result.release -ne 806){throw 'Respons HTTPS belum cocok.'}
Write-Host "Server K3 8.0.6 online. SSV = $($result.ads). Uji melalui Google Play."
