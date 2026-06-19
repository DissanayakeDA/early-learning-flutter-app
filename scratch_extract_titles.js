const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const toolsDir = path.resolve('d:/app/documentation part/tools');
const ffmpegPath = require(path.join(toolsDir, 'node_modules', 'ffmpeg-static'));

const voxDir = 'd:/app/documentation part/tamil voice/new vox (1)/new vox';
const nestedVoxDir = path.join(voxDir, 'vox');

function getTitle(file) {
  const result = spawnSync(ffmpegPath, ['-i', file]);
  const err = result.stderr.toString();
  const match = err.match(/title\s+:\s+(.*)/i);
  return match ? match[1].trim() : 'none';
}

function processDir(dir) {
  console.log(`=== Directory: ${path.basename(dir)} ===`);
  const files = fs.readdirSync(dir)
    .filter(f => f.endsWith('.wav'));
  
  for (const file of files) {
    const full = path.join(dir, file);
    const title = getTitle(full);
    console.log(`${file} => Title: "${title}"`);
  }
  console.log();
}

processDir(voxDir);
processDir(nestedVoxDir);
