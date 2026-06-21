const fs = require('fs');

const manifestPath = 'D:/app/documentation part/voices/healthy_me_audio_manifest.json';
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));

const entries1 = Object.values(manifest).filter(e => e.activityId === 'trusted_adult_storybook');
console.log('--- trusted_adult_storybook ---');
console.log(JSON.stringify(entries1, null, 2));

const entries2 = Object.values(manifest).filter(e => e.activityId === 'trusted_adult_strangers_storybook');
console.log('\n--- trusted_adult_strangers_storybook ---');
console.log(JSON.stringify(entries2, null, 2));
