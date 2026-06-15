const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/avurudu_ecard/ගෙදර පිරිසිදු කිරීම සහ පාට කිරීම';
const destDir = 'D:/app/early-learning-flutter-app/assets/audio';

const mappings = {
    'අනේ වැරදියි! වම් පැත්තේ නියැදියේ තියෙන මලේ පාටම දකුණු පැත්තටත් දාන්න.mp4': 'avurudu_prep_wrong_color.mp3',
    'දොර පාට කළා! දැන් ජනේලය පාට කරමු. ජනේලයට කොළ පාට තෝරාගන්න!.mp4': 'avurudu_prep_door_painted.mp3',
    'නියමයි! ඔක්කොම කුණු අතුගාලා ඉවරයි! දැන් අපි සාලයේ මේස පුටු සකසලා මල් බඳුන තියමු!.mp4': 'avurudu_prep_cleaning_done.mp3',
    'නියමයි! දැන් අන්තිමට මල් වාස් එකට ලස්සන මල් ටික දාමු!.mp4': 'avurudu_prep_vase_placed.mp3',
    'නියමයි! පුටු දෙකම සකස් කළා. දැන් මල් වාස් එක මේසය මැදින් තියමු!.mp4': 'avurudu_prep_chairs_placed.mp3',
    'නියමයි! වම් පැත්තේ පුටුව තිබ්බා. දැන් දකුණු පැත්තේ පුටුව මේසය ළඟින් තියමු!.mp4': 'avurudu_prep_left_chair_placed.mp3',
    'බිත්ති පාට කළා! දැන් දොර පාට කරමු. දොරට තැඹිලි පාට තෝරාගන්න!.mp4': 'avurudu_prep_walls_painted.mp3',
    'මුලින්ම වම් පැත්තේ පුටුව මේසය ළඟින් තියමු!.mp4': 'avurudu_prep_arrange_start.mp3',
    'ලස්සනයි! සාලය සකස් කරලා ඉවරයි. දැන් ගෙදර පාට කරමු! වහලය පාට කරමු. වහලයට රතු පාට තෝරාගන්න!.mp4': 'avurudu_prep_paint_start.mp3',
    'වහලය පාට කළා! දැන් බිත්ති පාට කරමු. බිත්තිවලට කහ පාට තෝරාගන්න!.mp4': 'avurudu_prep_roof_painted.mp3',
    'වාව්! දැන් අපේ ගෙදර හරිම ලස්සනයි!.mp4': 'avurudu_prep_completed.mp3',
    'විශිෂ්ටයි! ගෙදර පාට කරලා ඉවරයි! දැන් මල් පෝච්චිය පාට කරමු! වම් පැත්තේ තියෙන මල් පෝච්චියේ පාට වලට ගැලපෙන පරිදි දකුණු පැත්තේ මල් වලට පාට ඇදලා දාන්න.mp4': 'avurudu_prep_pots_start.mp3'
};

if (!fs.existsSync(destDir)){
    fs.mkdirSync(destDir, { recursive: true });
}

console.log("Starting voice conversions...");

for (const [srcName, destName] of Object.entries(mappings)) {
    const srcPath = path.join(srcDir, srcName);
    const destPath = path.join(destDir, destName);
    
    if (fs.existsSync(srcPath)) {
        console.log(`Converting "${srcName}" to "${destName}"...`);
        try {
            // Using local ffmpeg.exe to extract audio to mp3
            const cmd = `.\\ffmpeg.exe -y -i "${srcPath}" -vn -ar 44100 -ac 2 -b:a 192k "${destPath}"`;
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
