const fs = require('fs');
const path = require('path');

function getFiles(dir) {
  let results = [];
  const list = fs.readdirSync(dir);
  list.forEach(file => {
    file = path.join(dir, file);
    const stat = fs.statSync(file);
    if (stat && stat.isDirectory()) {
      results = results.concat(getFiles(file));
    } else {
      if (file.endsWith('.mp3')) {
        results.push(file);
      }
    }
  });
  return results;
}

const allMp3s = getFiles('d:/app/early-learning-flutter-app/assets/audio');
console.log('Total MP3s:', allMp3s.length);
allMp3s.forEach(f => {
  if (!f.includes('themes')) {
    console.log(f);
  }
});
