const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/වැඩිහිටියන්ට බුලත් දීම';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'ආච්චිට බුලත් දුන්නා! හරිම ලස්සනයි! දැන් බුලත් අත සීයාට දීලා වඳින්න!.mp4': 'avurudu_elders_grandma_given.mp3',
    'දැන් පාට කළ බුලත් අත මුලින්ම ආච්චිට දීලා වඳින්න!.mp4': 'avurudu_elders_give_grandma.mp3',
    'නැහැ, මුලින්ම ආච්චිට බුලත් දීලා වඳින්න!.mp4': 'avurudu_elders_wrong_grandma.mp3',
    'වැඩිහිටියන්ට බුලත් දීලා ආශිර්වාද ලබා ගමු! මුලින්ම බුලත් අත ලස්සනට පාට කරමු!.mp4': 'avurudu_elders_prompt.mp3',
    'සීයාටත් බුලත් දුන්නා! සුබ අලුත් අවුරුද්දක් වේවා! බුදු සරණයි!.mp4': 'avurudu_elders_completed.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Elders voice conversions...");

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
