const fs = require('fs');
const path = require('path');

const dir1 = 'D:/app/documentation part/tamil voice/new vox (1)/new vox';
const dir2 = 'D:/app/documentation part/tamil voice/new vox (1)/new vox/vox';
const manifestPath = 'D:/app/documentation part/voices/healthy_me_audio_manifest.json';

const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));

// Get all wav files in dir1 and dir2
const files1 = fs.readdirSync(dir1)
  .filter(f => f.endsWith('.wav'))
  .map(f => ({ name: f, path: path.join(dir1, f) }));

const files2 = fs.readdirSync(dir2)
  .filter(f => f.endsWith('.wav'))
  .map(f => ({ name: f, path: path.join(dir2, f) }));

const allWavs = [...files1, ...files2];
console.log('Total WAV files:', allWavs.length);

// We need to map these WAV files to their corresponding activity target files.
// Let's create groups of wav files by parsing their prefix (e.g. v__ha01 -> prefix 'ha').
// Note: all wav files are prefixed with "v__" or "v__s_ " etc. Let's clean the name to lower-case.
const cleanWavs = allWavs.map(w => {
  let cleanName = w.name.toLowerCase().replace(/^v__/, '').replace(/\.wav$/, '');
  return {
    original: w.name,
    fullPath: w.path,
    clean: cleanName
  };
});

// Let's organize the WAVs by prefix grouping
const groups = {};
for (const w of cleanWavs) {
  let groupKey = 'other';
  if (w.clean.startsWith('ha')) {
    groupKey = 'ha'; // handwash_storybook
  } else if (w.clean.startsWith('a')) {
    groupKey = 'a'; // handwash_dirty_hands_storybook
  } else if (w.clean.startsWith('d')) {
    // Check if it's dentist, safe_home, safe_home_knife
    let num = parseInt(w.clean.replace(/^d/, ''));
    if (!isNaN(num)) {
      if (num >= 1 && num <= 8) groupKey = 'd01-d08'; // brush_teeth_storybook
      else if (num >= 9 && num <= 16) groupKey = 'd09-d16'; // brush_teeth_dentist_storybook
      else if (num >= 17 && num <= 24) groupKey = 'd17-d24'; // safe_home_storybook
      else if (num >= 25 && num <= 29) groupKey = 'd25-d29'; // safe_home_knife_storybook
    } else {
      groupKey = 'd_other';
    }
  } else if (w.clean.startsWith('h1')) {
    groupKey = 'h1'; // healthy_food_storybook
  } else if (w.clean.startsWith('h2')) {
    groupKey = 'h2'; // healthy_food_fruits_storybook
  } else if (w.clean.startsWith('h3')) {
    groupKey = 'h3'; // good_manners_storybook
  } else if (w.clean.startsWith('h4')) {
    groupKey = 'h4'; // good_manners_sharing_storybook
  } else if (w.clean.startsWith('b_k')) {
    groupKey = 'b_k'; // good_sleep_early_storybook (bakamoona)
  } else if (w.clean.startsWith('v_d_')) {
    groupKey = 'v_d'; // electricity_safety
  } else if (w.clean.startsWith('v_d')) {
    groupKey = 'v_d'; // electricity_safety
  } else if (w.clean.startsWith('s_')) {
    groupKey = 's';
  } else if (w.clean.startsWith('p_s')) {
    groupKey = 'p_s';
  } else if (w.clean.startsWith('w_p')) {
    groupKey = 'w_p';
  }
  if (!groups[groupKey]) groups[groupKey] = [];
  groups[groupKey].push(w);
}

for (const [g, list] of Object.entries(groups)) {
  console.log(`Group ${g}: ${list.length} files`);
  // Sort them alphabetically by clean name
  list.sort((x, y) => x.clean.localeCompare(y.clean));
  list.forEach(w => console.log(`  - ${w.original} (${w.clean})`));
}
