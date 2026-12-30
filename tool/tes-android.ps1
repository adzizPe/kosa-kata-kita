param([switch]$Check)
$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot)
. "$PSScriptRoot\env.ps1"
$apk='build\app\outputs\flutter-apk\app-debug.apk'
if (!(Test-Path -LiteralPath $apk)) {throw 'APK belum tersedia. Ikuti petunjuk build QA di README.md.'}
$adb=(Get-Command adb.exe -ErrorAction SilentlyContinue).Source
if (!$adb -and $env:ANDROID_HOME) { $adb=Join-Path $env:ANDROID_HOME 'platform-tools\adb.exe' }
if (!$adb -or !(Test-Path -LiteralPath $adb)) {throw 'ADB belum ditemukan. Periksa Android SDK platform-tools.'}
Write-Host 'Memeriksa APK pengujian Kosa Kata Kita...'
& "$PSScriptRoot\verify.ps1" -Apk $apk
$listing=& $adb devices -l
if ($LASTEXITCODE) {throw 'ADB tidak dapat membaca daftar perangkat.'}
$targets=@(foreach ($line in $listing) {
  if ($line -match '^(\S+)\s+device(\s|$)') { $Matches[1] }
})
if (!$targets.Count) {
  Write-Host ''
  Write-Host 'Belum ada HP yang siap. Tidak ada aplikasi yang dipasang.' -ForegroundColor Yellow
  if ($listing -match '\sunauthorized\b') {Write-Host 'Buka kunci HP dan izinkan USB debugging untuk komputer ini.'}
  if ($listing -match '\soffline\b') {Write-Host 'Perangkat offline. Sambungkan kembali kabel USB.'}
  Write-Host 'Aktifkan Opsi pengembang dan USB debugging. Hubungkan HP dengan kabel data.'
  Write-Host 'Izinkan komputer ini di HP lalu buka kembali Tes-Android-K3.cmd.'
  Write-Host 'Untuk langsung bermain di komputer, klik dua kali Preview-K3.cmd.'
  exit 2
}
for ($i=0; $i -lt $targets.Count; $i++) {
  $model=& $adb -s $targets[$i] shell getprop ro.product.model
  Write-Host "[$($i+1)] $model ($($targets[$i]))"
}
if ($Check) { Write-Host 'Pemeriksaan selesai tanpa pemasangan.'; exit 0 }
$choice=1
if ($targets.Count -gt 1) {
  $number=Read-Host 'Pilih nomor HP uji'
  if (![int]::TryParse($number,[ref]$choice) -or $choice -lt 1 -or $choice -gt $targets.Count) {throw 'Pilihan tidak valid.'}
}
$serial=$targets[$choice-1]
$api=& $adb -s $serial shell getprop ro.build.version.sdk
if ($LASTEXITCODE -or [int]$api -lt 24) {throw 'Perlu HP Android 7.0 atau lebih baru.'}
$ok=Read-Host "Pasang atau perbarui APK debug K3 di $serial dan buka permainannya? [Y/T]"
if ($ok -notin @('Y','Ya')) {exit 0}
$result=& $adb -s $serial install -r $apk
$result | Write-Host
if ($LASTEXITCODE -or !($result -match '^Success')) {
  throw 'Pemasangan gagal. Periksa kapasitas dan sertifikat aplikasi lama. Skrip tidak menghapus aplikasi atau data.'
}
$opened=& $adb -s $serial shell am start -W -n 'com.games.kosakatakita/.MainActivity'
if ($LASTEXITCODE -or !($opened -match 'Status:\s*ok')) { $opened | Write-Host; throw 'APK terpasang, tetapi K3 belum terbuka.' }
Write-Host 'K3 sudah dibuka di HP. Coba Mulai lalu Level 1.'
$mirror=(Get-Command scrcpy.exe -ErrorAction SilentlyContinue).Source
if (!$mirror -and (Test-Path -LiteralPath 'D:\scrcpy-win64-v2.1.1\scrcpy.exe')) { $mirror='D:\scrcpy-win64-v2.1.1\scrcpy.exe' }
if ($mirror -and (Read-Host 'Tampilkan dan kendalikan layar HP di komputer dengan scrcpy? [Y/T]') -in @('Y','Ya')) {
  $env:ADB=$adb
  & $mirror --serial $serial --window-title 'K3 - Android' --max-size 1280
  if ($LASTEXITCODE) {throw 'Pencerminan berhenti. K3 tetap dapat dimainkan di HP.'}
}
