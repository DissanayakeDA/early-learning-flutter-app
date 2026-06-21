const fs = require('fs');
const path = require('path');

const gamesDir = 'lib/features/themes/presentation/screens/games';
const audioDir = 'assets/audio/themes';

const vesakFiles = fs.readdirSync(gamesDir).filter(f => f.startsWith('vesak_') && f.endsWith('.dart'));

console.log('=== VESAK GAME FILES ===\n');
const allAudio = new Set();
vesakFiles.forEach(file => {
  const content = fs.readFileSync(path.join(gamesDir, file), 'utf8');
  const matches = content.match(/vesak_[\w]+\.mp3/g) || [];
  const unique = [...new Set(matches)].sort();
  if (unique.length > 0) {
    console.log('📄 ' + file + ':');
    unique.forEach(a => {
      const exists = fs.existsSync(path.join(audioDir, a));
      console.log('   ' + (exists ? '✅' : '❌') + ' ' + a);
      allAudio.add(a);
    });
    console.log('');
  }
});

console.log('Total unique vesak audio files:', allAudio.size);
