import 'package:flutter_test/flutter_test.dart';
import 'package:controller_android/providers/auth_provider.dart';

void main() {
  test('starts signed out', () {
    final auth = AuthProvider();
    expect(auth.isSignedIn, isFalse);
    expect(auth.role, isNull);
  });
}