const fs = require('fs');

const content = fs.readFileSync('lib/features/healthy_me/data/healthy_me_data.dart', 'utf8');
const activitiesRaw = content.split('HealthActivity(');
activitiesRaw.shift();

console.log('Non-storybook activities check:');
activitiesRaw.forEach(raw => {
  const idMatch = raw.match(/id:\s*'([^']+)'/);
  if (!idMatch) return;
  const id = idMatch[1];
  
  const typeMatch = raw.match(/gameType:\s*HealthGameType\.([a-zA-Z]+)/);
  if (!typeMatch || typeMatch[1] === 'storybook') return;
  
  const hasTamil = raw.includes("'tamil':") || raw.includes('"tamil":');
  console.log(` - ID: ${id}, Type: ${typeMatch[1]}, Has Tamil: ${hasTamil}`);
});
