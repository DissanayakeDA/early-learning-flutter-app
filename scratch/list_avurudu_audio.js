const fs = require('fs');
const path = require('path');

const gamesDir = 'lib/features/themes/presentation/screens/games';
const audioDir = 'assets/audio';

const avuruduFiles = fs.readdirSync(gamesDir).filter(f => f.startsWith('avurudu_') && f.endsWith('.dart'));
const results = {};

avuruduFiles.forEach(file => {
  const content = fs.readFileSync(path.join(gamesDir, file), 'utf8');
  // Find all audio file references like 'avurudu_xxx.mp3'
  const matches = content.match(/avurudu_[\w]+\.mp3/g) || [];
  const unique = [...new Set(matches)];
  if (unique.length > 0) {
    results[file] = unique.sort();
  }
});

console.log('=== AVURUDU GAME FILES & AUDIO REFERENCES ===\n');
Object.entries(results).forEach(([file, audios]) => {
  console.log('📄 ' + file);
  audios.forEach(a => {
    const exists = fs.existsSync(path.join(audioDir, a));
    console.log('   ' + (exists ? '✅' : '❌') + ' ' + a);
  });
  console.log('');
});

// Also check what hearth/table/work_bag files reference
const extraFiles = ['avurudu_hearth_game.dart', 'avurudu_work_game.dart'];
console.log('\n=== CHECKING hearth & work_bag specifically ===');
extraFiles.forEach(file => {
  const content = fs.readFileSync(path.join(gamesDir, file), 'utf8');
  const allAudio = content.match(/['"]([a-zA-Z_]+\.mp3)['"]/g) || [];
  console.log('\n' + file + ':');
  [...new Set(allAudio)].forEach(a => console.log('  ' + a));
});
