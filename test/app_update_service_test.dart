import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/Screens/splash/ForceUpdateScreen.dart';
import 'package:ob_park/services/app_update_service.dart';

void main() {
  group('AppUpdateService version checks', () {
    test('detects outdated build number when minBuildNumber > 0', () {
      expect(
        AppUpdateService.shouldForceUpdate(
          currentBuildNumber: 50,
          currentVersion: '0.1.38',
          minBuildNumber: 52,
          minVersion: '',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.shouldForceUpdate(
          currentBuildNumber: 52,
          currentVersion: '0.1.40',
          minBuildNumber: 52,
          minVersion: '',
        ),
        isFalse,
      );
    });

    test('detects outdated semantic version string', () {
      expect(
        AppUpdateService.shouldForceUpdate(
          currentBuildNumber: 50,
          currentVersion: '0.1.38',
          minBuildNumber: 0,
          minVersion: '0.1.40',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.shouldForceUpdate(
          currentBuildNumber: 52,
          currentVersion: '0.1.40',
          minBuildNumber: 0,
          minVersion: '0.1.40',
        ),
        isFalse,
      );
    });

    test('does not block when both Remote Config minimums are unset', () {
      expect(
        AppUpdateService.shouldForceUpdate(
          currentBuildNumber: 50,
          currentVersion: '0.1.38',
          minBuildNumber: 0,
          minVersion: '',
        ),
        isFalse,
      );
    });
  });

  testWidgets('ForceUpdateScreen renders non-dismissible update prompt',
      (tester) async {
    const info = AppUpdateInfo(
      title: 'Update Required',
      message: 'Please update OBPARK to continue.',
      storeUrl: 'https://play.google.com/store/apps/details?id=obpark.app',
      currentVersion: '0.1.38 (50)',
      requiredVersionLabel: '0.1.40 (52)',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: ForceUpdateScreen(info: info),
      ),
    );

    expect(find.text('Update Required'), findsOneWidget);
    expect(find.text('Please update OBPARK to continue.'), findsOneWidget);
    expect(find.text('0.1.38 (50)'), findsOneWidget);
    expect(find.text('0.1.40 (52)'), findsOneWidget);
    expect(find.text('Update Now'), findsOneWidget);

    final popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);
  });
}
