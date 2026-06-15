const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/අවුරුදු උදාව - බඩු වර්ග කිරීම';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'අනේ වැරදියි! ඒ බඩුව ඒ කූඩයට ගැලපෙන්නේ නැහැ!.mp4': 'avurudu_sort_wrong.mp3',
    'අලුත් අවුරුදු උදාවේදී කිරි උතුරවන්න අවශ්‍ය දේවල් වර්ග කරමු! මුලින්ම දර කූඩයට දර ලී ටික වර්ග කරමු!.mp4': 'avurudu_sort_prompt.mp3',
    'නියමයි! අවුරුදු උදාවට අවශ්‍ය බඩු ටික ඔක්කොම ලස්සනට ලෑස්ති කරගත්තා! ඊළඟට යමු!.mp4': 'avurudu_sort_completed.mp3',
    'නියමයි! දර ලී ඔක්කොම වර්ග කළා. දැන් ගඩොල් කූඩයට ගඩොල් ටික වර්ග කරමු!.mp4': 'avurudu_sort_wood_done.mp3',
    'නියමයි! ගඩොල් ඔක්කොම වර්ග කළා. දැන් කිරි කූඩයට නැවුම් කිරි වීදුරු ටික වර්ග කරමු!.mp4': 'avurudu_sort_bricks_done.mp3',
    'නියමයි! කිරි වීදුරු ඔක්කොම වර්ග කළා. අන්තිමට ගිනිපෙට්ටිය කූඩයට වර්ග කරමු!.mp4': 'avurudu_sort_milk_done.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Hearth Sorting voice conversions...");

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
