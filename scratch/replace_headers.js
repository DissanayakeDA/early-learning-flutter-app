const fs = require('fs');
const path = require('path');

const dir = 'd:/app/early-learning-flutter-app/lib/features/themes/presentation/screens/games';

const files = fs.readdirSync(dir).filter(f => f.endsWith('.dart'));

let count = 0;

for (const file of files) {
  const filePath = path.join(dir, file);
  let content = fs.readFileSync(filePath, 'utf8');

  if (content.includes('appBar: AppBar(')) {
    // We need to add the import for ThemeAppBar if not present
    if (!content.includes("import '../widgets/theme_header_bar.dart';") &&
        !content.includes("import '../../widgets/theme_header_bar.dart';")) {
      content = "import '../widgets/theme_header_bar.dart';\n" + content;
    }

    // A simple parser to find the appBar block
    const appBarStartIdx = content.indexOf('appBar: AppBar(');
    
    // Find matching closing parenthesis for AppBar(
    let i = appBarStartIdx + 'appBar: AppBar'.length;
    let openParens = 0;
    let appBarEndIdx = -1;
    
    for (; i < content.length; i++) {
      if (content[i] === '(') openParens++;
      if (content[i] === ')') {
        openParens--;
        if (openParens === 0) {
          appBarEndIdx = i;
          break;
        }
      }
    }

    if (appBarEndIdx !== -1) {
      const appBarBlock = content.substring(appBarStartIdx, appBarEndIdx + 1);
      
      // Extract foregroundColor
      let themeColor = 'const Color(0xFFE85D04)'; // Default fallback
      const fgColorMatch = appBarBlock.match(/foregroundColor:\s*(.*?),\n/);
      if (fgColorMatch) {
        themeColor = fgColorMatch[1].trim();
      }

      // Extract actions
      let actionsStr = '';
      const actionsMatch = appBarBlock.match(/actions:\s*(\[[\s\S]*?\]),/);
      if (actionsMatch) {
        actionsStr = actionsMatch[1];
      }

      let replacement = `appBar: ThemeAppBar(
        title: widget.activity.title,
        themeColor: ${themeColor},`;
      
      if (actionsStr) {
        replacement += `\n        actions: ${actionsStr},`;
      }
      replacement += `\n      )`;

      content = content.substring(0, appBarStartIdx) + replacement + content.substring(appBarEndIdx + 1);
      
      fs.writeFileSync(filePath, content, 'utf8');
      console.log(`Updated ${file}`);
      count++;
    }
  }
}

console.log(`Total files updated: ${count}`);
