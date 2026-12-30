$work = Join-Path (Split-Path $PSScriptRoot) '.work'
$env:TEMP = $env:TMP = "$work\tmp"
$env:PUB_CACHE = "$work\pub"
$env:GRADLE_USER_HOME = "$work\gradle"
$env:ANDROID_USER_HOME = "$work\android"
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$env:CI = 'true'
if (Test-Path 'D:\ular-tangga\.work\gradle\caches\modules-2') {
  $env:GRADLE_RO_DEP_CACHE = 'D:\ular-tangga\.work\gradle\caches'
}
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_NDK_HOME = "$env:ANDROID_HOME\ndk\27.0.12077973"
if (Test-Path 'D:\ular-tangga\.work\flutter\bin\flutter.bat') {
  $env:PATH = "D:\ular-tangga\.work\flutter\bin;$env:PATH"
}
New-Item -ItemType Directory -Force -Path $env:TEMP,$env:PUB_CACHE,$env:GRADLE_USER_HOME,$env:ANDROID_USER_HOME | Out-Null
