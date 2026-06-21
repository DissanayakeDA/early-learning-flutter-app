const fs = require('fs');
const path = require('path');

const file = 'D:/app/documentation part/Voice_Dubbing_Script.md';
const content = fs.readFileSync(file, 'utf8');

// Regex for Tamil Unicode range: \u0B80-\u0BFF
const tamilRegex = /[\u0B80-\u0BFF]+/g;
const matches = content.match(tamilRegex);

if (matches) {
  console.log('Found Tamil words count:', matches.length);
  // Print some lines containing Tamil to see context
  const lines = content.split('\n');
  lines.forEach((line, idx) => {
    if (/[\u0B80-\u0BFF]/.test(line)) {
      console.log(`L${idx + 1}: ${line.trim()}`);
    }
  });
} else {
  console.log('No Tamil found in Voice_Dubbing_Script.md');
}
