const fs = require('fs');

const logPath = 'C:/Users/Heshani/.gemini/antigravity-ide/brain/267c7f1e-3311-4df9-aa2c-fff003399c76/.system_generated/tasks/task-1890.log';
const log = fs.readFileSync(logPath, 'utf8');

const lines = log.split('\n');
const storybookLines = lines.filter(line => line.includes('storybook_game_widget.dart'));

console.log(`Found ${storybookLines.length} lines matching storybook_game_widget.dart:`);
storybookLines.forEach(line => console.log(line));
