const fs = require('fs');
const path = require('path');

function walk(dir, results = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, results);
    else if (entry.isFile() && entry.name.endsWith('.xml')) results.push(full);
  }
  return results;
}

const files = walk('d:/app/documentation part/Function_5_unzipped');
const patterns = ['h10', 'b_k', 'v_d', 'd01', 'ha01', '.wav', ' vox '];

for (const file of files) {
  const content = fs.readFileSync(file, 'utf8');
  for (const pat of patterns) {
    if (content.toLowerCase().includes(pat.toLowerCase())) {
      console.log(`Found pattern "${pat}" in ${path.relative('d:/app/documentation part/Function_5_unzipped', file)}`);
    }
  }
}
