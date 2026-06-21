/**
 * generate_vesak_voice_script.js
 * Full voice recording script for all Vesak (🪔 වෙසක්) activities
 */
const fs = require('fs');

const voiceScript = {

  // ══════════════════════════════════════════════════════════════
  // 1. වෙසක් කූඩු ගණන් කරමු (vesak_counting_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_counting_prompt.mp3': {
    activity: '🏮 වෙසක් කූඩු ගණන් කරමු',
    context: 'Game start prompt',
    text: 'වෙසක් කූඩු එකින් එක ඔබලා ගණන් කරමු.'
  },
  'vesak_counting_complete.mp3': {
    activity: '🏮 වෙසක් කූඩු ගණන් කරමු',
    context: 'All 5 lanterns counted - game complete',
    text: 'සුපිරි! ඔයා වෙසක් කූඩු 5ම ගණන් කළා! 1, 2, 3, 4, 5 — ගොඩක් හොඳයි!'
  },

  // ══════════════════════════════════════════════════════════════
  // 2. වෙසක් ශබ්ද පෙට්ටිය (vesak_listening_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_listening_prompt.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'Game start prompt',
    text: 'වෙසක් ශබ්ද පෙට්ටිය ඔබලා, ඇහෙන ශබ්දයට ගැළපෙන පින්තූරය තෝරන්න.'
  },
  'vesak_listening_sadhu.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'Sound effect: Sadhu chanting (for 🙏 option)',
    text: 'සාදු... සාදු... සාදු...'
  },
  'vesak_listening_bell.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'Sound effect: Temple bell (for 🔔 option)',
    text: 'ඩිං... ඩිං... ඩිං... පන්සලේ සීනුව!'
  },
  'vesak_listening_drum.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'Sound effect: Drum beat (for 🥁 option)',
    text: 'ඩොං... ඩොං... බෙර හඬ!'
  },
  'vesak_listening_correct.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'Correct answer selected',
    text: 'නියමයි! ඒ ශබ්දය හරිම!'
  },
  'vesak_listening_wrong.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'Wrong answer selected',
    text: 'ආයෙත් ශබ්දය අහලා, හරි පින්තූරය තෝරන්නකෝ!'
  },
  'vesak_listening_complete.mp3': {
    activity: '🔔 වෙසක් ශබ්ද පෙට්ටිය',
    context: 'All 3 sounds identified correctly - game complete',
    text: 'හරිම හොඳයි! ඔයා හැම ශබ්දයක්ම හඳුනාගත්තා! සාදු, සීනුව, සහ බෙර — ඔක්කොම හරිය!'
  },

  // ══════════════════════════════════════════════════════════════
  // 3. හැංගිලා තියෙන දේවල් (vesak_finding_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_finding_prompt.mp3': {
    activity: '🌸 හැංගිලා තියෙන දේවල්',
    context: 'Game start prompt',
    text: 'වෙසක් රාත්‍රියේ හැංගිලා තියෙන දේවල් හොයමු. 🌸 මල්, 🕯️ පහන, 📿 නවගුණවැල, සහ 📖 පිරිත් පොත හොයාගන්නකෝ!'
  },
  'vesak_finding_correct.mp3': {
    activity: '🌸 හැංගිලා තියෙන දේවල්',
    context: 'Each item found / all items found',
    text: 'සුපිරි! ඔයා හොයාගත්තා! ඒ වෙසක් රාත්‍රියේ ශ්‍රේෂ්ඨ දෙයක්!'
  },

  // ══════════════════════════════════════════════════════════════
  // 4. තොරණේ රටා (vesak_pattern_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_pattern_prompt.mp3': {
    activity: '🎨 තොරණේ රටා',
    context: 'Game start prompt',
    text: 'තොරණේ ලස්සන රටාව දිගටම ගෙනයමු! ඊළඟ රටාව ද?'
  },

  // ══════════════════════════════════════════════════════════════
  // 5. සෙවනැලි ගැලපීම (vesak_shadow_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_shadow_prompt.mp3': {
    activity: '🌑 සෙවනැලි ගැලපීම',
    context: 'Game start prompt',
    text: 'වෙසක් රාත්‍රියේ සෙවනැල්ල බලලා, ගැළපෙන පින්තූරය තෝරන්නකෝ!'
  },

  // ══════════════════════════════════════════════════════════════
  // 6. මතක ක්‍රීඩාව (vesak_memory_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_memory_prompt.mp3': {
    activity: '🧠 මතක ක්‍රීඩාව',
    context: 'Game start prompt',
    text: 'වෙසක් කූඩු ගැළපෙන යුගල හොයාගමු! කාඩ් ඔබලා ගැළපෙන ඒවා හොයන්නකෝ!'
  },

  // ══════════════════════════════════════════════════════════════
  // 7. ප්‍රමාණය අනුව පෙළගස්වමු (vesak_size_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_size_prompt.mp3': {
    activity: '📏 ප්‍රමාණය අනුව පෙළගස්වමු',
    context: 'Game start prompt',
    text: 'වෙසක් කූඩු ප්‍රමාණය අනුව කුඩාම ඉඳලා ලොකුම දක්වා පෙළගස්වන්නකෝ!'
  },

  // ══════════════════════════════════════════════════════════════
  // 8. දන්සල (vesak_sharing_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_sharing_prompt.mp3': {
    activity: '🍚 දන්සල',
    context: 'Game start prompt',
    text: 'වෙසක් දිනේ දන්සල් දෙමු! යාළුවාට 🍚 බත්, 🥤 බීම, සහ 🍦 අයිස්ක්‍රීම් දාන්නකෝ!'
  },

  // ══════════════════════════════════════════════════════════════
  // 9. වෙසක් සිරි - Sorting Game (vesak_sorting_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_sorting_prompt.mp3': {
    activity: '🪷 වෙසක් සිරි — ගැළපෙන තැනට',
    context: 'Game start prompt',
    text: 'වෙසක් දේවල් හරි තැනට ඇදලා දාමු! 🏮 කූඩු වැලට, 🌸 මල් වට්ටියට, 🚩 කොඩි වැලට, 📖 📿 🍚 පන්සල් තණතලයට!'
  },
  'vesak_sorting_correct.mp3': {
    activity: '🪷 වෙසක් සිරි — ගැළපෙන තැනට',
    context: 'Each correct item placed',
    text: 'නියමයි! හරිම!'
  },
  'vesak_sorting_wrong.mp3': {
    activity: '🪷 වෙසක් සිරි — ගැළපෙන තැනට',
    context: 'Wrong category selected',
    text: 'ඒ ඒ තැනට නෙවෙයි! ආයෙත් බලන්නකෝ!'
  },
  'vesak_sorting_complete.mp3': {
    activity: '🪷 වෙසක් සිරි — ගැළපෙන තැනට',
    context: 'All items sorted correctly - game complete',
    text: 'හරිම හොඳයි! ඔයා වෙසක් සිරි සම්පූර්ණ කළා!'
  },

  // ══════════════════════════════════════════════════════════════
  // 10. Vesak Drawing (vesak_drawing_game.dart)
  // ══════════════════════════════════════════════════════════════
  'vesak_drawing_prompt.mp3': {
    activity: '🖍️ වෙසක් කූඩු ඇඳීම',
    context: 'Game start prompt',
    text: 'ඔයාගේ වෙසක් කූඩුව ලස්සනට පාට කරමු. ඉහළ කූඩුවේ (👀) ඇති රෙෆරන්ස් කූඩුවේ සිරි දැකලා, ඒ ඒ රටාව ඔයාගේ කූඩුවෙත් දාන්නකෝ!'
  },
  'vesak_drawing_complete.mp3': {
    activity: '🖍️ වෙසක් කූඩු ඇඳීම',
    context: 'Lantern correctly colored - game complete',
    text: 'ඉතාම ලස්සනයි! ඔයා වෙසක් කූඩුව ලස්සනට පාට කළා! ඔයා ශිල්පීය දක්ෂතාවයෙන් යුතු ළමයෙක්!'
  },

  // ══════════════════════════════════════════════════════════════
  // 11. Grand Finale / Module Complete
  // ══════════════════════════════════════════════════════════════
  'vesak_completed.mp3': {
    activity: '🌟 වෙසක් සිරි — සම්පූර්ණ!',
    context: 'Full Vesak module completed - grand finale',
    text: 'ජය! ජය! ජය! ඔයා වෙසක් සිරි ඔක්කොම සම්පූර්ណ කළා! 🪔 කූඩු ගණන් කළා, ශබ්ද හඳුනා ගත්තා, දන්සල් දුන්නා — ඔයා ගොඩක් ගොඩ! සාදු! සාදු! සාදු!'
  },
};

// ─── Generate Markdown Script ─────────────────────────────────────────────────

let md = `# 🪔 වෙසක් සිරි (Vesak Festival) — සම්පූර්ණ හඬ පටිගත කිරීමේ පිටපත\n\n`;
md += `**මුළු audio files ගණන:** ${Object.keys(voiceScript).length}\n\n`;
md += `📌 **පටිගත කිරීමේ උපදෙස්:**\n`;
md += `- ළමා හිතකාමී, සන්සුන් සහ ගෞරවනීය හඬකින් (Buddhist/Vesak mood) පටිගත කරන්න.\n`;
md += `- sadhu / ශබ්ද files ස්වාභාවිකව කියවන්න — robotic ලෙස නොකියන්න.\n`;
md += `- සෑම sentence එකකටම පෙර/පසු 0.5s නිශ්ශබ්ද pause දාන්න.\n`;
md += `- Files: **\`assets/audio/themes/\`** folder එකේ save කරන්න.\n\n`;
md += `================================================================================\n\n`;

const byActivity = {};
Object.entries(voiceScript).forEach(([file, info]) => {
  if (!byActivity[info.activity]) byActivity[info.activity] = [];
  byActivity[info.activity].push({ file, ...info });
});

let count = 0;
Object.entries(byActivity).forEach(([activity, entries]) => {
  md += `────────────────────────────────────────────────────────────────────────────────\n`;
  md += `## ${activity}\n\n`;

  entries.forEach((entry, idx) => {
    count++;
    md += `### (${idx + 1}) ${entry.context}\n`;
    md += `📁 **Filename:** \`${entry.file}\`\n`;
    md += `🎙️ **පටිගත කරන්න:**\n`;
    md += `> "${entry.text}"\n\n`;
  });
  md += `\n`;
});

md += `================================================================================\n`;
md += `**මුළු Audio Files:** ${count}\n`;
md += `**Save Path:** \`assets/audio/themes/\`\n`;

const outputPath = 'scratch/vesak_voice_script_full.md';
fs.writeFileSync(outputPath, md, 'utf8');
console.log(`✅ Script saved to ${outputPath}`);
console.log(`📋 Total: ${count} audio files`);
