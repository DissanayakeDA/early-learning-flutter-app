const fs = require('fs');

const content = fs.readFileSync('lib/features/healthy_me/data/healthy_me_data.dart', 'utf8');
const activitiesRaw = content.split('HealthActivity(');
activitiesRaw.shift();

const targetIds = [
  'handwash_steps_sequence',
  'brush_teeth_steps_sequence',
  'healthy_food_sorting',
  'good_manners_polite_words_scenario',
  'good_manners_turn_taking_scenario',
  'good_manners_respectful_meals_scenario',
  'safe_home_objects_sorting',
  'electricity_safety_scenario',
  'stranger_safety_scenario'
];

const extracted = {};

targetIds.forEach(targetId => {
  const raw = activitiesRaw.find(r => r.includes(`id: '${targetId}'`));
  if (raw) {
    const titleMatch = raw.match(/title:\s*'([^']+)'/);
    const descMatch = raw.match(/description:\s*'([^']+)'/);
    const vpMatch = raw.match(/voicePrompt:\s*([\s\S]*?),/);
    
    // Extract gameData
    const gdStart = raw.indexOf('gameData: {');
    let gameDataStr = '';
    if (gdStart !== -1) {
      let bracketCount = 1;
      let i = gdStart + 'gameData: {'.length;
      let gdBlock = '';
      while (i < raw.length && bracketCount > 0) {
        const char = raw[i];
        if (char === '{') bracketCount++;
        else if (char === '}') bracketCount--;
        gdBlock += char;
        i++;
      }
      gameDataStr = '{' + gdBlock.trim();
    }

    extracted[targetId] = {
      title: titleMatch ? titleMatch[1] : '',
      description: descMatch ? descMatch[1] : '',
      voicePrompt: vpMatch ? vpMatch[1].trim().replace(/^'|'$/g, '') : '',
      gameDataRaw: gameDataStr
    };
  }
});

fs.writeFileSync('scratch/non_storybooks_sinhala.json', JSON.stringify(extracted, null, 2));
console.log('Saved to scratch/non_storybooks_sinhala.json');
