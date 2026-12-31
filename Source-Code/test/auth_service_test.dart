import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordwise/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AuthService', () {
    final auth = AuthService();

    test('registers a new account and rejects duplicate email', () async {
      final first = await auth.register(
        name: 'Alex Rivera',
        email: 'Alex@WordWise.app',
        password: 'password123',
      );
      expect(first.success, isTrue);
      expect(first.profile?.name, 'Alex Rivera');
      expect(first.profile?.email, 'alex@wordwise.app');

      final duplicate = await auth.register(
        name: 'Alex Two',
        email: 'alex@wordwise.app',
        password: 'password456',
      );
      expect(duplicate.success, isFalse);
      expect(duplicate.errorMessage, contains('already exists'));
    });

    test('verifies password on login and rejects wrong password or unknown email', () async {
      await auth.register(
        name: 'Maya Patel',
        email: 'maya@wordwise.app',
        password: 'correctPassword',
      );

      final unknown = await auth.login(
        email: 'nobody@wordwise.app',
        password: 'correctPassword',
      );
      expect(unknown.success, isFalse);
      expect(unknown.errorMessage, contains('No account found'));

      final wrongPass = await auth.login(
        email: 'maya@wordwise.app',
        password: 'wrongPassword',
      );
      expect(wrongPass.success, isFalse);
      expect(wrongPass.errorMessage, contains('Incorrect password'));

      final valid = await auth.login(
        email: 'MAYA@wordwise.app',
        password: 'correctPassword',
      );
      expect(valid.success, isTrue);
      expect(valid.profile?.name, 'Maya Patel');
    });
  });
}
