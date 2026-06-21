const fs = require('fs');
const path = require('path');

const scriptPath = path.resolve('d:/app/documentation part/Voice_Dubbing_Script.md');
const content = fs.readFileSync(scriptPath, 'utf8');

// We want to extract content for activities of interest
const regex = /## Activity (\d+):([\s\S]*?)(?=(## Activity \d+:|$))/g;
let match;
const activities = {};

while ((match = regex.exec(content)) !== null) {
  const num = parseInt(match[1], 10);
  if (num >= 10 && num <= 45) {
    activities[num] = match[2].trim();
  }
}

// Print a summary of each activity
for (const [num, text] of Object.entries(activities)) {
  console.log(`========================================`);
  console.log(`Activity ${num}`);
  console.log(`========================================`);
  console.log(text.slice(0, 1000)); // print first 1000 chars of each
  console.log('\n');
}
