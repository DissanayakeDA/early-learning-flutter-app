const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

// Require ffmpeg-static from the tools directory node_modules
const toolsDir = path.resolve('d:/app/documentation part/tools');
const ffmpegPath = require(path.join(toolsDir, 'node_modules', 'ffmpeg-static'));

const file1 = 'd:/app/documentation part/tamil voice/new vox (1)/new vox/v__Ha01.wav';
const file2 = 'd:/app/documentation part/tamil voice/new vox (1)/new vox/v__a01.wav';

function inspect(file) {
  try {
    const output = execFileSync(ffmpegPath, ['-i', file], { stdio: 'pipe' }).toString();
    console.log(output);
  } catch (e) {
    // ffmpeg outputs info on stderr, which might throw an error when running without output flags
    console.log(`Info for ${path.basename(file)}:`);
    console.log(e.stderr ? e.stderr.toString() : e.message);
  }
}

inspect(file1);
inspect(file2);
