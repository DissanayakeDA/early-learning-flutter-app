const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/. පැළයක් සිටුවීම';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'අපේ වත්ත ලස්සන කරන්න අලුත් පැළයක් හිටවමු! මුලින්ම මල් පෝච්චියක් තෝරන්න..mp4': 'avurudu_plant_prompt.mp3',
    'දැන් සිටුවන්න කැමති පැළයක් තෝරන්න..mp4': 'avurudu_plant_choose_plant.mp3',
    'වළ_හාරන්න_උදැල්ල_තෝරන්න.mp4': 'avurudu_plant_choose_tool.mp3',
    'නියමයි_ලස්සන_පැළය_සිටෙව්වා_.mp4': 'avurudu_plant_completed.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Plant / Sapling Planting voice conversions...");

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
