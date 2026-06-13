const fs = require('fs');
const path = 'D:/app/documentation part/Function_5_unzipped/word/document.xml';
const content = fs.readFileSync(path, 'utf-8');

// Extract all text inside <w:t> tags
const matches = content.match(/<w:t[^>]*>([^<]+)<\/w:t>/g) || [];
const texts = matches.map(m => m.replace(/<[^>]+>/g, ''));

// Join and save
fs.writeFileSync('D:/app/documentation part/Function_5_text.txt', texts.join('\n'), 'utf-8');
console.log('Successfully extracted', texts.length, 'text segments.');
