const fs = require('fs');
const missing = JSON.parse(fs.readFileSync('scratch/all_missing_storybooks.json', 'utf8'));
const item = missing.find(m => m.id === 'good_sleep_early_storybook');
console.log(JSON.stringify(item, null, 2));
