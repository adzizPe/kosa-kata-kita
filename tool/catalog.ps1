param([string]$Source='D:\situsmedia_marendal',[string]$Backend='D:\marendal-merchant\server',[switch]$AssetsOnly)
$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot)
. "$PSScriptRoot\env.ps1"
$origin=@{}
(Get-Content -Raw 'tool/assets.json' | ConvertFrom-Json).PSObject.Properties | ForEach-Object {$origin[$_.Value]=$_.Name}
$base=(Resolve-Path assets).Path
$manifest=Get-Content pubspec.yaml -Raw
$lines=@('# Katalog aset aktif','','Kolom asal dan tujuan relatif ke assets di Marendal dan K3. Semua grafis dan video dipakai untuk pengembangan privat sesuai instruksi pemilik proyek. Status izin distribusi publik menunggu konfirmasi studio. SFX WAV mengikuti parameter oscillator dari k3.js. MP3 kata benar disediakan studio. Level 1-30 mengikuti engine awal, sisanya dihasilkan oleh tool/levels.dart.','','| Fungsi | Asal | Tujuan | Byte | Dimensi atau durasi | SHA-256 |','|---|---|---|---:|---|---|')
foreach($file in (Get-ChildItem assets -Recurse -File)){
 $dest=$file.FullName.Substring($base.Length+1).Replace('\','/')
 $path=$file.FullName
 $parent=$dest.Substring(0,$dest.LastIndexOf('/')+1)
 if(!$manifest.Contains("assets/$parent")){throw "pubspec: $parent"}
 $src=$origin[$dest]
 $hash=(Get-FileHash $path).Hash.ToLower()
 $desc=$file.BaseName
 $dim='data'
 if($src){
 if($origin.Keys -cnotcontains $dest){throw "Kapitalisasi: $dest"}
 if((Get-FileHash -LiteralPath "$Source/assets/$src").Hash.ToLower() -ne $hash){throw "Hash: $dest"}
 if($file.Extension -eq '.mp3'){
 $dim=(ffprobe -v error -show_entries stream=duration,sample_rate -of csv=p=0 $path)+' Hz, s'
 $desc='Musik menu dan permainan'
 }else{
 $dim=ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x $path
 if($dest.EndsWith('.mp4')){$dim+=' / '+(ffprobe -v error -show_entries stream=r_frame_rate,duration -of csv=p=0 $path)}
 }
 }elseif($dest -cmatch '^expedition/(samudra|paus|pari|penyu)\.png$'){
 $dim=ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x $path
 $src='Imagegen, docs/konsep/ilustrasi.md'
 }elseif($dest -ceq 'audio/sfx/correctnew.mp3'){
 $dim=(ffprobe -v error -show_entries stream=duration,sample_rate -of csv=p=0 $path)+' Hz, s'
 $src='MP3 dari studio, efek kata benar'
 }elseif($file.Extension -eq '.wav'){
 $dim=(ffprobe -v error -show_entries stream=duration -of csv=p=0 $path)+' s'
 $src='k3.js sound() via tool/sfx.dart'
 }elseif($file.Extension -eq '.json'){$src='k3-engine.cjs dan tool/levels.dart'}
 else{throw "Aset tanpa asal: $dest"}
 $lines+="| $desc | $src | $dest | $($file.Length) | $dim | $hash |"
}
foreach($target in $origin.Keys){if(!(Test-Path -LiteralPath "assets/$target")){throw $target}}
$lines+=@('','## Perawatan','','- menu menyediakan poster serta ikon saldo, pengaturan, Profil dan roda hadiah. lock menyediakan gembok peta. bulb menyediakan lampu dan tombol acak. paket-mahkota menyediakan tombol kembali. panel-koleksi menyediakan Roket. Empat ilustrasi Ekspedisi Kata ada di assets/expedition. langgananmahkota menyediakan panel. pprofil untuk avatar, Chibi memakai potongan panel 07. Seluruh wilayah interaktif ada di lib/features. Hindari perubahan rasio tanpa mengukur ulang titik sentuh dan menguji screenshot.','- Video H.264 disalin byte demi byte. Pertahankan nama dan rasio, periksa metadata serta poster, lalu jalankan ulang tool/catalog.ps1. Tidak ada audio pada kedua video.','- Untuk ikon, potong persegi 604 x 604 dari menu.webp pada (58,180), ekspor k3_mark.png 432 px dan launcher 48/72/96/144/192 px ke res. Periksa mask adaptif.','- Gunakan dart tool/sfx.dart untuk memperbarui tiga WAV. Tap mencakup sentuhan, huruf dan putaran. Correct mencakup hadiah. Kata benar memakai correctnew.mp3 dari studio melalui pemutar terpisah. Musik menu 36 persen, permainan 8 persen dan efek 100 persen.','- LINE Rangers - All Menu Theme.mp3 disertakan atas konfirmasi pengguna tentang izin distribusi K3 pada 30 Desember 2026. Simpan bukti lisensi dan persyaratan atribusi di arsip studio. Untuk menggantinya gunakan MP3 berizin di audio/bgm/menu.mp3 dan perbarui sumber di tool/import.ps1 dan tool/assets.json.','- Untuk penggantian, perbarui juga tool/assets.json atau daftar impor. Periksa ulang izin dan atribusi sebelum distribusi.')
$lines | Set-Content docs/assets.md -Encoding utf8
if ($AssetsOnly) {return}
$files=@(Get-ChildItem "$Source\docs\k3-integration.md","$Source\hiburan\games\k3\*","$Source\deploy\optimized-assets.txt","$Source\scripts\*k3*.cjs","$Source\marendal_flutter_app\lib\k3*.dart","$Source\marendal_flutter_app\test\k3*.dart","$Backend\k3*","$Backend\index.mjs","$Backend\mpay.mjs","$Backend\mpay-core.mjs","$Backend\db.mjs","$Backend\dracin.mjs","$Backend\config.mjs","$Source\assets\UIGAME*","$Source\assets\games\k3\ui\*","$Source\assets\k3mainmenu*" -File)
$files | ForEach-Object {
 $relative=$_.FullName.Replace("$Source\",'web\').Replace("$Backend\",'server\')
 [PSCustomObject]@{path=$relative;bytes=$_.Length;sha256=(Get-FileHash -LiteralPath $_.FullName).Hash.ToLower()}
} | Export-Csv docs/source-audit.csv -NoTypeInformation -Encoding UTF8
Write-Output "$($files.Count) berkas sumber diperiksa"
