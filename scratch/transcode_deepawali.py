import subprocess
import os
from pathlib import Path

# Paths
FFMPEG_PATH = r"D:\app\early-learning-flutter-app\scratch\ffmpeg.exe"
DIR_NEW_VOX_1 = r"D:\app\documentation part\tamil voice\new vox (1)\new vox"
DEST_DIR = r"D:\app\early-learning-flutter-app\assets\audio\themes\tamil"

# Create destination folder if not exists
os.makedirs(DEST_DIR, exist_ok=True)

# Build file list
wav_files = {}

def scan_dir(directory):
    for f in os.listdir(directory):
        if f.lower().endswith('.wav'):
            # clean name for comparison
            clean = f.lower().replace("v__", "").replace(".wav", "").strip()
            wav_files[clean] = os.path.join(directory, f)

scan_dir(DIR_NEW_VOX_1)

print(f"Scanned total WAV files: {len(wav_files)}")

# Mappings of d01_2 to d29 files to their correct Deepawali filenames
mappings = {
    "d01_2": "deepawali_listening_wrong.mp3",
    "d02": "deepawali_memory_prompt.mp3",
    "d03": "deepawali_decorate_diya_prompt.mp3",
    "d05": "deepawali_greeting_card_completed.mp3",
    "d05_2": "deepawali_size_prompt.mp3",
    "d06": "deepawali_sweet_tray_prompt.mp3",
    "d07": "deepawali_finding_diya_prompt.mp3",
    "d08": "deepawali_listening_prompt.mp3",
    "d09": "deepawali_greeting_card_prompt.mp3",
    "d10": "deepawali_sweet_tray_completed.mp3",
    "d11": "deepawali_sorting_diya_completed.mp3",
    "d12": "deepawali_rangoli_color_completed.mp3",
    "d13": "deepawali_counting_diya_prompt.mp3",
    "d14": "deepawali_sorting_diya_prompt.mp3",
    "d15": "deepawali_shadow_prompt.mp3",
    "d16": "deepawali_counting_flower_prompt.mp3",
    "d17": "deepawali_drawing_rangoli_prompt.mp3",
    "d18": "deepawali_rangoli_color_prompt.mp3",
    "d19": "deepawali_drawing_rangoli_completed.mp3",
    "d20": "deepawali_completed.mp3",
    "d21": "deepawali_size_completed.mp3",
    "d22": "vesak_completed.mp3",
    "d23": "deepawali_shadow_completed.mp3",
    "d24": "deepawali_listening_correct.mp3",
    "d25": "deepawali_counting_diya_completed.mp3",
    "d26": "deepawali_counting_flower_completed.mp3",
    "d27": "deepawali_memory_completed.mp3",
    "d28": "deepawali_listening_completed.mp3",
    "d29": "deepawali_pattern_prompt.mp3"
}

print(f"Total mappings configured: {len(mappings)}")

success_count = 0
error_count = 0

for clean_key, target_name in mappings.items():
    if clean_key not in wav_files:
        print(f"⚠ Missing source file for: {clean_key} -> {target_name}")
        continue
    
    src_path = wav_files[clean_key]
    dest_path = os.path.join(DEST_DIR, target_name)
    
    print(f"Processing: {clean_key} -> {target_name}")
    
    # ffmpeg command to transcode to mp3 and trim trailing silence
    cmd = [
        FFMPEG_PATH,
        "-y",
        "-i", src_path,
        "-vn",
        "-af", "silenceremove=stop_periods=1:stop_threshold=-50dB:stop_duration=2",
        "-ar", "44100",
        "-ac", "2",
        "-b:a", "192k",
        dest_path
    ]
    
    try:
        subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        success_count += 1
    except subprocess.CalledProcessError as e:
        print(f"✗ Error processing {clean_key}: {e.stderr.decode()}")
        error_count += 1

print(f"\nTranscoding complete: {success_count} succeeded, {error_count} failed.")
