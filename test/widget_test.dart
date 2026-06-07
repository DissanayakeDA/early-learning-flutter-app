import 'package:flutter_test/flutter_test.dart';

import 'package:early_learning_flutter_app/app/app.dart';

void main() {
  testWidgets('app renders Sinhala story lab', (WidgetTester tester) async {
    await tester.pumpWidget(const EarlyLearningApp());

    expect(find.text('කතා මිතුරා'), findsOneWidget);
    expect(find.text('අත් සෝදන්න අමතක වූ බිනු'), findsOneWidget);
    expect(find.text('සවන් දෙමු'), findsOneWidget);
  });
}
