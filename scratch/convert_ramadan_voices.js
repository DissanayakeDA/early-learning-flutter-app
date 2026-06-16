const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/documentation part/Ramadan & Eid al-Fitr (රාමසාන් උත්සවය)';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'ramasan මාසය ආරම්භ වෙන්නේ අඩ හඳ දැකීමෙන්. අහසේ තියෙන අඩ හඳ හොයාගමු! .mp4': 'eid_moon_prompt.mp3',
    'අනේ වැරදියි! නියැදියේ තියෙන පාටම දාන්න. .mp4': 'eid_drawing_wrong.mp3',
    'අපි කරන්න ඕනේ යහපත් ක්‍රියා තෝරමු!.mp4': 'eid_deeds_prompt.mp3',
    'අපි පල්ලිය ලස්සනට සරසමු! තරු සහ සඳ පල්ලිය උඩට ඇදලා දාන්න! .mp4': 'eid_mosque_prompt.mp3',
    'අයියෝ වැරදියි! අහසේ තියෙන අඩ saඳ soයමු.mp4': 'eid_moon_wrong.mp3',
    'අයියෝ! ඒක යහපත් ක්‍රියාවක් නෙවෙයි, නැවත බලන්න. .mp4': 'eid_deeds_wrong.mp3',
    'ආයෙත් ශබ්දය අහලා බලන්න..mp4': 'eid_listening_wrong.mp3',
    'උපවාසය අවසන් කරන්න ඉෆ්තාර් මේසයට රටඉඳි, වතුර සහ පළතුරු එකතු කරමු!.mp4': 'eid_iftar_prompt.mp3',
    'එක වගේ කාඩ් දෙක හොයමු..mp4': 'eid_memory_prompt.mp3',
    'ඔයාගේ ලන්තෑරුම ලස්සනට පාට කරමු..mp4': 'eid_drawing_prompt.mp3',
    'කාසිය පෙට්ටියට දාන්න..mp4': 'eid_charity_coin_instruction.mp3',
    'දුප්පත් අයට උදව් කරන්න අපි සදකා දෙමු! කාසි ටික පෙට්ටියට දාන්න..mp4': 'eid_charity_prompt.mp3',
    'නැවත බලමු.mp4': 'eid_memory_wrong.mp3',
    'නියමයි! ඔයා අඩ හඳ හොයාගත්තා..mp4': 'eid_moon_completed.mp3',
    'නියමයි! ඔයා ඉෆ්තාර් ආහාර මේසය සූදානම් කළා!.mp4': 'eid_iftar_completed.mp3',
    'නියමයි! ඔයා කාසි ඔක්කොම සදකා පෙට්ටියට දැම්මා..mp4': 'eid_charity_completed.mp3',
    'නියමයි! ඔයා හැම යහපත් ක්‍රියාවක්ම හඳුනාගත්තා!.mp4': 'eid_deeds_completed.mp3',
    'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.mp4': 'eid_shadow_prompt.mp3',
    'රාමසාන් ශබ්දය අහලා හරි පින්තූරය තෝරන්න. .mp4': 'eid_listening_prompt.mp3',
    'ලන්තෑරුම සම්පූර්ණයෙන්ම පාට කරන්න..mp4': 'eid_drawing_incomplete.mp3',
    'ලන්තෑරුම් එකින් එක ඔබලා ගණන් කරමු.mp4': 'eid_counting_prompt.mp3',
    'ලස්සනයි! සවිකළා! ඊළඟ එකත් දාමු! .mp4': 'eid_mosque_placed.mp3',
    'සුපිරි! ඔයා පල්ලිය ලස්සනට සැරසුවා..mp4': 'eid_mosque_completed.mp3',
    'සුපිරි! ඔයා හැම සෙවණැල්ලක්ම ගැළපුවා.mp4': 'eid_shadow_completed.mp3',
    'හරි! ඒක හරි..mp4': 'eid_listening_correct.mp3',
    'හරි!.mp4': [
        'eid_deeds_correct.mp3',
        'eid_shadow_correct.mp3',
        'eid_memory_correct.mp3'
    ],
    'හරිම දක්ෂයි! ඔයා ඔක්කොම කාඩ් ගැළපුවා..mp4': 'eid_memory_completed.mp3',
    'හරිම විශිෂ්ටයි! ඔයා සාර්ථකව ගණන් කර අවසන් කළා..mp4': 'eid_counting_completed.mp3',
    'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා .mp4': 'eid_listening_completed.mp3',
    'හොඳයි! ඊළඟ එකත් මේසයට එකතු කරමු .mp4': 'eid_iftar_correct.mp3',
    'හොඳයි! ඊළඟ කොටසත් පාට කරමු!.mp4': 'eid_drawing_correct.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Ramadan & Eid voice conversions and trimming...");

for (const [srcName, targetFiles] of Object.entries(mappings)) {
    const srcPath = path.join(srcDir, srcName);
    if (!fs.existsSync(srcPath)) {
        console.warn(`Source file not found: "${srcPath}"`);
        continue;
    }

    const targets = Array.isArray(targetFiles) ? targetFiles : [targetFiles];

    for (const targetName of targets) {
        const destPath = path.join(destDir, targetName);
        console.log(`Extracting and trimming "${srcName}" -> "${targetName}"...`);
        
        try {
            // Extracts audio to mp3 and trims leading/trailing silence below -50dB
            const cmd = `"${ffmpegPath}" -y -i "${srcPath}" -vn -af "silenceremove=start_periods=1:start_silence=0.1:start_threshold=-50dB,areverse,silenceremove=start_periods=1:start_silence=0.1:start_threshold=-50dB,areverse" -ar 44100 -ac 2 -b:a 192k "${destPath}"`;
            execSync(cmd, { stdio: 'inherit' });
            console.log(`Success: Generated ${destPath}`);
        } catch (err) {
            console.error(`Error converting "${srcName}" to "${targetName}":`, err.message);
        }
    }
}

console.log("All Ramadan & Eid voice conversions processed.");
