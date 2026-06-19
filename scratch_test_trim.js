const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const toolsDir = path.resolve('d:/app/documentation part/tools');
const ffmpegPath = require(path.join(toolsDir, 'node_modules', 'ffmpeg-static'));

const file = 'd:/app/documentation part/tamil voice/new vox (1)/new vox/v__Ha01.wav';
const outFile = 'd:/app/early-learning-flutter-app/scratch_test_trim.mp3';

if (fs.existsSync(outFile)) {
  fs.unlinkSync(outFile);
}

// Convert with silenceremove filter for trailing silence (stop_periods=1, stop_threshold=-50dB, stop_silence=0.1)
const args = [
  '-y',
  '-i', file,
  '-af', 'silenceremove=stop_periods=1:stop_threshold=-50dB:stop_silence=0.1',
  '-acodec', 'libmp3lame',
  '-q:a', '2',
  outFile
];

console.log('Converting...');
const result = spawnSync(ffmpegPath, args);

if (fs.existsSync(outFile)) {
  console.log('Output file created!');
  // Inspect the output file
  const inspectArgs = ['-i', outFile];
  const inspectResult = spawnSync(ffmpegPath, inspectArgs);
  console.log(inspectResult.stderr.toString());
} else {
  console.log('Failed to create output file.');
  console.log(result.stderr.toString());
}
