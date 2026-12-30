$ErrorActionPreference='Stop'
$work=Join-Path (Split-Path $PSScriptRoot) '.work/film'
$frames=Get-Content "$work/timeline.txt"
$seq=@()
for($i=0;$i -lt $frames.Count;){
  $next=$i+1
  while($next -lt $frames.Count -and $frames[$next] -eq $frames[$i]){$next++}
  $seq+="file '$($frames[$i])'"
  $seq+="option framerate 20"
  $seq+="duration "+(($next-$i)/20.0).ToString('0.00',[cultureinfo]::InvariantCulture)
  $i=$next
}
$seq+="file '$($frames[-1])'"
$seq+="option framerate 20"
$seq|Set-Content "$work/frames.txt" -Encoding ASCII
$mix=@()
$inputs=''
$index=0
foreach($delay in (Get-Content "$work/sounds.txt")){
  $mix+="[1:a]adelay=$delay|$delay,volume=0.52[a$index]"
  $inputs+="[a$index]"
  $index++
}
foreach($delay in @(1150,2250,13550,17950,19550,21150,23400)){
  $mix+="[2:a]adelay=$delay|$delay,volume=0.6[a$index]"
  $inputs+="[a$index]"
  $index++
}
$mix+=$inputs+"amix=inputs=$index"+":normalize=0,apad,alimiter=limit=0.93[a]"
ffmpeg -loglevel error -y -threads 2 -f concat -safe 0 -i "$work/frames.txt" -i assets/audio/sfx/correctnew.mp3 -i assets/audio/sfx/tap.wav -filter_complex ($mix -join ';') -map 0:v -map '[a]' -vf 'fps=20,format=yuv420p,fade=out:st=25.10:d=0.4' -t 25.5 -c:v libx264 -threads 2 -crf 16 -preset veryfast -c:a aac -b:a 160k -ar 48000 -movflags +faststart play-store/trailer-k3.mp4
if($LASTEXITCODE){throw 'Video gagal diproses'}
ffprobe -v error -show_entries stream=codec_name,width,height,duration,nb_frames -of compact play-store/trailer-k3.mp4
