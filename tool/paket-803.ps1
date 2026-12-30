$ErrorActionPreference='Stop'
. "$PSScriptRoot/env.ps1"
$bundle='build/app/outputs/bundle/release/app-release.aab'
$tool='.work/tmp/bundletool.jar'
if(!(Test-Path $tool)){throw 'Sediakan bundletool-all resmi di .work/tmp/bundletool.jar'}
java -jar $tool validate --bundle=$bundle > .work/update-validation.log
if($LASTEXITCODE){throw 'Struktur AAB tidak valid'}
[xml]$manifest=java -jar $tool dump manifest --bundle=$bundle | Out-String
$m=$manifest.manifest
if($m.package -ne 'com.games.k3' -or $m.versionCode -ne '3' -or $m.versionName -ne '8.0.3'){throw 'Versi berbeda'}
jarsigner "-J-Duser.language=en" -verify $bundle > .work/k3-update-signature.log
if($LASTEXITCODE -or !(Select-String -Path .work/k3-update-signature.log -Pattern 'jar verified' -Quiet)){throw 'Tanda tangan tidak valid'}
$fingerprint='D0:2B:F4:14:1D:49:2E:AD:3C:B8:65:B1:E1:DC:35:B1:BE:3C:42:71:A9:BA:73:C5:28:7B:5A:93:F5:D6:BC:4A'
$sign=keytool -printcert -jarfile $bundle|Out-String
if(!$sign.Contains($fingerprint)){throw 'Kunci unggah berbeda'}
$dest='play-store/rilis/K3-8.0.3-3.aab'
Copy-Item -LiteralPath $bundle -Destination $dest -Force
$hash=(Get-FileHash $dest).Hash
$size=(Get-Item $dest).Length
@"
Kosa Kata Kita (K3) · Azurium Digital Studio
com.games.k3 · 8.0.3 (3) · minSdk 24 · targetSdk 36
AAB Android untuk pengujian · $size byte
SHA-256 AAB
$hash
SHA-256 sertifikat unggah
$fingerprint
Pemeriksaan lokal
bundletool validate dan jarsigner berhasil. Sertifikat unggah bertanda tangan sendiri. Versi ini menambahkan pemeriksaan pembaruan Google Play dan pop-up wajib di K3.
AAB ini belum diunggah atau diuji di Play. Uji pembaruan melalui Play dengan akun penguji dan versi yang lebih tinggi. Akun server dan transaksi uang nyata belum aktif.
"@|Set-Content play-store/rilis/verifikasi.txt -Encoding UTF8
$files=Get-ChildItem play-store -Recurse -File|Where-Object {$_.Extension -ne '.aab' -or $_.Name -eq 'K3-8.0.3-3.aab'}
if($files|Where-Object {$_.Extension -notin '.md','.png','.txt','.aab','.pem','.html','.csv','.mp4'}){throw 'Berkas tidak dikenal'}
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$dir=(Resolve-Path play-store).Path
$zip=[IO.Compression.ZipFile]::Open("$pwd/K3-Play-8.0.3-3.zip",[IO.Compression.ZipArchiveMode]::Create)
try{
foreach($f in $files){
 $item=$f.FullName.Substring($dir.Length+1).Replace('\','/')
 [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$f.FullName,$item,[IO.Compression.CompressionLevel]::NoCompression)
}
}finally{$zip.Dispose()}
Write-Output "$hash $size"
