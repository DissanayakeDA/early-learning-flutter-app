const fs = require('fs');
const path = require('path');

const manifestPath = path.resolve('d:/app/documentation part/voices/healthy_me_audio_manifest.md');
const content = fs.readFileSync(manifestPath, 'utf8');

const patterns = ['h10', 'b_k', 'v_d', 'd01', 'ha01', '.wav', ' vox '];
for (const pat of patterns) {
  const index = content.toLowerCase().indexOf(pat.toLowerCase());
  if (index !== -1) {
    console.log(`Found pattern "${pat}" at index ${index}:`);
    console.log(content.slice(Math.max(0, index - 100), Math.min(content.length, index + 200)));
    console.log('\n');
  } else {
    console.log(`Pattern "${pat}" NOT found`);
  }
}
