const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/පන්සල් යමු';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'අයියෝ වැරදියි! පහන් කීයක් තියෙනවද කියලා ආයෙත් බලමු!.mp4': 'avurudu_temple_wrong.mp3',
    'එකයි.. දෙකයි.. තුනයි! සාධු! සාධු! ලස්සනයි! - Trim.mp4': 'avurudu_temple_completed.mp3',
    'පන්සල් යන්න ලස්සන මල් වට්ටියක් ලෑස්ති කරලා, පහන් පත්තු කරමු! මේසය උඩ පහන් කීයක් තියෙනවද කියලා ගණන් කරලා, නිවැරදි අංකය තෝරන්න!.mp4': 'avurudu_temple_prompt.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Temple voice conversions...");

for (const [srcName, destName] of Object.entries(mappings)) {
    const srcPath = path.join(srcDir, srcName);
    const destPath = path.join(destDir, destName);
    
    if (fs.existsSync(srcPath)) {
        console.log(`Converting "${srcName}" to "${destName}"...`);
        try {
            const cmd = `"${ffmpegPath}" -y -i "${srcPath}" -vn -ar 44100 -ac 2 -b:a 192k "${destPath}"`;
            execSync(cmd, { stdio: 'inherit' });
            console.log(`Success: Converted to ${destPath}`);
        } catch (err) {
            console.error(`Error converting "${srcName}":`, err.message);
        }
    } else {
        console.warn(`Source file not found: "${srcPath}"`);
    }
}

console.log("All conversions processed.");
