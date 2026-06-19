const fs = require('fs');
const file = 'scratch/healthy_me_full_voice_script.md';
if (!fs.existsSync(file)) {
  console.log('File does not exist');
  process.exit(1);
}
const content = fs.readFileSync(file, 'utf8');
const lines = content.split('\n');
let count = 0;
lines.forEach((line, idx) => {
  if (/[\u0B80-\u0BFF]/.test(line)) {
    console.log(`L${idx + 1}: ${line.trim()}`);
    count++;
  }
});
console.log('Total Tamil lines:', count);
