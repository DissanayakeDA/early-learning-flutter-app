const fs = require('fs');

const FILE_PATH = 'lib/features/themes/data/themes_data.dart';
let content = fs.readFileSync(FILE_PATH, 'utf8');

// 1. Patch Module Descriptions
const modules = [
  {
    target: "tamilDescription: 'சிங்கள மற்றும் தமிழ் புத்தாண்டு சடங்குகளை கற்றுக்கொள்வோம்.',",
    insert: "\n    englishDescription: \"Let's learn about Sinhala and Tamil New Year rituals.\","
  },
  {
    target: "description: 'රාමසාන් උත්සවයේ අගය සහ සිරිත් විරිත් ඉගෙන ගනිමු.',",
    insert: "\n    englishDescription: \"Let's learn about Ramadan and Eid al-Fitr traditions.\","
  },
  {
    target: "description: 'වෙසක් උත්සවයේ සුන්දරත්වය අත්විඳිමු.',",
    insert: "\n    englishDescription: \"Let's experience the beauty of Vesak Festival.\","
  },
  {
    target: "description: 'සෙල්ලම් කරමින් නත්තල් සතුට ඉගෙන ගනිමු',",
    insert: "\n    englishDescription: \"Let's play and learn the joy of Christmas.\","
  },
  {
    target: "tamilDescription: 'தீபாவளி மகிழ்ச்சியுடன் கற்றுக்கொள்வோம்.',",
    insert: "\n    englishDescription: \"Let's learn about Deepawali with joy.\","
  }
];

for (const mod of modules) {
  if (content.includes(mod.target) && !content.includes(mod.insert.trim())) {
    content = content.replace(mod.target, mod.target + mod.insert);
    console.log(`Patched module description for: ${mod.target.substring(0, 30)}`);
  }
}

// 2. English translations mapping for all activity IDs
const englishTranslations = {
  // Avurudu
  'avurudu_koha': {
    'title': 'Find the Koha Bird & Flowers',
    'description': 'Find the Koha bird and Erabadu flowers in the garden',
    'voicePrompt': 'Let\'s find the Koha bird hiding in the tree branches and 2 Erabadu flowers!'
  },
  'avurudu_prep': {
    'title': 'Clean the House',
    'description': 'Sweep the yard and color the flower pots',
    'voicePrompt': 'Let\'s clean the house for the New Year and paint the flower pots beautifully!'
  },
  'avurudu_moon': {
    'title': 'Look at the New Moon',
    'description': 'Finding the new moon in the sky',
    'voicePrompt': 'Find the new moon, stars, and clouds in the sky!'
  },
  'avurudu_dawn': {
    'title': 'New Year Dawn',
    'description': 'Boiling milk at the New Year dawn',
    'voicePrompt': 'Let\'s sort and collect the items needed to boil milk at the dawn of the New Year!'
  },
  'avurudu_temple': {
    'title': 'Let\'s Go to the Temple',
    'description': 'Prepare a flower tray and light clay lamps',
    'voicePrompt': 'Let\'s prepare a beautiful flower tray and light clay lamps for the temple!'
  },
  'avurudu_hearth': {
    'title': 'Lighting the Hearth',
    'description': 'Light the hearth and boil the milk',
    'voicePrompt': 'Let\'s light the hearth and boil the milk at the auspicious time!'
  },
  'avurudu_table': {
    'title': 'Starting Work & Eating',
    'description': 'Starting New Year work and eating together',
    'voicePrompt': 'Let\'s start our New Year work and eat together!'
  },
  'avurudu_sweets': {
    'title': 'New Year Sweets',
    'description': 'Choose sweets from the table',
    'voicePrompt': 'Let\'s choose the sweets on the New Year food table!'
  },
  'avurudu_elders': {
    'title': 'Offering Betel to Elders',
    'description': 'Offer betel and get blessings',
    'voicePrompt': 'Let\'s offer betel leaves to the elders and get their blessings!'
  },
  'avurudu_plant': {
    'title': 'Planting a Sapling',
    'description': 'Plant a new sapling in the garden',
    'voicePrompt': 'Let\'s plant a new sapling to make our garden beautiful!'
  },

  // Eid
  'eid_drawing': {
    'title': 'Color the Lantern',
    'description': 'Color the lantern with your favorite colors',
    'voicePrompt': 'Let\'s color your lantern beautifully.'
  },
  'eid_moon': {
    'title': 'Find the Crescent Moon',
    'description': 'Finding the Ramadan crescent moon',
    'voicePrompt': 'Ramadan starts with sighting the crescent moon. Let\'s find the crescent moon in the sky!'
  },
  'eid_mosque': {
    'title': 'Decorate the Mosque',
    'description': 'Drag stars and moon to decorate the mosque',
    'voicePrompt': 'Let\'s decorate the mosque beautifully! Drag the stars and moon onto the mosque!'
  },
  'eid_charity': {
    'title': 'Giving Charity (Sadakah)',
    'description': 'Give charity to help the poor',
    'voicePrompt': 'Let\'s give charity to help the poor! Drag the coins into the box.'
  },
  'eid_deeds': {
    'title': 'Do Good Deeds',
    'description': 'Choose good deeds for Ramadan',
    'voicePrompt': 'Let\'s choose the good deeds we should do during Ramadan!'
  },
  'eid_iftar': {
    'title': 'Iftar Food Table',
    'description': 'Collect dates, water, and fruits for Iftar',
    'voicePrompt': 'Let\'s add dates, water, and fruits to the Iftar table to break the fast!'
  },
  'eid_shadow': {
    'title': 'Match the Shadow',
    'description': 'Match the Ramadan items to their shadows',
    'voicePrompt': 'Choose the matching shadow for the image.'
  },
  'eid_memory': {
    'title': 'Memory Game',
    'description': 'Find matching pairs of Ramadan cards',
    'voicePrompt': 'Let\'s find the pair of identical cards.'
  },

  // Vesak
  'vesak_counting': {
    'title': 'Count Vesak Lanterns',
    'description': 'Press and count Vesak lanterns one by one',
    'voicePrompt': 'Let\'s press and count the Vesak lanterns one by one.'
  },
  'vesak_listening': {
    'title': 'Vesak Sound Box',
    'description': 'Listen to the sound and choose the correct image',
    'voicePrompt': 'Listen to the Vesak sound and choose the correct image.'
  },
  'vesak_finding': {
    'title': 'Hidden Objects',
    'description': 'Find flowers, lamps, rosary, and Pirith book',
    'voicePrompt': 'Let\'s find the hidden objects in the Vesak night. Find the flowers, lamp, rosary, and Pirith book!'
  },
  'vesak_pattern': {
    'title': 'Pandol Patterns',
    'description': 'Complete the patterns of the Vesak pandol',
    'voicePrompt': 'Let\'s complete the patterns of the Vesak pandol.'
  },
  'vesak_shadow': {
    'title': 'Match the Shadow',
    'description': 'Look at the shadow and choose the matching image',
    'voicePrompt': 'Look at the shadow and choose the matching image.'
  },
  'vesak_memory': {
    'title': 'Memory Game',
    'description': 'Match identical Vesak cards',
    'voicePrompt': 'Let\'s match the identical Vesak cards.'
  },
  'vesak_size': {
    'title': 'Arrange by Size',
    'description': 'Arrange Vesak lanterns from smallest to largest',
    'voicePrompt': 'Arrange the Vesak lanterns from smallest to largest.'
  },
  'vesak_sharing': {
    'title': 'Dansala (Alms-giving)',
    'description': 'Serve alms to friends',
    'voicePrompt': 'Let\'s serve alms! Give rice, drinks, and ice cream to the friends.'
  },

  // Christmas
  'christmas_counting': {
    'title': 'Count the Gifts',
    'description': 'Press and count the gifts one by one',
    'voicePrompt': 'Let\'s press and count the gifts one by one.'
  },
  'christmas_sorting': {
    'title': 'Decorate the Christmas Tree',
    'description': 'Drag the Christmas decorations to the correct place',
    'voicePrompt': 'Drag the Christmas decorations to the correct place.'
  },
  'christmas_finding': {
    'title': 'Find Hidden Gifts',
    'description': 'Find hidden gifts in the Christmas room',
    'voicePrompt': 'Find the hidden objects in the Christmas room.'
  },
  'christmas_drawing': {
    'title': 'Color My Christmas Tree',
    'description': 'Color the Christmas tree beautifully',
    'voicePrompt': 'Let\'s color the Christmas tree beautifully with your favorite colors.'
  },
  'christmas_pattern': {
    'title': 'Complete the Pattern',
    'description': 'Look at the pattern and fill in the blank space',
    'voicePrompt': 'Look at the pattern and fill in the blank space.'
  },
  'christmas_shadow': {
    'title': 'Match the Shadow',
    'description': 'Choose the matching shadow for the image',
    'voicePrompt': 'Choose the matching shadow for the image.'
  },
  'christmas_memory': {
    'title': 'Memory Card Game',
    'description': 'Find matching pairs of Christmas cards',
    'voicePrompt': 'Let\'s find the pair of identical cards.'
  },
  'christmas_size': {
    'title': 'Small to Large',
    'description': 'Arrange them in order from smallest to largest',
    'voicePrompt': 'Let\'s arrange them in order from smallest to largest.'
  },

  // Deepawali
  'deepawali_counting_diya': {
    'title': 'Count the Diya Lamps',
    'description': 'Press and count the lamps one by one',
    'voicePrompt': 'Let\'s press and count the lamps one by one.'
  },
  'deepawali_rangoli_color': {
    'title': 'Match Rangoli Colors',
    'description': 'Choose the matching color',
    'voicePrompt': 'Choose the matching color.'
  },
  'deepawali_sweet_tray': {
    'title': 'Prepare the Sweet Tray',
    'description': 'Drag the sweets to the tray',
    'voicePrompt': 'Drag the sweets to the tray.'
  },
  'deepawali_finding_diya': {
    'title': 'Find Hidden Lamps',
    'description': 'Find the hidden objects',
    'voicePrompt': 'Find the hidden objects.'
  },
  'deepawali_finding_star': {
    'title': 'Find Hidden Stars',
    'description': 'Find the hidden stars',
    'voicePrompt': 'Find the hidden stars.'
  },
  'deepawali_pattern': {
    'title': 'Complete the Pattern',
    'description': 'Look at the pattern and fill in the blank space',
    'voicePrompt': 'Look at the pattern and fill in the blank space.'
  },
  'deepawali_shadow': {
    'title': 'Match the Shadow',
    'description': 'Choose the matching shadow for the image',
    'voicePrompt': 'Choose the matching shadow for the image.'
  },
  'deepawali_memory': {
    'title': 'Memory Card Game',
    'description': 'Find matching pairs of Deepawali cards',
    'voicePrompt': 'Let\'s find the pair of identical cards.'
  },
  'deepawali_size': {
    'title': 'Small to Large',
    'description': 'Arrange them in order from smallest to largest',
    'voicePrompt': 'Let\'s arrange them in order from smallest to largest.'
  },
  'deepawali_drawing_rangoli': {
    'title': 'Color My Rangoli',
    'description': 'Color the Rangoli beautifully',
    'voicePrompt': 'Let\'s color the Rangoli beautifully with your favorite colors.'
  },
  'deepawali_decorate_diya': {
    'title': 'Decorate My Diya Lamp',
    'description': 'Decorate the lamp the way you like',
    'voicePrompt': 'Let\'s decorate the lamp the way you like.'
  },
  'deepawali_sharing': {
    'title': 'Share Happiness',
    'description': 'Share gifts with joy',
    'voicePrompt': 'Let\'s share gifts with joy.'
  }
};

// We will find each ThemeActivity definition block by using brackets matching.
// Since the file is reasonably structured, we can scan the file line by line or find occurrences of ThemeActivity(
let index = 0;
while (true) {
  const activityStart = content.indexOf('ThemeActivity(', index);
  if (activityStart === -1) break;

  // Find the end of ThemeActivity(...) by matching parentheses
  let openParentheses = 0;
  let activityEnd = -1;
  for (let i = activityStart; i < content.length; i++) {
    if (content[i] === '(') openParentheses++;
    else if (content[i] === ')') {
      openParentheses--;
      if (openParentheses === 0) {
        activityEnd = i + 1;
        break;
      }
    }
  }

  if (activityEnd === -1) {
    index = activityStart + 14;
    continue;
  }

  const activityBlock = content.substring(activityStart, activityEnd);
  // Extract id
  const idMatch = activityBlock.match(/id:\s*'([a-zA-Z0-9_-]+)'/);
  if (idMatch) {
    const id = idMatch[1];
    const english = englishTranslations[id];
    if (english) {
      // Find gameData: { ... } inside this block
      const gameDataStart = activityBlock.indexOf('gameData: {');
      if (gameDataStart !== -1) {
        // Find the matching close brace for gameData
        let openBraces = 0;
        let gameDataEnd = -1;
        for (let i = gameDataStart; i < activityBlock.length; i++) {
          if (activityBlock[i] === '{') openBraces++;
          else if (activityBlock[i] === '}') {
            openBraces--;
            if (openBraces === 0) {
              gameDataEnd = i + 1;
              break;
            }
          }
        }

        if (gameDataEnd !== -1) {
          const gameDataBlock = activityBlock.substring(gameDataStart, gameDataEnd);
          // Check if english is already patched inside this gameData
          if (!gameDataBlock.includes("'english'") && !gameDataBlock.includes('"english"')) {
            const englishContent = `
          'english': {
            'title': '${english.title.replace(/'/g, "\\'")}',
            'description': '${english.description.replace(/'/g, "\\'")}',
            'voicePrompt': '${english.voicePrompt.replace(/'/g, "\\'")}',
          },`;
            
            // Insert englishContent inside the gameData curly braces
            const emptyGameDataRegex = /gameData:\s*\{\s*\}/;
            let newGameDataBlock;
            if (emptyGameDataRegex.test(gameDataBlock)) {
              newGameDataBlock = `gameData: {${englishContent}\n        }`;
            } else {
              // Not empty, insert at the beginning after the opening brace
              newGameDataBlock = gameDataBlock.replace('{', '{' + englishContent);
            }

            const newActivityBlock = activityBlock.replace(gameDataBlock, newGameDataBlock);
            content = content.substring(0, activityStart) + newActivityBlock + content.substring(activityEnd);
            // Update activityEnd since content length changed
            index = activityStart + newActivityBlock.length;
            console.log(`Successfully patched English gameData for activity ID: ${id}`);
            continue;
          }
        }
      }
    }
  }

  index = activityEnd;
}

fs.writeFileSync(FILE_PATH, content, 'utf8');
console.log("Robust themes_data.dart patching finished!");
