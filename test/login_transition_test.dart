import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ob_park/Screens/login/LoginSuccessTransitionScreen.dart';
import 'package:ob_park/Screens/profile/ProfileScreen.dart';
import 'package:ob_park/providers/user_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'LoginSuccessTransitionScreen animates ignition crest and auto-transitions to destination',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: LoginSuccessTransitionScreen(
              transitionDelay: const Duration(milliseconds: 200),
              destinationBuilder: (_) => const Scaffold(
                body: Center(child: Text('Home Reached')),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Welcome to OBPARK'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(find.text('Home Reached'), findsOneWidget);
    },
  );

  testWidgets(
    'Invalidating userProvider does not throw LateInitializationError',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(userProvider);
      container.invalidate(userProvider);
      expect(() => container.read(userProvider), returnsNormally);
    },
  );

  testWidgets(
    'ProfileScreen Log Out card expands downwards inline without popup',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final logOutFinder = find.text('Log Out');
      await tester.ensureVisible(logOutFinder);
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to logout?'), findsNothing);

      await tester.tap(logOutFinder);
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to logout?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Yes Logout'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to logout?'), findsNothing);
    },
  );
}
