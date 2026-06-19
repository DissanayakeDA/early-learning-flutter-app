const fs = require('fs');
const path = require('path');

const dataPath = path.resolve('d:/app/early-learning-flutter-app/lib/features/healthy_me/data/healthy_me_data.dart');
const content = fs.readFileSync(dataPath, 'utf8');

// We want to find HealthActivity instances. Since it's a Dart file, we can look for "HealthActivity("
// and extract the id and pages.
const regex = /HealthActivity\(([\s\S]*?)\),\s*\n/g;
let match;
const activities = [];

while ((match = regex.exec(content)) !== null) {
  const body = match[1];
  const idMatch = body.match(/id:\s*'([^']+)'/);
  const gameTypeMatch = body.match(/gameType:\s*HealthGameType\.([a-zA-Z]+)/);
  if (idMatch && gameTypeMatch) {
    const id = idMatch[1];
    const gameType = gameTypeMatch[1];
    if (gameType === 'storybook') {
      // Count pages
      const pagesSection = body.match(/'pages':\s*\[([\s\S]*?)\]/);
      let pageCount = 0;
      let choicesCount = 0;
      if (pagesSection) {
        const pagesText = pagesSection[1];
        // Count how many {} objects are in pagesText (rough count)
        const openBraces = (pagesText.match(/\{/g) || []).length;
        // Let's parse pages properly or count page items
        // In Dart, each page is a map: { ... }
        // Let's count page objects by matching page blocks:
        const pageMatches = pagesText.match(/\{(?:[^{}]|\{[^{}]*\})*\}/g);
        if (pageMatches) {
          pageCount = pageMatches.length;
          // Look for choices inside the last page
          const lastPage = pageMatches[pageMatches.length - 1];
          if (lastPage.includes('choices')) {
            const choicesMatch = lastPage.match(/'choices':\s*\[([\s\S]*?)\]/);
            if (choicesMatch) {
              const choicesText = choicesMatch[1];
              const choiceItems = choicesText.match(/\{(?:[^{}]|\{[^{}]*\})*\}/g);
              if (choiceItems) {
                choicesCount = choiceItems.length;
              }
            }
          }
        }
      }
      activities.push({ id, pageCount, choicesCount });
    }
  }
}

console.log(JSON.stringify(activities, null, 2));
console.log('Total storybooks found:', activities.length);
