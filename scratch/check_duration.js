const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const srcDir = 'D:/app/documentation part/healthy_me';
const ffmpegPath = 'D:/app/early-learning-flutter-app/scratch/ffmpeg.exe';

if (!fs.existsSync(srcDir)) {
    console.error("Source directory not found!");
    process.exit(1);
}

const files = fs.readdirSync(srcDir).filter(f => f.endsWith('.mp4'));

console.log(`Found ${files.length} MP4 files in ${srcDir}:`);
for (const file of files) {
    const filePath = path.join(srcDir, file);
    try {
        const cmd = `"${ffmpegPath}" -i "${filePath}" 2>&1`;
        const output = execSync(cmd).toString();
        
        // Find duration line
        const durationLine = output.split('\n').find(line => line.includes('Duration:'));
        console.log(`\nFile: ${file}`);
        if (durationLine) {
            console.log(`  ${durationLine.trim()}`);
        } else {
            console.log("  No duration info found.");
        }
    } catch (err) {
        // ffmpeg exits with code 1 when just printing info, so output is in error.output
        const output = err.output ? err.output.toString() : err.message;
        const durationLine = output.split('\n').find(line => line.includes('Duration:'));
        console.log(`\nFile: ${file}`);
        if (durationLine) {
            console.log(`  ${durationLine.trim()}`);
        } else {
            console.log("  Error getting info.");
        }
    }
}
