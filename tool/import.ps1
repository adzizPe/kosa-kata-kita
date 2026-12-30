param([string]$Source='D:\situsmedia_marendal',[string]$Backend='D:\marendal-merchant\server')
$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot)
. "$PSScriptRoot\env.ps1"
$frontend="$Source\hiburan\games\k3\k3-engine.js"
$engine="$Backend\k3-engine.cjs"
$hash=(Get-FileHash $engine).Hash.ToLower()
if ((Get-FileHash $frontend).Hash.ToLower() -ne $hash) {throw 'Engine berbeda'}
New-Item -ItemType Directory -Force assets/data,assets/images,assets/video/menu,assets/video/victory,assets/audio/sfx,assets/audio/bgm,test/fixtures | Out-Null
# Evaluasi engine referensi hanya saat impor pengembangan.
node -e "const fs=require('fs'),e=require(process.argv[1]);fs.writeFileSync('assets/data/levels.json', JSON.stringify(e.levels.map(l=>l.words))); fs.writeFileSync('test/fixtures/engine.json',JSON.stringify(e.levels.map(l=>{let s=e.initial();s.unlocked=l.id;s.hints=100;let h=[];while(!s.completed.length){let r=e.hint(s,l.id);if(!r)throw Error(l.id);h.push([r.key,[...s.runs[l.id].found]])}return {...l,hints:h}})))" $engine
if($LASTEXITCODE){throw 'Gagal membaca level'}
@{version=1;sha256=$hash;revision=(git -C "$Source" rev-parse HEAD)} | ConvertTo-Json | Set-Content assets/data/content_version.json -Encoding ascii
$ui="games/k3/ui"
$items=@{}
$items["$ui/LINE Rangers - All Menu Theme.mp3"]='audio/bgm/menu.mp3'
foreach($id in 'menu','splash','panel-pengaturan','panel-koleksi','panel-profil','pprofil','spin-wheel-revisi','toko-revisi','langgananmahkota','paket-mahkota','selamat-level-k3-poster','01-kunci-jawaban','02-keluar-level','03-bebas-iklan','04-lima-roket','05-diamond-kuning','06-kata-kunci','07-profil-anime-chibi'){
 $items["$ui/$id.webp"]="images/$id.webp"
}
$items['UIGAME (4).jpeg']='images/lock.jpeg'
$items['UIGAME (3).jpeg']='images/bulb.jpeg'
$items['k3mainmenu_1080x2400_60fps.mp4']='video/menu/k3mainmenu_1080x2400_60fps.mp4'
$items["$ui/selamat-level-k3.mp4"]='video/victory/selamat-level-k3.mp4'
foreach($src in $items.Keys){
 $dest="assets/"+$items[$src]
 Copy-Item -LiteralPath "$Source/assets/$src" -Destination $dest
 if((Get-FileHash $dest).Hash -ne (Get-FileHash "$Source/assets/$src").Hash){throw $dest}
}
$items | ConvertTo-Json | Set-Content tool/assets.json -Encoding ascii
