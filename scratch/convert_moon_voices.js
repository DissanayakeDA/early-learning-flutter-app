const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/. අලුත් හඳ බලමු';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'අහසේ තියෙන අලුත් හඳයි තරුයි වලාකුළුයි හොයාගන්න! මුලින්ම තාරකාව තෝරන්නකෝ!.mp4': 'avurudu_moon_prompt.mp3',
    'අයියෝ! ඒක අහසේ නැහැ. නැවත උත්සාහ කරමු..mp4': 'avurudu_moon_wrong.mp3',
    'නියමයි! දැන් අහසේ තියෙන හඳ තෝරන්නකෝ!.mp4': 'avurudu_moon_choose_moon.mp3',
    'ඉතා හොඳයි! අවසාන වශයෙන් අහසේ තියෙන වලාකුළ තෝරන්නකෝ!.mp4': 'avurudu_moon_choose_clouds.mp3',
    'ජය! අහසේ ඔක්කොම දේවල් හොයා ගත්තා! නව වසරේ ශුභ ආරම්භය සිහිකිරීම සඳහා සඳ නැරඹීම සිදු කරනවා. දැන් ඊළඟ චාරිත්‍රයට යමු!.mp4': 'avurudu_moon_completed.mp3',
    'මුලින්ම තාරකාව හොයමු!.mp4': 'avurudu_moon_next_star.mp3',
    'ඊළඟට හඳ හොයමු! - Trim.mp4': 'avurudu_moon_next_moon.mp3',
    'ඊළඟට වලාකුළ හොයමු!.mp4': 'avurudu_moon_next_cloud.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting New Moon voice conversions...");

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
