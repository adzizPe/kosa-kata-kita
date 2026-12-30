param([string]$Apk="build/app/outputs/flutter-apk/app-debug.apk")
$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot)
. "$PSScriptRoot\env.ps1"
$apkPath=(Resolve-Path -LiteralPath $Apk).Path
$bt="$env:ANDROID_HOME\build-tools\35.0.1"
$manifest=& "$bt\aapt.exe" dump badging $apkPath
if($LASTEXITCODE -or $manifest[0] -notmatch "name='com.games.kosakatakita' versionCode='1' versionName='8.0.1'"){throw 'Versi APK berbeda'}
$manifest | Where-Object {$_ -match "^(package:|application-label:|launchable-activity:|sdkVersion:|targetSdkVersion:)"}
& "$bt\apksigner.bat" verify --print-certs $apkPath
if($LASTEXITCODE){throw 'Tanda tangan tidak sah'}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip=[IO.Compression.ZipFile]::OpenRead($apkPath)
try {
 $files=Get-ChildItem assets -Recurse -File
 foreach($f in $files){
  $rel=$f.FullName.Substring((Get-Location).Path.Length+1).Replace('\','/')
  $entry=$zip.GetEntry("assets/flutter_assets/$rel")
  if(!$entry){throw "Berkas hilang: $rel"}
  $stream=$entry.Open()
  try{
    if((Get-FileHash -InputStream $stream).Hash -ne (Get-FileHash -LiteralPath $f.FullName).Hash){throw $rel}
  }finally{$stream.Dispose()}
 }
 $web=$zip.Entries|Where-Object {$_.FullName -match '^assets/flutter_assets/assets/.*\.(js|html|css|cjs|mjs)$'}
 if($web){throw 'Aset web terdeteksi'}
 Write-Output "$($files.Count) aset cocok byte demi byte"
}finally{$zip.Dispose()}
Write-Output "Ukuran $((Get-Item $apkPath).Length) byte"
Write-Output "SHA-256 $((Get-FileHash $apkPath).Hash)"