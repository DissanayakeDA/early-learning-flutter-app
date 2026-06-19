const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const toolsDir = path.resolve('d:/app/documentation part/tools');
const ffmpegPath = require(path.join(toolsDir, 'node_modules', 'ffmpeg-static'));

const files = [
  'd:/app/documentation part/tamil voice/new vox (1)/new vox/v__Ha01.wav',
  'd:/app/documentation part/tamil voice/new vox (1)/new vox/v__ha02.wav',
  'd:/app/documentation part/tamil voice/new vox (1)/new vox/v__ha03.wav'
];

for (const file of files) {
  console.log(`Analyzing ${path.basename(file)}...`);
  const args = ['-i', file, '-af', 'silencedetect=n=-50dB:d=0.5', '-f', 'null', '-'];
  const result = spawnSync(ffmpegPath, args);
  console.log(result.stderr.toString());
}
