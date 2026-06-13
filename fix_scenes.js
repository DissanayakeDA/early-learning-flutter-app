const fs = require('fs');
const path = require('path');

const dir = 'd:/early-learining/early-learning-flutter-app/lib/features/numeracy/screens';
const files = fs.readdirSync(dir).filter(f => f.endsWith('_scene.dart'));

for (const file of files) {
  let content = fs.readFileSync(path.join(dir, file), 'utf8');
  
  // 1. Fix pop() to pop(true)
  content = content.replace(/Navigator\.of\(context\)\.pop\(\)/g, 'Navigator.of(context).pop(true)');

  // 2. Fix build_shape_house_scene
  if (file === 'build_shape_house_scene.dart') {
    content = content.replace("_completed = true;\n          _subtitle =", "_completed = true;\n          _celebrating = true;\n          _subtitle =");
  }

  // 3. Fix pushReplacements to list screens in shape_puzzle_scene
  if (file === 'shape_puzzle_scene.dart') {
    content = content.replace(/Navigator\.of\(context\)\.pushReplacement\([\s\S]*?ShapeHouseLevelListScreen\(\)\),[\s\S]*?\);/, 'Navigator.of(context).pop(true);');
  }

  // 4. Add GameBackButton import
  if (!content.includes('game_back_button.dart')) {
    content = content.replace(/import '\.\.\/widgets\/game_background\.dart';/, "import '../widgets/game_background.dart';\nimport '../widgets/game_back_button.dart';");
  }

  // 5. Inject GameBackButton into Stack
  // We look for the stack children array and place GameBackButton at the very end.
  // Actually, inserting it at the end might be tricky if there are multiple Stacks.
  // We can insert it right after the SafeArea block in the main Scaffold Stack.
  // Since SafeArea can span multiple lines, let's just find "StackFit.expand," and inject it into the children array.
  // Actually, better: we know there is a `GameAsset(` call inside the main stack. We can just inject the back button at the end of the `children: [` array, but the array is long.
  // Let's replace "fit: StackFit.expand,\n        children: [" with "fit: StackFit.expand,\n        children: [\n          const GameBackButton(),"
  // But GameBackButton should be on TOP. The top of the stack is the end of the children array!
  // It's easier to find `if (_completed)` or `if (_celebrating)` and inject it before that, or find `],` of the main stack.
  // Let's just find `SafeArea(` and inject before or after it. 
  // Wait, if we do `const GameBackButton(),\n          SafeArea(`, GameBackButton will be behind SafeArea. That's fine because GameBackButton is `Positioned`! It ignores the flex layout of SafeArea.
  if (!content.includes('GameBackButton()')) {
    content = content.replace(/SafeArea\(/, 'const GameBackButton(),\n          SafeArea(');
  }

  fs.writeFileSync(path.join(dir, file), content, 'utf8');
}
console.log('Done modifying scenes.');
