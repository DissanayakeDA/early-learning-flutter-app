path = r"d:\app\early-learning-flutter-app\lib\features\themes\presentation\screens\games\avurudu_prep_game.dart"
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

idx1 = -1
for i, line in enumerate(lines):
    if "_paintStep == 1" in line and "if (" in line and "{" in line:
        idx1 = i
        break

idx1_audio = -1
for i in range(idx1, len(lines)):
    if "avurudu_prep_roof_painted.mp3" in lines[i]:
        idx1_audio = i
        break

print(f"Index 1 found: {idx1_audio}")
lines[idx1_audio] = lines[idx1_audio].replace("avurudu_prep_roof_painted.mp3", "avurudu_prep_walls_painted.mp3")

idx2 = -1
for i, line in enumerate(lines):
    if "_paintStep == 2" in line and "else if (" in line and "{" in line:
        idx2 = i
        break

idx2_audio = -1
for i in range(idx2, len(lines)):
    if "avurudu_prep_walls_painted.mp3" in lines[i]:
        idx2_audio = i
        break

print(f"Index 2 found: {idx2_audio}")
lines[idx2_audio] = lines[idx2_audio].replace("avurudu_prep_walls_painted.mp3", "avurudu_prep_door_painted.mp3")

idx3 = -1
for i, line in enumerate(lines):
    if "_paintStep == 3" in line and "else if (" in line and "{" in line:
        idx3 = i
        break

idx3_oncomplete = -1
for i in range(idx3, len(lines)):
    if "onComplete = () async {" in lines[i]:
        idx3_oncomplete = i
        break

idx3_oncomplete_end = -1
for i in range(idx3_oncomplete, len(lines)):
    if "};" in lines[i]:
        idx3_oncomplete_end = i
        break

print(f"Index 3 onComplete: {idx3_oncomplete} to {idx3_oncomplete_end}")

old_lines = lines[idx3_oncomplete:idx3_oncomplete_end + 1]
print("Old block:\n", "".join(old_lines))

indent = old_lines[0][:len(old_lines[0]) - len(old_lines[0].lstrip())]

new_block = [
    indent + "onComplete = () {\n",
    indent + "  setState(() {\n",
    indent + "    _doorColor =\n",
    indent + "        _darkOrangePaint;\n",
    indent + "    _doorPainted = true;\n",
    indent + "    _paintStep = 4;\n",
    indent + "    _selectedColor = null;\n",
    indent + "  });\n",
    indent + "  _playAudio(\n",
    indent + "      'audio/themes/avurudu_prep_window_prompt.mp3');\n",
    indent + "};\n"
]

lines[idx3_oncomplete:idx3_oncomplete_end + 1] = new_block

with open(path, "w", encoding="utf-8") as f:
    f.writelines(lines)
print("SUCCESS")
