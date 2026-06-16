const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/ළිප ගිනි මෙළවීම - කිරි ඉතිරවීම';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවමු! මුලින්ම මැටි මුට්ටිය ලිප උඩින් තියමු!.mp4': 'avurudu_dawn_prompt.mp3',
    'නියමයි! මැටි මුට්ටිය ලිපෙන් තිබ්බා. දැන් ලිපට දර ටික දාමු!.mp4': 'avurudu_dawn_pot_placed.mp3',
    'නියමයි! ලිපට දර ටික දැම්මා. දැන් මැටි මුට්ටියට නැවුම් කිරි ටික වත් කරමු!.mp4': 'avurudu_dawn_wood_placed.mp3',
    'වාව්! නියමයි! නැකත් වෙලාවට ලිප පත්තු කරලා කිරි උතුරවා ගත්තා! සුභ අලුත් අවුරුද්දක් වේවා!.mp4': 'avurudu_dawn_completed.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Dawn / Hearth Lighting voice conversions...");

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
