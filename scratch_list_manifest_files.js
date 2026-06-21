const fs = require('fs');
const path = require('path');

const manifestPath = path.resolve('d:/app/documentation part/voices/healthy_me_audio_manifest.md');
const content = fs.readFileSync(manifestPath, 'utf8');

const regex = /### assets\/audio\/([a-zA-Z0-9_-]+)\.mp3/g;
let match;
const files = [];

while ((match = regex.exec(content)) !== null) {
  files.push(`assets/audio/${match[1]}.mp3`);
}

fs.writeFileSync('scratch_manifest_targets.json', JSON.stringify(files, null, 2), 'utf8');
console.log('Found', files.length, 'audio targets in manifest');
// Print first 40
console.log(files.slice(0, 40));
