const fs = require('fs');

const manifestPath = 'D:/app/documentation part/voices/healthy_me_audio_manifest.json';
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));

// Group manifest entries by activityId
const activities = {};
for (const entry of Object.values(manifest)) {
  const { activityId, type, index, outputFile, text } = entry;
  if (!activities[activityId]) {
    activities[activityId] = [];
  }
  activities[activityId].push({ type, index, outputFile, text });
}

console.log('Total activities in manifest:', Object.keys(activities).length);
fs.writeFileSync('scratch/all_activities_summary.json', JSON.stringify(activities, null, 2));
console.log('Saved to scratch/all_activities_summary.json');
