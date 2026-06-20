const fs = require('fs');
const missing = JSON.parse(fs.readFileSync('scratch/all_missing_storybooks.json', 'utf8'));
missing.forEach(m => console.log(`${m.id}: ${m.title}`));
