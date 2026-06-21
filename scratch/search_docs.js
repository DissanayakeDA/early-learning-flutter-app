const fs = require('fs');
const path = require('path');

const dir = 'D:/app/documentation part';

function searchFile(filePath) {
  const content = fs.readFileSync(filePath, 'utf8');
  const lines = content.split('\n');
  lines.forEach((line, idx) => {
    if (line.toLowerCase().includes('handwash') || line.includes('සෝදන') || line.toLowerCase().includes('sequence')) {
      console.log(`${path.basename(filePath)}:${idx + 1} - ${line.trim()}`);
    }
  });
}

fs.readdirSync(dir).forEach(f => {
  const p = path.join(dir, f);
  if (fs.statSync(p).isFile() && f.endsWith('.md')) {
    searchFile(p);
  }
});
