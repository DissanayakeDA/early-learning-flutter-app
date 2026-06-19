const fs = require('fs');
const path = require('path');

const dataPath = 'lib/features/healthy_me/data/healthy_me_data.dart';
const content = fs.readFileSync(dataPath, 'utf8');

// We want to find HealthActivity definitions and print their ID, if they have 'tamil' key.
// Let's parse matching HealthActivity structures.
const regex = /HealthActivity\(([\s\S]*?)\),\s*\n/g;
let match;
const results = [];

while ((match = regex.exec(content)) !== null) {
  const body = match[1];
  const idMatch = body.match(/id:\s*'([^']+)'/);
  if (idMatch) {
    const id = idMatch[1];
    const hasTamil = body.includes("'tamil':");
    results.push({ id, hasTamil });
  }
}

console.log(JSON.stringify(results, null, 2));
