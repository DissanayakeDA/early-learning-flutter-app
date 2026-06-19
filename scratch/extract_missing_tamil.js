const fs = require('fs');

const data = fs.readFileSync('lib/features/healthy_me/data/healthy_me_data.dart', 'utf8');

// A simple parser to extract HealthActivity items
// We look for HealthActivity( ... ) blocks
const activitiesRaw = data.split('HealthActivity(');
activitiesRaw.shift(); // Remove content before first activity

const missing = [];

for (const raw of activitiesRaw) {
  // Extract ID
  const idMatch = raw.match(/id:\s*'([^']+)'/);
  if (!idMatch) continue;
  const id = idMatch[1];

  // Extract Title
  const titleMatch = raw.match(/title:\s*'([^']+)'/);
  const title = titleMatch ? titleMatch[1] : '';

  // Extract GameType
  const typeMatch = raw.match(/gameType:\s*HealthGameType\.([a-zA-Z]+)/);
  if (!typeMatch || typeMatch[1] !== 'storybook') continue;

  // Check if it has 'tamil':
  if (raw.includes("'tamil':")) {
    console.log(`Activity ${id} has Tamil`);
    continue;
  }

  // Extract voicePrompt
  const vpMatch = raw.match(/voicePrompt:\s*([\s\S]*?),/);
  const voicePrompt = vpMatch ? vpMatch[1].trim().replace(/^'|'$/g, '') : '';

  // Extract pages
  // Let's do a simple regex find for pages: [ ... ]
  const pagesStart = raw.indexOf("'pages': [");
  if (pagesStart === -1) continue;
  
  // Find matching bracket for pages list
  let bracketCount = 1;
  let i = pagesStart + "'pages': [".length;
  let pagesBlock = '';
  while (i < raw.length && bracketCount > 0) {
    const char = raw[i];
    if (char === '[') bracketCount++;
    else if (char === ']') bracketCount--;
    pagesBlock += char;
    i++;
  }
  pagesBlock = pagesBlock.slice(0, -1); // remove last ']'

  missing.push({
    id,
    title,
    voicePrompt,
    pagesRaw: pagesBlock.trim()
  });
}

console.log(JSON.stringify(missing, null, 2));
