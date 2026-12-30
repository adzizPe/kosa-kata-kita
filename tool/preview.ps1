param([switch]$Build, [switch]$Check)
$ErrorActionPreference='Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot)
. "$PSScriptRoot\env.ps1"
$out=Join-Path $work 'preview'
$run=Join-Path $out 'runtime'
$exe=Join-Path $run 'K3Preview.exe'
$bundle=Join-Path $run 'data\flutter_assets'
$kernel=Join-Path $bundle 'kernel_blob.bin'

function Get-K3Component($Name, $Url, $Hash) {
  $archive=Join-Path $out $Name
  if (!(Test-Path -LiteralPath $archive)) {
    Write-Host "Menyiapkan $Name di drive proyek..."
    & curl.exe -fLsS --retry 2 --max-time 300 $Url -o "$archive.part"
    if ($LASTEXITCODE) {throw "Unduhan $Name gagal. Periksa koneksi lalu coba lagi."}
    if ((Get-FileHash -LiteralPath "$archive.part").Hash -ne $Hash) { throw "Hash $Name berbeda." }
    Move-Item -LiteralPath "$archive.part" -Destination $archive
  }
  if ((Get-FileHash -LiteralPath $archive).Hash -ne $Hash) { throw "Periksa integritas $archive." }
}

$required=@($exe,$kernel,"$run\data\icudtl.dat","$run\flutter_windows.dll","$run\k3_video.dll","$run\k3_audio.dll","$bundle\assets\data\levels.json")
$missing=@($required | Where-Object {!(Test-Path -LiteralPath $_ -PathType Leaf)})
if (!$Build -and !$missing.Count) {
  $last=(Get-Item -LiteralPath $kernel).LastWriteTimeUtc
  $inputs=@(Get-Item -LiteralPath 'pubspec.yaml','pubspec.lock')
  $inputs+=Get-ChildItem -LiteralPath 'lib','assets','tool\preview' -File -Recurse
  $Build=[bool]($inputs | Where-Object LastWriteTimeUtc -gt $last | Select-Object -First 1)
}
if ($Build -or $missing.Count) {
  if (Get-Process -Name K3Preview -ErrorAction SilentlyContinue) {throw 'Tutup jendela K3 dahulu untuk memperbarui pratinjau.'}
  $drives=Get-PSDrive C,D
  $drives | Format-Table Name,@{N='GiB bebas';E={[math]::Round($_.Free/1GB,2)}}
  if (($drives | Measure-Object Free -Minimum).Minimum -lt 1GB) {throw 'Ruang tersisa kurang dari 1 GiB. Tunda kompilasi.'}
  $sdk=Split-Path (Split-Path (Get-Command flutter.bat).Source)
  $engine=(Get-Content "$sdk\bin\cache\engine.stamp" -Raw).Trim()
  if ($engine -ne 'cafcda5721a78a7884db92f13c5e89f7643d52dd') {throw 'Gunakan Flutter 3.38.10 untuk runtime Windows ini.'}
  Write-Host "Flutter dan Dart di $sdk. Cache dan TEMP di $work."
  Write-Host 'Menyiapkan pratinjau Windows. Tunggu hingga jendela permainan terbuka.'
  New-Item -ItemType Directory -Force -Path "$run\data","$out\wil" | Out-Null
  $base="https://storage.googleapis.com/flutter_infra_release/flutter/$engine"
  Get-K3Component 'engine.zip' "$base/windows-x64-debug/windows-x64-flutter.zip" '6C6FD8BF4CAB34C4C7F1A060450053686E96A362AC51850071C8D685663E156E'
  Get-K3Component 'wrapper.zip' "$base/windows-x64/flutter-cpp-client-wrapper.zip" '420E28AF1C4D0E87C639BF628846A92235E1E5A45D01EC1FB7B5D99FF8F0D453'
  Get-K3Component 'wil.zip' 'https://api.nuget.org/v3-flatcontainer/microsoft.windows.implementationlibrary/1.0.210803.1/microsoft.windows.implementationlibrary.1.0.210803.1.nupkg' 'C20FEBE1BABE8CDBBC283C03A586FC8CF782B096D147F419BD1B2ED307388848'
  & tar.exe -xf "$out\engine.zip" -C $run --exclude '*.pdb' --exclude '*.exe'
  if ($LASTEXITCODE) {throw 'Ekstraksi Flutter gagal.'}
  & tar.exe -xf "$out\wrapper.zip" -C $run
  if ($LASTEXITCODE) {throw 'Ekstraksi wrapper gagal.'}
  & tar.exe -xf "$out\wil.zip" -C "$out\wil"
  if ($LASTEXITCODE) {throw 'Ekstraksi WIL gagal.'}
  Copy-Item "$sdk\bin\cache\artifacts\engine\windows-x64\icudtl.dat" "$run\data\"
  & flutter.bat pub get --offline
  if ($LASTEXITCODE) {
    & flutter.bat pub get
    if ($LASTEXITCODE) {throw 'Dependensi Flutter belum tersedia.'}
  }
  $plugins=(Get-Content .flutter-plugins-dependencies -Raw | ConvertFrom-Json).plugins.windows
  $audio=Join-Path ($plugins | Where-Object name -eq audioplayers_windows).path windows
  $video=Join-Path ($plugins | Where-Object name -eq video_player_win).path windows
  $vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
  $vc = (Get-ChildItem "$vs\VC\Tools\MSVC" -Directory | Sort-Object Name -Descending | Select-Object -First 1).FullName
  $kit = "${env:ProgramFiles(x86)}\Windows Kits\10"
  $ver = (Get-ChildItem "$kit\Lib" -Directory | Where-Object { (Test-Path "$($_.FullName)\ucrt\x64\ucrt.lib") -and (Test-Path "$kit\bin\$($_.Name)\x64\rc.exe") } | Sort-Object Name -Descending | Select-Object -First 1).Name
  $inc = "$kit\Include\$ver"
  $env:INCLUDE = "$vc\include;$inc\ucrt;$inc\shared;$inc\um;$inc\winrt;$inc\cppwinrt"
  $env:LIB = "$vc\lib\x64;$kit\Lib\$ver\ucrt\x64;$kit\Lib\$ver\um\x64"
  $env:Path = "$vc\bin\Hostx64\x64;$kit\bin\$ver\x64;$vs\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;$env:Path"
  & cmake.exe -S tool/preview -B "$out\obj" -G Ninja "-DCMAKE_CXX_COMPILER=cl.exe" "-DCMAKE_BUILD_TYPE=Release" "-DSDK:PATH=$sdk" "-DPREVIEW:PATH=$out" "-DAUDIO:PATH=$audio" "-DVIDEO:PATH=$video"
  if ($LASTEXITCODE) {throw 'Konfigurasi CMake gagal.'}
  & cmake.exe --build "$out\obj" --config Release --parallel 2 *> "$out\native.log"
  if ($LASTEXITCODE) { Get-Content "$out\native.log" -Tail 18; throw 'Kompilasi pratinjau gagal.' }
  
  & flutter.bat build bundle --no-pub --debug --target-platform=windows-x64 --target=tool/preview/main.dart --asset-dir=.work/preview/runtime/data/flutter_assets --depfile=.work/preview/bundle.d
  if ($LASTEXITCODE) {throw 'Bundle Flutter gagal.'}
  (Get-Item -LiteralPath $kernel).LastWriteTimeUtc=[datetime]::UtcNow
}
if ($Check) {
  foreach ($path in $required) { if (!(Test-Path -LiteralPath $path)) {throw "Berkas hilang $path"} }
  $files=Get-ChildItem assets -Recurse -File
  foreach ($asset in $files) {
    $rel=$asset.FullName.Substring((Get-Location).Path.Length+1)
    $copy=Join-Path $bundle $rel
    if ((Get-FileHash -LiteralPath $asset.FullName).Hash -ne (Get-FileHash -LiteralPath $copy).Hash) {throw "Aset berbeda $rel"}
  }
  Write-Host "Pratinjau Windows siap. $($files.Count) aset cocok."
  exit 0
}
if ($env:K3_PREVIEW_EXPEDITION -eq '1') {
  if (Get-Process K3Preview -ErrorAction SilentlyContinue) {throw 'Tutup pratinjau K3 dahulu agar sesi latihan terpisah bisa dibuka.'}
  Write-Host 'Latihan sementara tanpa menyimpan. Pilih Mulai dan angka 10, lalu susun HUJAN.'
} else {
  Write-Host 'Klik Mulai, lalu angka 1. Seret huruf atau ketik LAUT dan tekan Enter.'
  Write-Host 'Buka Profil, pilih Akun, lalu Latihan lokal.'
}
$app=Start-Process -FilePath $exe -WorkingDirectory $run -WindowStyle Normal -PassThru
Start-Sleep -Milliseconds 1200
if ($app.HasExited -and $app.ExitCode -ne 0) {throw 'Pratinjau gagal dibuka. Jalankan Preview-K3.cmd -Build.'}
