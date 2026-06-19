const fs = require('fs');

const manifestPath = 'D:/app/documentation part/voices/healthy_me_audio_manifest.json';
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));

const activityId = 'good_sleep_early_storybook';
const entries = Object.values(manifest).filter(e => e.activityId === activityId);
console.log(JSON.stringify(entries, null, 2));
