const fs = require('fs');
const path = require('path');

const xmlPath = 'D:/app/documentation part/Function_5_unzipped/word/document.xml';
if (!fs.existsSync(xmlPath)) {
  console.log('document.xml does not exist at:', xmlPath);
  process.exit(1);
}

const xml = fs.readFileSync(xmlPath, 'utf8');

// Match <w:t>...</w:t> tags which contain text
const matches = xml.match(/<w:t[^>]*>([^<]+)<\/w:t>/g) || [];
const textList = matches.map(m => m.replace(/<[^>]+>/g, ''));

console.log('Extracted text count:', textList.length);

// Let's search for keywords
textList.forEach((txt, idx) => {
  if (txt.includes('சබන්') || txt.includes('கழுவ') || txt.includes('soap') || txt.includes('wash') || txt.includes('கை')) {
    console.log(`[${idx}] -> ${txt}`);
  }
});

// Let's write the first 500 lines to a file to examine
fs.writeFileSync('scratch/extracted_docx_text.txt', textList.join('\n'));
console.log('Wrote all text to scratch/extracted_docx_text.txt');
