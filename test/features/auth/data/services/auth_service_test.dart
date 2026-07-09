import 'dart:convert';

import 'package:early_learning_flutter_app/features/auth/data/models/auth_models.dart';
import 'package:early_learning_flutter_app/features/auth/data/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(AuthService.clearCache);

  test('me restores the saved user when startup validation cannot reach API',
      () async {
    const savedUser = AuthUser(
      id: 'parent-1',
      name: 'Saved Parent',
      email: 'parent@example.com',
      role: 'PARENT',
      children: [
        ChildProfile(
          id: 'child-1',
          name: 'Kavish',
          gender: 'boy',
          age: 5,
          gradeLevel: 'NURSERY',
          preferredLanguage: 'si-LK',
        ),
      ],
    );
    SharedPreferences.setMockInitialValues({
      'auth.accessToken': 'saved-token',
      'auth.user': jsonEncode(savedUser.toJson()),
    });

    final service = AuthService(
      client: MockClient((request) async {
        throw http.ClientException('offline');
      }),
    );

    final user = await service.me();

    expect(user, isNotNull);
    expect(user!.id, savedUser.id);
    expect(user.children.single.id, 'child-1');
  });
}
