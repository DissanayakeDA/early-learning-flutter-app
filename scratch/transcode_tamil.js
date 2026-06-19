const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

// Paths
const FFMPEG_PATH = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';
const DIR_NEW_VOX_1 = 'D:/app/documentation part/tamil voice/new vox (1)/new vox';
const DIR_VOX = 'D:/app/documentation part/tamil voice/new vox (1)/new vox/vox';
const DEST_DIR = 'D:/app/early-learning-flutter-app/assets/audio/tamil';

// Create destination folder if not exists
if (!fs.existsSync(DEST_DIR)) {
  fs.mkdirSync(DEST_DIR, { recursive: true });
}

// Build file list from both directories
const wavFiles = {};

function scanDir(directory) {
  if (!fs.existsSync(directory)) return;
  const list = fs.readdirSync(directory);
  for (const f of list) {
    if (f.toLowerCase().endsWith('.wav')) {
      const clean = f.toLowerCase().replace("v__", "").replace(".wav", "").trim();
      wavFiles[clean] = path.join(directory, f);
    }
  }
}

scanDir(DIR_NEW_VOX_1);
scanDir(DIR_VOX);

console.log(`Scanned total WAV files: ${Object.keys(wavFiles).length}`);

// Define explicit mappings of clean WAV filename keys to target MP3 names
const mappings = {
    // 1. handwash_storybook (Activity 10)
    "ha01": "handwash_storybook_intro.mp3",
    "ha02": "handwash_storybook_page_0.mp3",
    "ha03": "handwash_storybook_page_1.mp3",
    "ha04": "handwash_storybook_page_2.mp3",
    "ha05": "handwash_storybook_page_3.mp3",
    "ha07": "handwash_storybook_page_4.mp3",
    "ha08": "handwash_storybook_choice_0.mp3",
    "ha09": "handwash_storybook_choice_1.mp3",

    // 2. handwash_dirty_hands_storybook (Activity 11)
    "a01": "handwash_dirty_hands_storybook_intro.mp3",
    "a02": "handwash_dirty_hands_storybook_page_0.mp3",
    "a03": "handwash_dirty_hands_storybook_page_1.mp3",
    "a04": "handwash_dirty_hands_storybook_page_2.mp3",
    "a05": "handwash_dirty_hands_storybook_page_3.mp3",
    "a06": "handwash_dirty_hands_storybook_page_4.mp3",
    "a07": "handwash_dirty_hands_storybook_choice_0.mp3",
    "a08": "handwash_dirty_hands_storybook_choice_1.mp3",

    // 3. brush_teeth_storybook (Activity 13)
    "d01_2": "brush_teeth_storybook_intro.mp3",
    "d02": "brush_teeth_storybook_page_0.mp3",
    "d03": "brush_teeth_storybook_page_1.mp3",
    "d05": "brush_teeth_storybook_page_2.mp3",
    "d05_2": "brush_teeth_storybook_page_3.mp3",
    "d06": "brush_teeth_storybook_page_4.mp3",
    "d07": "brush_teeth_storybook_choice_0.mp3",
    "d08": "brush_teeth_storybook_choice_1.mp3",

    // 4. brush_teeth_dentist_storybook (Activity 14)
    "d09": "brush_teeth_dentist_storybook_intro.mp3",
    "d10": "brush_teeth_dentist_storybook_page_0.mp3",
    "d11": "brush_teeth_dentist_storybook_page_1.mp3",
    "d12": "brush_teeth_dentist_storybook_page_2.mp3",
    "d13": "brush_teeth_dentist_storybook_page_3.mp3",
    "d14": "brush_teeth_dentist_storybook_page_4.mp3",
    "d15": "brush_teeth_dentist_storybook_choice_0.mp3",
    "d16": "brush_teeth_dentist_storybook_choice_1.mp3",

    // 5. safe_home_storybook (Activity 24)
    "d17": "safe_home_storybook_intro.mp3",
    "d18": "safe_home_storybook_page_0.mp3",
    "d19": "safe_home_storybook_page_1.mp3",
    "d20": "safe_home_storybook_page_2.mp3",
    "d21": "safe_home_storybook_page_3.mp3",
    "d22": "safe_home_storybook_page_4.mp3",
    "d23": "safe_home_storybook_choice_0.mp3",
    "d24": "safe_home_storybook_choice_1.mp3",

    // 6. safe_home_knife_storybook (Activity 25)
    "d25": "safe_home_knife_storybook_intro.mp3",
    "d26": "safe_home_knife_storybook_page_0.mp3",
    "d27": "safe_home_knife_storybook_page_1.mp3",
    "d28": "safe_home_knife_storybook_page_2.mp3",
    "d29": "safe_home_knife_storybook_page_3.mp3",
    "s_h": "safe_home_knife_storybook_page_4.mp3",
    "s_h_2": "safe_home_knife_storybook_choice_0.mp3",
    "s_h_3": "safe_home_knife_storybook_choice_1.mp3",

    // 7. healthy_food_storybook (Activity 16)
    "h10": "healthy_food_storybook_intro.mp3",
    "h11": "healthy_food_storybook_page_0.mp3",
    "h12": "healthy_food_storybook_page_1.mp3",
    "h13": "healthy_food_storybook_page_2.mp3",
    "h14": "healthy_food_storybook_page_3.mp3",
    "h15": "healthy_food_storybook_page_4.mp3",
    "h16": "healthy_food_storybook_choice_0.mp3",
    "h17": "healthy_food_storybook_choice_1.mp3",

    // 8. healthy_food_fruits_storybook (Activity 17)
    "h20": "healthy_food_fruits_storybook_intro.mp3",
    "h21": "healthy_food_fruits_storybook_page_0.mp3",
    "h22": "healthy_food_fruits_storybook_page_1.mp3",
    "h23": "healthy_food_fruits_storybook_page_2.mp3",
    "h24": "healthy_food_fruits_storybook_page_3.mp3",
    "h25": "healthy_food_fruits_storybook_page_4.mp3",
    "h26": "healthy_food_fruits_storybook_choice_0.mp3",
    "h27": "healthy_food_fruits_storybook_choice_1.mp3",

    // 9. good_manners_storybook (Activity 19)
    "h30": "good_manners_storybook_intro.mp3",
    "h31": "good_manners_storybook_page_0.mp3",
    "h32": "good_manners_storybook_page_1.mp3",
    "h33": "good_manners_storybook_page_2.mp3",
    "h34": "good_manners_storybook_page_3.mp3",
    "h35": "good_manners_storybook_page_4.mp3",
    "h36": "good_manners_storybook_choice_0.mp3",
    "h37": "good_manners_storybook_choice_1.mp3",

    // 10. good_manners_sharing_storybook (Activity 20)
    "h40": "good_manners_sharing_storybook_intro.mp3",
    "h41": "good_manners_sharing_storybook_page_0.mp3",
    "h42": "good_manners_sharing_storybook_page_1.mp3",
    "h43": "good_manners_sharing_storybook_page_2.mp3",
    "h44": "good_manners_sharing_storybook_page_3.mp3",
    "h45": "good_manners_sharing_storybook_page_4.mp3",
    "s_a": "good_manners_sharing_storybook_choice_0.mp3",
    "s_a_2": "good_manners_sharing_storybook_choice_1.mp3",

    // 11. good_sleep_early_storybook (Activity 45)
    "s_n_s": "good_sleep_early_storybook_intro.mp3",
    "b_k_a": "good_sleep_early_storybook_page_0.mp3",
    "b_k_c": "good_sleep_early_storybook_page_1.mp3",
    "b_k_c_h": "good_sleep_early_storybook_page_2.mp3",
    "b_k_d": "good_sleep_early_storybook_page_3.mp3",
    "b_k_r": "good_sleep_early_storybook_page_4.mp3",
    "s_n": "good_sleep_early_storybook_choice_0.mp3",
    "s_n_2": "good_sleep_early_storybook_choice_1.mp3",

    // 12. trusted_adult_storybook (Activity 31/32)
    "p_s_n_2": "trusted_adult_storybook_intro.mp3",
    "p_s_1": "trusted_adult_storybook_page_0.mp3",
    "p_s_2": "trusted_adult_storybook_page_1.mp3",
    "p_s_3": "trusted_adult_storybook_page_2.mp3",
    "p_s_4": "trusted_adult_storybook_page_3.mp3",
    "p_s_n": "trusted_adult_storybook_page_4.mp3",
    "s_t": "trusted_adult_storybook_choice_0.mp3",
    "s_t_p": "trusted_adult_storybook_choice_1.mp3",

    // 13. electricity_safety_storybook (Activity 29)
    "v_d_m": "electricity_safety_storybook_intro.mp3",
    "v_d_a": "electricity_safety_storybook_page_0.mp3",
    "v_d_d": "electricity_safety_storybook_page_1.mp3",
    "v_d_f": "electricity_safety_storybook_page_2.mp3",
    "v_d_h": "electricity_safety_storybook_page_3.mp3",
    "v_d_s": "electricity_safety_storybook_page_4.mp3",
    "v_d_a_f": "electricity_safety_storybook_choice_0.mp3",
    "v_d_s_s": "electricity_safety_storybook_choice_1.mp3",

    // 14. Intros for other activities
    "d_m": "brush_teeth_steps_sequence_intro.mp3",
    "f_a": "healthy_food_sorting_intro.mp3",
    "s_m": "medicine_safety_storybook_intro.mp3",
    "s_p": "spit_safety_germ_storybook_intro.mp3",
    "s_r": "road_safety_zebra_storybook_intro.mp3",
    "s_s": "sneeze_safe_storybook_intro.mp3",
    "s_v": "electricity_safety_wire_storybook_intro.mp3",
    "s_y": "clean_room_storybook_intro.mp3",
    "p_b": "hydration_hero_sodas_storybook_intro.mp3",
    "b_b": "body_safety_storybook_intro.mp3",
    "s_b_i": "body_safety_storybook_intro.mp3",
    "s_b": "body_safety_storybook_page_0.mp3",

    // Choice feedbacks
    "w_p_h": "hydration_hero_importance_storybook_choice_1.mp3",
    "w_p_m": "hydration_hero_importance_storybook_choice_0.mp3",
    "s_f": "fire_safety_matches_storybook_choice_0.mp3",
    "s_f_2": "fire_safety_matches_storybook_choice_1.mp3",
    "s_s_a": "sneeze_safe_storybook_choice_0.mp3",
    
    // Typos
    "s_ r": "road_safety_zebra_storybook_choice_0.mp3"
};

console.log(`Total mappings configured: ${Object.keys(mappings).length}`);

let successCount = 0;
let errorCount = 0;

for (const [cleanKey, targetName] of Object.entries(mappings)) {
  if (!wavFiles[cleanKey]) {
    console.warn(`⚠ Missing source file for: ${cleanKey} -> ${targetName}`);
    continue;
  }
  
  const srcPath = wavFiles[cleanKey];
  const destPath = path.join(DEST_DIR, targetName);
  
  console.log(`Processing: ${cleanKey} -> ${targetName}`);
  
  // ffmpeg command to transcode to mp3 and trim trailing silence
  const cmd = `"${FFMPEG_PATH}" -y -i "${srcPath}" -vn -af "silenceremove=stop_periods=1:stop_threshold=-50dB:stop_duration=2" -ar 44100 -ac 2 -b:a 192k "${destPath}"`;
  
  try {
    execSync(cmd, { stdio: 'ignore' });
    successCount++;
  } catch (e) {
    console.error(`✗ Error processing ${cleanKey}:`, e.message);
    errorCount++;
  }
}

console.log(`\nTranscoding complete: ${successCount} succeeded, ${errorCount} failed.`);
