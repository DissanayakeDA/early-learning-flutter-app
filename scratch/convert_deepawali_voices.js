const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/documentation part/1. 🪔 දීපාවලි තීම් එක (Deepawali Theme)';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

const mappings = {
    'අයියෝ, ඒක නෙවෙයි. ආයෙත් ශබ්දය අහලා බලන්න..mp4': 'deepawali_listening_wrong.mp3',
    'එක වගේ කාඩ් දෙක හොයමු..mp4': 'deepawali_memory_prompt.mp3',
    'ඔයාගේ පහන ලස්සනට සරසමු..mp4': 'deepawali_decorate_diya_prompt.mp3',
    'ගොඩක් හොඳයි! යාළුවන්ට උදව් කරන එක හරිම වටිනවා..mp4': 'deepawali_greeting_card_completed.mp3',
    'දීපාවලි පහන් කුඩාම එකේ සිට විශාලම එක දක්වා පිළිවෙළට තබන්න!.mp4': 'deepawali_size_prompt.mp3',
    'දීපාවලි මේසයට ලඩ්ඩු සහ රසකැවිලි එකතු කරලා තැටිය සම්පූර්ණ කරමු.mp4': 'deepawali_sweet_tray_prompt.mp3',
    'දීපාවලි රාත්‍රියේ හැංගිලා තියෙන පහන් 5ක් soya ගන්න..mp4': 'deepawali_finding_diya_prompt.mp3',
    'දීපාවලි ශබ්දය අහලා හරි පින්තූරය ..mp4': 'deepawali_listening_prompt.mp3',
    'දීපාවලි සුබපැතුම් පත යාළුවාගේ අතට දෙමු.mp4': 'deepawali_greeting_card_prompt.mp3',
    'නියමයි! ඔයා දීපාවලි රසකැවිලි තැටිය සාර්ථකව සූදානම් කළා.mp4': 'deepawali_sweet_tray_completed.mp3',
    'නියමයි! ඔයා පහන් සරසන්න ඕනේ දේවල් විතරක් තෝරලා තැටියට දැම්මා.mp4': 'deepawali_sorting_diya_completed.mp3',
    'නියමයි! ඔයා රංගෝලි රටාව සාර්ථකව පාට කළා..mp4': 'deepawali_rangoli_color_completed.mp3',
    'පහන් එකින් එක ගණන් කරමු..mp4': 'deepawali_counting_diya_prompt.mp3',
    'පහන් ලස්සනට සරසන්න ඕනේ දේවල් විතරක් ma තෝරලා තැටියට දාමු!.mp4': 'deepawali_sorting_diya_prompt.mp3',
    'පින්තූරයට ගැළපෙන සෙවණැල්ල තෝරන්න.mp4': 'deepawali_shadow_prompt.mp3',
    'මල් එකින් එක ගණන් කරමු.mp4': 'deepawali_counting_flower_prompt.mp3',
    'රංගෝලි රටාව ලස්සනට පාට කරමු.mp4': 'deepawali_drawing_rangoli_prompt.mp3',
    'රංගෝලි රටාවට ගැලපෙන පාට තෝරලා සම්පූර්ණ කරමු.mp4': 'deepawali_rangoli_color_prompt.mp3',
    'ලස්සනයි! ඔයාගේ රංගෝලිය හරිම ලස්සනයි..mp4': 'deepawali_drawing_rangoli_completed.mp3',
    'සුපිරි! ඔයා දීපාවලි එළිය ගමන සම්පූර්ණ කළා.mp4': 'deepawali_completed.mp3',
    'සුපිරි! ඔයා ප්‍රමාණය අනුව පිළිවෙළට තැබීම සාර්ථකව නිම කළා..mp4': 'deepawali_size_completed.mp3',
    'සුපිරි! ඔයා වෙසක් තරු ගමන සම්පූර්ණ කළා..mp4': 'vesak_completed.mp3',
    'සුපිරි! ඔයා හැම සෙවණැල්ලක්ම ගැළපුවා..mp4': 'deepawali_shadow_completed.mp3',
    'හරි! ඒක හරි..mp4': 'deepawali_listening_correct.mp3',
    'හරිම දක්ෂයි! ඔයා පහන් පහ ම ගණන් කළා..mp4': 'deepawali_counting_diya_completed.mp3',
    'හරිම ලස්සනයි! ඔයා මල් ගණන් කළා..mp4': 'deepawali_counting_flower_completed.mp3',
    'හරිම විශිෂ්ටයි! ඔයා මතක ක්‍රීඩාව සාර්ථකව අවසන් කළා.mp4': 'deepawali_memory_completed.mp3',
    'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා..mp4': 'deepawali_listening_completed.mp3',
    'හිස්තැනට ගැලපෙන පින්තූරය තෝරලා රටාව සම්පූර්ණ කරන්න!.mp4': 'deepawali_pattern_prompt.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting Deepawali voice conversions...");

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
