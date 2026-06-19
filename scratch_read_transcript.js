const fs = require('fs');
const readline = require('readline');
const path = require('path');

const logPath = 'C:/Users/Heshani/.gemini/antigravity-ide/brain/267c7f1e-3311-4df9-aa2c-fff003399c76/.system_generated/logs/transcript.jsonl';

const rl = readline.createInterface({
  input: fs.createReadStream(logPath),
  crlfDelay: Infinity
});

rl.on('line', (line) => {
  try {
    const obj = JSON.parse(line);
    if (obj.source === 'MODEL' && obj.content) {
      const content = obj.content;
      if (content.includes('mapping') || content.includes(' -> ') || content.includes('v__') || content.includes('handwash_storybook')) {
        console.log(`=== Step ${obj.step_index} (${obj.created_at}) ===`);
        console.log(content.slice(0, 1000));
        console.log('\n----------------------------------------\n');
      }
    }
  } catch (e) {
    // Ignore invalid JSON lines
  }
});
