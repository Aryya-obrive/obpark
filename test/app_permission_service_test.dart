import 'package:flutter_test/flutter_test.dart';
import 'package:ob_park/services/app_permission_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('initialPermissions includes location, camera, microphone, notification',
      () {
    expect(
      AppPermissionService.initialPermissions,
      containsAll(<Permission>[
        Permission.locationWhenInUse,
        Permission.camera,
        Permission.microphone,
        Permission.notification,
      ]),
    );
  });

  test('requestAllInitialPermissionsOnce marks flag in SharedPreferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    await AppPermissionService.instance.requestAllInitialPermissionsOnce();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('has_requested_initial_permissions_v1'), isTrue);
  });
}
