const fs = require('fs');
const path = require('path');

const dir = 'd:/app/early-learning-flutter-app/lib/features/themes/presentation/screens/games';

const files = fs.readdirSync(dir).filter(f => f.endsWith('.dart'));

let count = 0;

for (const file of files) {
  const filePath = path.join(dir, file);
  let content = fs.readFileSync(filePath, 'utf8');

  if (content.includes("import '../widgets/theme_header_bar.dart';")) {
    content = content.replace("import '../widgets/theme_header_bar.dart';", "import '../../widgets/theme_header_bar.dart';");
    fs.writeFileSync(filePath, content, 'utf8');
    count++;
  }
}

console.log(`Fixed imports in ${count} files.`);
