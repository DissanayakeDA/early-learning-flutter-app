const fs = require('fs');
const path = require('path');

const gamesDir = 'D:/app/early-learning-flutter-app/lib/features/themes/presentation/screens/games';
const files = fs.readdirSync(gamesDir).filter(f => f.startsWith('avurudu_') && f.endsWith('_game.dart'));

console.log("Starting to patch Avurudu game files...");

for (const file of files) {
    const filePath = path.join(gamesDir, file);
    let content = fs.readFileSync(filePath, 'utf8');
    let modified = false;

    // Step 1: Add import if missing
    const importStr = "import 'package:early_learning_flutter_app/core/utils/theme_sounds.dart';";
    if (!content.includes(importStr)) {
        content = content.replace(
            "import 'package:flutter/material.dart';",
            "import 'package:flutter/material.dart';\n" + importStr
        );
        modified = true;
        console.log(`Added ThemeSounds import to ${file}`);
    }

    // Step 2: Patch _playAudio method
    // Let's identify the method and replace it.
    // 2a. Check if it has actualPath override
    if (content.includes("final actualPath = path == 'audio/themes/")) {
        // Matches e.g. final actualPath = path == 'audio/themes/avurudu_elders_wrong_grandma.mp3' ? 'audio/wrong.mp3' : path;
        const regex = /final actualPath = path == '(audio\/themes\/[a-zA-Z0-9_\.]+)'\s*\?\s*'audio\/wrong\.mp3'\s*:\s*path;/;
        const match = content.match(regex);
        if (match) {
            const wrongPath = match[1];
            const originalMethodRegex = new RegExp(
                `Future<void> _playAudio\\(String path\\) async {\\s*try {\\s*await _audioPlayer\\.stop\\(\\);\\s*final actualPath = path == '${wrongPath}'\\s*\\?\\s*'audio/wrong\\.mp3'\\s*:\\s*path;\\s*await _audioPlayer\\.play\\(AssetSource\\(actualPath\\)\\);`,
                'g'
            );
            
            const replacement = 
`Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.stop();
      final resolvedPath = ThemeSounds.getLocalizedPath(path);
      final actualPath = resolvedPath == '${wrongPath}'
          ? 'audio/wrong.mp3'
          : resolvedPath;
      await _audioPlayer.play(AssetSource(actualPath));`;
            
            if (content.match(originalMethodRegex) || content.includes(`final actualPath = path == '${wrongPath}'`)) {
                // Let's do a direct replace of the target lines to be safe
                const targetText = `await _audioPlayer.stop();\n      final actualPath = path == '${wrongPath}'\n          ? 'audio/wrong.mp3'\n          : path;\n      await _audioPlayer.play(AssetSource(actualPath));`;
                const newText = `await _audioPlayer.stop();\n      final resolvedPath = ThemeSounds.getLocalizedPath(path);\n      final actualPath = resolvedPath == '${wrongPath}'\n          ? 'audio/wrong.mp3'\n          : resolvedPath;\n      await _audioPlayer.play(AssetSource(actualPath));`;
                if (content.includes(targetText)) {
                    content = content.replace(targetText, newText);
                    modified = true;
                    console.log(`Patched actualPath override in ${file}`);
                } else {
                    // Try alternative spacing/formatting replacement
                    const searchRegex = new RegExp(
                        `await _audioPlayer\\.stop\\(\\);\\s*final actualPath = path == '${wrongPath}'\\s*\\?\\s*'audio/wrong\\.mp3'\\s*:\\s*path;\\s*await _audioPlayer\\.play\\(AssetSource\\(actualPath\\)\\);`
                    );
                    content = content.replace(searchRegex, `await _audioPlayer.stop();\n      final resolvedPath = ThemeSounds.getLocalizedPath(path);\n      final actualPath = resolvedPath == '${wrongPath}'\n          ? 'audio/wrong.mp3'\n          : resolvedPath;\n      await _audioPlayer.play(AssetSource(actualPath));`);
                    modified = true;
                    console.log(`Patched actualPath override (fallback) in ${file}`);
                }
            }
        }
    } else {
        // 2b. Simple _playAudio with path directly
        const targetText = `await _audioPlayer.stop();\n      await _audioPlayer.play(AssetSource(path));`;
        const newText = `await _audioPlayer.stop();\n      final resolvedPath = ThemeSounds.getLocalizedPath(path);\n      await _audioPlayer.play(AssetSource(resolvedPath));`;
        
        if (content.includes(targetText)) {
            content = content.replace(targetText, newText);
            modified = true;
            console.log(`Patched simple path in ${file}`);
        } else {
            // Try regex for spacing differences
            const searchRegex = /await _audioPlayer\.stop\(\);\s*await _audioPlayer\.play\(AssetSource\(path\)\);/;
            if (searchRegex.test(content)) {
                content = content.replace(searchRegex, `await _audioPlayer.stop();\n      final resolvedPath = ThemeSounds.getLocalizedPath(path);\n      await _audioPlayer.play(AssetSource(resolvedPath));`);
                modified = true;
                console.log(`Patched simple path (regex) in ${file}`);
            }
        }
    }

    if (modified) {
        fs.writeFileSync(filePath, content, 'utf8');
        console.log(`Successfully updated: ${file}`);
    } else {
        console.log(`No changes needed for: ${file}`);
    }
}

console.log("Patching complete.");
