const fs = require('fs');
const path = require('path');

const dir = 'd:/app/early-learning-flutter-app/lib/features/themes/presentation/screens/games';
const files = fs.readdirSync(dir).filter(f => f.endsWith('.dart'));

let count = 0;

for (const file of files) {
  const filePath = path.join(dir, file);
  let content = fs.readFileSync(filePath, 'utf8');

  // Check and remove BOM if it's not at the very beginning
  if (content.charCodeAt(0) === 0xFEFF) {
    content = content.slice(1);
  }

  // Find all instances of U+FEFF anywhere else and remove them
  content = content.replace(/\uFEFF/g, '');

  // Check for the import
  const importStatement = "import '../../widgets/theme_header_bar.dart';";
  const oldImport = "import '../widgets/theme_header_bar.dart';";

  if (content.includes(oldImport)) {
    content = content.replace(oldImport, importStatement);
  } else if (!content.includes(importStatement) && content.includes('ThemeAppBar')) {
    // If it uses ThemeAppBar but doesn't have the import, add it after the first import
    const firstImportIndex = content.indexOf('import ');
    if (firstImportIndex !== -1) {
      content = content.slice(0, firstImportIndex) + importStatement + '\n' + content.slice(firstImportIndex);
    } else {
      content = importStatement + '\n' + content;
    }
  }

  // Just to be sure, make sure the import isn't accidentally commented out or at the top of a file with no BOM
  // (We already removed all BOMs above, so it's safe)
  
  fs.writeFileSync(filePath, content, 'utf8');
  count++;
}

console.log(`Cleaned BOM and fixed imports in ${count} files.`);
