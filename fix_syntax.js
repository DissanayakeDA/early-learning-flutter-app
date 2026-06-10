const fs = require('fs');
const path = require('path');

const dir = 'd:/early-learining/early-learning-flutter-app/lib/features/numeracy/screens';
const files = fs.readdirSync(dir).filter(f => f.endsWith('_scene.dart'));

for (const file of files) {
  let content = fs.readFileSync(path.join(dir, file), 'utf8');
  
  // Add missing GameBackButton import
  if (!content.includes('game_back_button.dart')) {
    // Insert after "import 'package:flutter/material.dart';"
    content = content.replace(/import 'package:flutter\/material\.dart';/, "import 'package:flutter/material.dart';\nimport '../widgets/game_back_button.dart';");
  }

  // Fix shape_puzzle_scene.dart syntax
  if (file === 'shape_puzzle_scene.dart') {
    // Look for the broken section
    const brokenPattern = /child: SharedNextButton\([\s\S]*?onPressed: \(\) => Navigator\.of\(context\)\.pop\(true\);\s*\}/;
    if (brokenPattern.test(content)) {
      content = content.replace(brokenPattern, 
`child: SharedNextButton(
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
        ),
      ],
    );
  }`);
    }
  }

  fs.writeFileSync(path.join(dir, file), content, 'utf8');
}
console.log('Syntax fixes applied.');
