import urllib.request
import zipfile
import io
import os

url = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
print("Downloading FFmpeg release essentials zip...")
req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
with urllib.request.urlopen(req) as response:
    zip_data = response.read()

print("Searching for ffmpeg.exe in zip...")
with zipfile.ZipFile(io.BytesIO(zip_data)) as z:
    for name in z.namelist():
        if name.endswith("ffmpeg.exe"):
            print(f"Found: {name}")
            with z.open(name) as source, open("ffmpeg.exe", "wb") as target:
                target.write(source.read())
            print("ffmpeg.exe written successfully to current directory!")
            break
else:
    print("ffmpeg.exe not found in the downloaded zip archive.")
