const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const toolsDir = path.resolve('d:/app/documentation part/tools');
const ffmpegPath = require(path.join(toolsDir, 'node_modules', 'ffmpeg-static'));

const voxDir = 'd:/app/documentation part/tamil voice/new vox (1)/new vox';
const nestedVoxDir = path.join(voxDir, 'vox');

function getDuration(file) {
  const args = ['-i', file, '-af', 'silencedetect=n=-50dB:d=0.5', '-f', 'null', '-'];
  const result = spawnSync(ffmpegPath, args);
  const err = result.stderr.toString();
  
  // Extract duration from ffmpeg output
  const durMatch = err.match(/Duration: (\d{2}:\d{2}:\d{2}\.\d{2})/);
  const dur = durMatch ? durMatch[1] : 'unknown';
  
  // Extract silence start
  const silMatch = err.match(/silence_start: (\d+\.\d+)/);
  const silenceStart = silMatch ? parseFloat(silMatch[1]) : null;
  
  return { dur, silenceStart };
}

function listGroup(prefix, dir) {
  console.log(`=== Group ${prefix} in ${path.basename(dir)} ===`);
  const files = fs.readdirSync(dir)
    .filter(f => f.toLowerCase().startsWith('v__' + prefix.toLowerCase()) && f.endsWith('.wav'));
  
  for (const file of files) {
    const full = path.join(dir, file);
    const info = getDuration(full);
    console.log(`${file}: duration=${info.dur}, audio_end=${info.silenceStart || 'end'}`);
  }
  console.log();
}

listGroup('a', voxDir);
listGroup('ha', voxDir);
listGroup('ha', nestedVoxDir);
