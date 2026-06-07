import 'package:flutter_test/flutter_test.dart';

import 'package:early_learning_flutter_app/app/app.dart';

void main() {
  testWidgets('app renders Sinhala activity placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(const EarlyLearningApp());

    expect(find.text('සිංහල ක්‍රියාකාරකම'), findsOneWidget);
    expect(find.text('Flutter native activity screen placeholder.'), findsOneWidget);
  });
}
