const fs = require('fs');
const path = require('path');

const dir = 'd:/early-learining/early-learning-flutter-app/lib/features/numeracy/screens';

function processFile(filename, replaceFn) {
  const filepath = path.join(dir, filename);
  if (!fs.existsSync(filepath)) return;
  let content = fs.readFileSync(filepath, 'utf8');
  content = replaceFn(content);
  fs.writeFileSync(filepath, content, 'utf8');
}

// 1. sort_by_color_scene.dart
processFile('sort_by_color_scene.dart', content => {
  return content.replace(
    /onPressed: \(\) => Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const SortByShapeScene\(\)\),\s*\),/g,
    `onPressed: () async {
                    final res = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const SortByShapeScene()),
                    );
                    if (res == true && mounted) {
                      Navigator.of(context).pop(true);
                    }
                  },`
  );
});

// 2. position_under_table_scene.dart
processFile('position_under_table_scene.dart', content => {
  return content.replace(
    /void _goToNext\(\) \{\s*Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const PositionBetweenLeavesScene\(\)\),\s*\);\s*\}/g,
    `void _goToNext() async {
    final res = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PositionBetweenLeavesScene()),
    );
    if (res == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }`
  );
});

// 3. shape_hunt_scene.dart (wait, this pushes ShapeThreeSidesScene?)
processFile('shape_hunt_scene.dart', content => {
  return content.replace(
    /Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const ShapeThreeSidesScene\(\)\),\s*\);/g,
    `final res = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const ShapeThreeSidesScene()),
          );
          if (res == true && mounted) {
            Navigator.of(context).pop(true);
          }`
  ).replace(/void _goToNext\(\) \{/g, 'void _goToNext() async {');
});

// 4. position_between_leaves_scene.dart
// Wait, this probably pushes a list screen! I should pop(true)
processFile('position_between_leaves_scene.dart', content => {
  return content.replace(
    /Navigator\.of\(context\)\.pushReplacement\([\s\S]*?ListScreen\(\)\),[\s\S]*?\);/g,
    `Navigator.of(context).pop(true);`
  );
});

// 5. pattern_fix_scene.dart
processFile('pattern_fix_scene.dart', content => {
  return content.replace(
    /void _goToNext\(\) \{\s*Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const PatternCreateScene\(\)\),\s*\);\s*\}/g,
    `void _goToNext() async {
    final res = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PatternCreateScene()),
    );
    if (res == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }`
  );
});

// 6. pattern_create_scene.dart
// Should pop(true) instead of pushing list screen
processFile('pattern_create_scene.dart', content => {
  return content.replace(
    /void _goToLevelList\(\) \{\s*Navigator\.of\(context\)\.pushReplacement\([\s\S]*?ListScreen\(\)\),\s*\);\s*\}/g,
    `void _goToLevelList() {
    Navigator.of(context).pop(true);
  }`
  );
});

// 7. pattern_continue_scene.dart
processFile('pattern_continue_scene.dart', content => {
  return content.replace(
    /void _goToNext\(\) \{\s*Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const PatternFixScene\(\)\),\s*\);\s*\}/g,
    `void _goToNext() async {
    final res = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const PatternFixScene()),
    );
    if (res == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }`
  );
});

// 8. count_mango_scene.dart
processFile('count_mango_scene.dart', content => {
  return content.replace(
    /onPressed: \(\) => Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const MatchNumberBasketScene\(\)\),\s*\),/g,
    `onPressed: () async {
                    final res = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => const MatchNumberBasketScene()),
                    );
                    if (res == true && mounted) {
                      Navigator.of(context).pop(true);
                    }
                  },`
  );
});

// 9. build_shape_house_scene.dart
// User requested: "end the age 3-4 games after building the house"
processFile('build_shape_house_scene.dart', content => {
  return content.replace(
    /void _goToShapePuzzle\(\) \{\s*Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const ShapePuzzleScene\(\)\),\s*\);\s*\}/g,
    `void _goToShapePuzzle() {
    Navigator.of(context).pop(true);
  }`
  );
});

// 10. build_playground_shapes_scene.dart
// What does this push? Probably ShapeHuntScene?
// Actually, I should just grep to find out if it's ShapeHuntScene
// wait, I will do a dynamic replacement for whatever it pushes:
processFile('build_playground_shapes_scene.dart', content => {
  return content.replace(
    /void _goToNext\(\) \{\s*Navigator\.of\(context\)\.pushReplacement\(\s*MaterialPageRoute\(builder: \(\_\) => const (\w+Scene)\(\)\),\s*\);\s*\}/g,
    `void _goToNext() async {
    final res = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const $1()),
    );
    if (res == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }`
  );
});

// 11. age selection
processFile('numeracy_age_selection_screen.dart', content => {
  return content.replace(/pushReplacement/g, 'push');
});

console.log("Routing fixed.");
