import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Stack test', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        left: 10, top: 10, child: Text('Hello')
                      )
                    ]
                  )
                )
              )
            ]
          )
        )
      )
    ));
    expect(find.text('Hello'), findsOneWidget);
  });
}
