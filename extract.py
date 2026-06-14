import re
import os

files = {
    'Stories': 'lib/features/stories/data/stories_data.dart',
    'Healthy Me Quest': 'lib/features/healthy_me/data/healthy_me_data.dart',
    'Themes & Festivals': 'lib/features/themes/data/themes_data.dart'
}

output = []
output.append('# Early Learning App - Voice Dubbing Script\n')

for section, path in files.items():
    if not os.path.exists(path): continue
    output.append(f'## {section}\n')
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Extract voice prompts
    prompts = re.findall(r"voicePrompt:\s*'([^']+)'", content)
    if prompts:
        output.append('### Voice Prompts (Instructions/Questions)')
        for p in prompts:
            output.append(f'- {p}')
        output.append('')
        
    # Extract story texts
    texts = re.findall(r"text:\s*'([^']+)'", content)
    # also handle multiline texts like text: 'line1\n' 'line2'
    # For simplicity, we just grab single line texts and clean them.
    # Actually, let's just use a broader regex for text: '...' or text: "..."
    texts = re.findall(r"text:\s*['\"]([^'\"]+)['\"]", content)
    
    # Let's do a better regex for multiline strings if needed
    multiline_texts = re.findall(r"text:\s*'([^']+(?:'[\s\n]*'[^']+)*)'", content)
    
    if multiline_texts:
        output.append('### Story Texts')
        seen = set()
        for t in multiline_texts:
            clean_t = re.sub(r"'[\s\n]*'", "", t).replace('\\n', ' ').strip()
            if clean_t and clean_t not in seen:
                output.append(f'- {clean_t}')
                seen.add(clean_t)
        output.append('')

with open(r'D:\app\documentation part\Voice_Dubbing_Script.md', 'w', encoding='utf-8') as f:
    f.write('\n'.join(output))

print('Done')
