const fs = require('fs');
const path = require('path');

const scriptPath = path.resolve('d:/app/documentation part/Voice_Dubbing_Script.md');
const content = fs.readFileSync(scriptPath, 'utf8');

// Parse the activities by "## Activity X:"
const sections = content.split(/## Activity /);
const parsed = {};

for (let i = 1; i < sections.length; i++) {
  const section = sections[i];
  const lines = section.split('\n');
  const firstLine = lines[0];
  const match = firstLine.match(/^(\d+):/);
  if (!match) continue;
  const num = parseInt(match[1], 10);
  
  // Extract all voice lines
  const voiceLines = [];
  for (const line of lines) {
    const trimmed = line.trim();
    if (trimmed.startsWith('හඳුන්වාදීම') || trimmed.startsWith('පිටුව') || trimmed.startsWith('ප්‍රශ්නය') || trimmed.startsWith('පිළිතුර') || trimmed.startsWith('ප්‍රතිචාරය') || trimmed.startsWith('අමතර ප්‍රතිචාරය')) {
      voiceLines.push(trimmed);
    }
  }
  parsed[num] = {
    title: firstLine.trim(),
    lines: voiceLines
  };
}

fs.writeFileSync('scratch_parsed_script.json', JSON.stringify(parsed, null, 2), 'utf8');
console.log('Parsed', Object.keys(parsed).length, 'activities');
