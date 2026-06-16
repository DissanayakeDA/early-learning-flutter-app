const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/වැඩ ඇල්ලීම සහ ආහාර අනුභවය  වැඩ ඇල්ලීම සහ ආහාර අනුභවය';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'අයියෝ! ඒකට ගැලපෙන්නේ නැහැ. නැවත උත්සාහ කරන්න!.mp4': 'avurudu_work_wrong.mp3',
    'පුදුමයි! ඔක්කොම හරි! වැඩ ඇල්ලීම, ගනුදෙනු කිරීම සහ ආහාර ගැනීම චාරිත්‍ර ඔයා සාර්ථකව ගැලපුවා!.mp4': 'avurudu_work_completed.mp3',
    'අවුරුද්දේ වැඩ අල්ලලා, එකට එකතු වෙලා කෑම කමු! වම් පැත්තේ තියෙන චාරිත්‍ර අයිතම දකුණු පැත්තේ ගැලපෙන රූපයට යා කරන්න!.mp4': 'avurudu_work_prompt.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Work/Table voice conversions...");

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
