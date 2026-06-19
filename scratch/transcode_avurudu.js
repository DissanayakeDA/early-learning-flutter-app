const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

// Target directory for Tamil themes
const destDir = 'D:/app/early-learning-flutter-app/assets/audio/themes/tamil';
const srcDir = 'D:/app/documentation part/tamil voice/new vox (1)/new vox';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

// Step 1: Delete the incorrect handwash_dirty_hands_storybook_*.mp3 files
const incorrectDir = 'D:/app/early-learning-flutter-app/assets/audio/tamil';
const filesToDelete = [
    'handwash_dirty_hands_storybook_choice_0.mp3',
    'handwash_dirty_hands_storybook_choice_1.mp3',
    'handwash_dirty_hands_storybook_intro.mp3',
    'handwash_dirty_hands_storybook_page_0.mp3',
    'handwash_dirty_hands_storybook_page_1.mp3',
    'handwash_dirty_hands_storybook_page_2.mp3',
    'handwash_dirty_hands_storybook_page_3.mp3',
    'handwash_dirty_hands_storybook_page_4.mp3'
];

console.log("Cleaning up incorrect storybook files...");
for (const file of filesToDelete) {
    const filePath = path.join(incorrectDir, file);
    if (fs.existsSync(filePath)) {
        fs.unlinkSync(filePath);
        console.log(`Deleted: ${filePath}`);
    } else {
        console.log(`File not found, skipping: ${filePath}`);
    }
}

// Step 2: Transcode and silence-trim v__a01.wav to v__a10.wav
if (!fs.existsSync(destDir)) {
    fs.mkdirSync(destDir, { recursive: true });
}

const mappings = {
    "v__a01.wav": "avurudu_koha_prompt.mp3",
    "v__a02.wav": "avurudu_prep_prompt.mp3",
    "v__a03.wav": "avurudu_moon_prompt.mp3",
    "v__a04.wav": "avurudu_sort_prompt.mp3",
    "v__a05.wav": "avurudu_temple_prompt.mp3",
    "v__a06.wav": "avurudu_dawn_prompt.mp3",
    "v__a07.wav": "avurudu_work_prompt.mp3",
    "v__a08.wav": "avurudu_sweets_prompt.mp3",
    "v__a09.wav": "avurudu_elders_prompt.mp3",
    "v__a10.wav": "avurudu_plant_prompt.mp3"
};

console.log("\nStarting transcoding of Tamil Avurudu files...");
for (const [srcName, destName] of Object.entries(mappings)) {
    const srcPath = path.join(srcDir, srcName);
    const destPath = path.join(destDir, destName);
    
    if (fs.existsSync(srcPath)) {
        console.log(`Transcoding: ${srcName} -> ${destName}`);
        
        // ffmpeg command to transcode and trim silence
        const cmd = `"${ffmpegPath}" -y -i "${srcPath}" -vn -af "silenceremove=stop_periods=1:stop_threshold=-50dB:stop_duration=2" -ar 44100 -ac 2 -b:a 192k "${destPath}"`;
        try {
            execSync(cmd, { stdio: 'inherit' });
            console.log(`Successfully created: ${destPath}`);
        } catch (err) {
            console.error(`Error transcoding ${srcName}:`, err.message);
        }
    } else {
        console.error(`Source file not found: ${srcPath}`);
    }
}

console.log("\nProcess completed successfully.");
