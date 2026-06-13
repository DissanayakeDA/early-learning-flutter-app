const fs = require('fs');

const files = {
    'Stories': 'lib/features/stories/data/stories_data.dart',
    'Healthy Me Quest': 'lib/features/healthy_me/data/healthy_me_data.dart',
    'Themes & Festivals': 'lib/features/themes/data/themes_data.dart'
};

let output = '# Early Learning App - Voice Dubbing Script\n\n';

for (const [section, path] of Object.entries(files)) {
    if (!fs.existsSync(path)) continue;
    output += `## ${section}\n\n`;
    const content = fs.readFileSync(path, 'utf-8');
    
    const prompts = [...content.matchAll(/voicePrompt:\s*'([^']+)'/g)].map(m => m[1]);
    if (prompts.length > 0) {
        output += '### Voice Prompts (Instructions/Questions)\n\n';
        prompts.forEach(p => output += `- ${p}\n`);
        output += '\n';
    }
    
    // Texts (storylines, etc.)
    const texts = [...content.matchAll(/text:\s*'([^']+)'/g)].map(m => m[1]);
    if (texts.length > 0) {
        output += '### Story Texts & Dialogues\n\n';
        const seen = new Set();
        texts.forEach(t => {
            const clean = t.replace(/\\n/g, ' ').trim();
            if (clean && !seen.has(clean)) {
                output += `- ${clean}\n`;
                seen.add(clean);
            }
        });
        output += '\n';
    }
}

fs.writeFileSync('D:/app/documentation part/Voice_Dubbing_Script.md', output, 'utf-8');
console.log('Done');
