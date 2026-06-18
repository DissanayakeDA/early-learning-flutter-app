$ProgressPreference = 'SilentlyContinue'
$url = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
$zip = "d:\app\early-learning-flutter-app\scratch\ffmpeg.zip"
$destDir = "d:\app\early-learning-flutter-app\scratch"

Write-Host "Downloading FFmpeg..."
Invoke-WebRequest -Uri $url -OutFile $zip

Write-Host "Extracting..."
Expand-Archive -Path $zip -DestinationPath "$destDir\ffmpeg-extracted"

Write-Host "Copying ffmpeg.exe..."
Get-ChildItem -Path "$destDir\ffmpeg-extracted" -Filter "ffmpeg.exe" -Recurse | Copy-Item -Destination "$destDir\ffmpeg.exe"

Write-Host "Cleaning up..."
Remove-Item -Path $zip
Remove-Item -Path "$destDir\ffmpeg-extracted" -Recurse

Write-Host "FFmpeg setup complete!"
