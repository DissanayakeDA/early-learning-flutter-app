const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/වැඩට පිටත්වීම';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'තාත්තා වැඩට යන්න ලෑස්ති වෙනවා! තාත්තාට දෙන්න ගුණදායී කෑම තියෙන පිඟාන තෝරන්නකෝ!.mp4': 'avurudu_work_bag_prompt.mp3',
    'අයියෝ! පැනි රස කෑම විතරක් සිරුරට ගුණදායක නැහැ. බත් සහ එළවළු තියෙන ගුණදායී කෑම පිඟාන තෝරන්න.mp4': 'avurudu_work_bag_wrong.mp3',
    'විශිෂ්ටයි! ඔයා තාත්තාට ගුණදායි කෑම තියෙන පිඟාන තෝරා දුන්නා!.mp4': 'avurudu_work_bag_correct_plate.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Work Bag voice conversions...");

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
