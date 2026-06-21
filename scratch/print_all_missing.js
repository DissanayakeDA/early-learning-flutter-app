const fs = require('fs');

const data = fs.readFileSync('lib/features/healthy_me/data/healthy_me_data.dart', 'utf8');

const activitiesRaw = data.split('HealthActivity(');
activitiesRaw.shift();

const missing = [];

for (const raw of activitiesRaw) {
  const idMatch = raw.match(/id:\s*'([^']+)'/);
  if (!idMatch) continue;
  const id = idMatch[1];

  const titleMatch = raw.match(/title:\s*'([^']+)'/);
  const title = titleMatch ? titleMatch[1] : '';

  const typeMatch = raw.match(/gameType:\s*HealthGameType\.([a-zA-Z]+)/);
  if (!typeMatch || typeMatch[1] !== 'storybook') continue;

  if (id === 'handwash_storybook' || id === 'handwash_dirty_hands_storybook') {
    continue; // Already has Tamil in our modified version
  }

  // Extract voicePrompt
  const vpMatch = raw.match(/voicePrompt:\s*'([^']+)'/);
  const voicePrompt = vpMatch ? vpMatch[1] : '';

  // Extract pages
  const pagesStart = raw.indexOf("'pages': [");
  if (pagesStart === -1) continue;
  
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
  pagesBlock = pagesBlock.slice(0, -1);

  missing.push({
    id,
    title,
    voicePrompt,
    pagesRaw: pagesBlock.trim()
  });
}

fs.writeFileSync('scratch/all_missing_storybooks.json', JSON.stringify(missing, null, 2));
console.log(`Saved ${missing.length} missing storybooks to scratch/all_missing_storybooks.json`);
