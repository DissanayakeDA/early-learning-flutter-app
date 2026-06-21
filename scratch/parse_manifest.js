const fs = require('fs');

const manifestPath = 'D:/app/documentation part/voices/healthy_me_audio_manifest.json';
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));

console.log('Manifest keys:', Object.keys(manifest).slice(0, 10));
console.log('Total entries:', Object.keys(manifest).length);

// Print the details of first few entries
const entries = Object.entries(manifest);
for (let i = 0; i < Math.min(15, entries.length); i++) {
  console.log(`${entries[i][0]}:`, entries[i][1]);
}
