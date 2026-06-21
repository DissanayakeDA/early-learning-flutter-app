const fs = require('fs');
const path = require('path');

const rootDir = 'D:/app/documentation part';

function scan(dir) {
  if (!fs.existsSync(dir)) return;
  fs.readdirSync(dir).forEach(f => {
    const p = path.join(dir, f);
    const stat = fs.statSync(p);
    if (stat.isDirectory()) {
      scan(p);
    } else {
      if (f.endsWith('.md') || f.endsWith('.json') || f.endsWith('.txt') || f.endsWith('.js') || f.endsWith('.xml')) {
        try {
          const content = fs.readFileSync(p, 'utf8');
          if (/[\u0B80-\u0BFF]/.test(content)) {
            console.log('FOUND TAMIL IN FILE:', p);
          }
        } catch (e) {
          // ignore
        }
      }
    }
  });
}

scan(rootDir);
console.log('Search finished.');
