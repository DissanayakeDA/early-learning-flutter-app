const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const toolsDir = path.resolve('d:/app/documentation part/tools');
const ffmpegPath = require(path.join(toolsDir, 'node_modules', 'ffmpeg-static'));

const nestedVoxDir = 'd:/app/documentation part/tamil voice/new vox (1)/new vox/vox';

function getDuration(file) {
  const args = ['-i', file, '-af', 'silencedetect=n=-50dB:d=0.5', '-f', 'null', '-'];
  const result = spawnSync(ffmpegPath, args);
  const err = result.stderr.toString();
  
  const durMatch = err.match(/Duration: (\d{2}:\d{2}:\d{2}\.\d{2})/);
  const dur = durMatch ? durMatch[1] : 'unknown';
  
  const silMatch = err.match(/silence_start: (\d+\.\d+)/);
  const silenceStart = silMatch ? parseFloat(silMatch[1]) : null;
  
  return { dur, silenceStart };
}

const files = fs.readdirSync(nestedVoxDir)
  .filter(f => f.toLowerCase().startsWith('v__v_d') && f.endsWith('.wav'))
  .sort();

console.log(`Found ${files.length} 'v_d' files:`);
for (const file of files) {
  const full = path.join(nestedVoxDir, file);
  const info = getDuration(full);
  console.log(`${file}: duration=${info.dur}, audio_end=${info.silenceStart || 'end'}`);
}
