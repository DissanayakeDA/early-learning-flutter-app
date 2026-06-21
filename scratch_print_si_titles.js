const fs = require('fs');
const path = require('path');

const dataPath = path.resolve('d:/app/early-learning-flutter-app/lib/features/healthy_me/data/healthy_me_data.dart');
const content = fs.readFileSync(dataPath, 'utf8');

const regex = /HealthActivity\(([\s\S]*?)\),\s*\n/g;
let match;

console.log('Storybook activities and their Sinhala titles:\n');
while ((match = regex.exec(content)) !== null) {
  const body = match[1];
  const idMatch = body.match(/id:\s*'([^']+)'/);
  const titleMatch = body.match(/title:\s*'([^']+)'/);
  const gameTypeMatch = body.match(/gameType:\s*HealthGameType\.([a-zA-Z]+)/);
  if (idMatch && titleMatch && gameTypeMatch && gameTypeMatch[1] === 'storybook') {
    console.log(`${idMatch[1]} => Title: "${titleMatch[1]}"`);
  }
}
