const fs = require('fs');

const scriptPath = 'D:/app/documentation part/Voice_Dubbing_Script.md';
const content = fs.readFileSync(scriptPath, 'utf8');

// Find all headings (starting with ##)
const headings = [...content.matchAll(/##\s+(.*)/g)].map(m => m[1]);
console.log('All headings in Voice_Dubbing_Script.md:');
headings.forEach((h, idx) => console.log(`${idx + 1}: ${h}`));
