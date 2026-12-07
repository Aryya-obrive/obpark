import Flutter
import UIKit
import GoogleMaps
import FirebaseAuth
import FirebaseCore

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Configure Firebase before plugin registration
    if FirebaseApp.app() == nil {
      if let filePath = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
         let options = FirebaseOptions(contentsOfFile: filePath) {
        FirebaseApp.configure(options: options)
      } else {
        // Fallback: configure programmatically with project credentials so the app NEVER crashes at launch
        let options = FirebaseOptions(googleAppID: "1:264429038315:ios:a845d2a11e2b0cc3b56cae",
                                      gcmSenderID: "264429038315")
        options.apiKey = "AIzaSyCjNtAqHbTOySWekZVrD03fVPj9GMmj3HY"
        options.projectID = "obpark-21"
        options.bundleID = "obpark.app"
        options.storageBucket = "obpark-21.firebasestorage.app"
        options.clientID = "264429038315-oeqc3i5ef9t9h1l3to1vimuifulue8cl.apps.googleusercontent.com"
        FirebaseApp.configure(options: options)
      }
    }

    if let mapsKey = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String,
       !mapsKey.isEmpty,
       !mapsKey.hasPrefix("$(") {
      GMSServices.provideAPIKey(mapsKey)
    } else {
      GMSServices.provideAPIKey("AIzaSyBRS9DBQw2gzUr_D89d31ZAkGSDVB1kN_Y")
    }
    GeneratedPluginRegistrant.register(with: self)

    // Register for remote notifications so Firebase Phone Auth can receive
    // silent APNs pushes for device verification (required on real devices).
    UNUserNotificationCenter.current().delegate = self
    let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
    UNUserNotificationCenter.current().requestAuthorization(
      options: authOptions,
      completionHandler: { _, _ in }
    )
    application.registerForRemoteNotifications()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - APNs token forwarding (required for Firebase Phone Auth on iOS)
  // Firebase Phone Auth needs the APNs device token to send a silent push
  // to verify the device before dispatching the SMS OTP. Without explicitly
  // forwarding this token, verifyPhoneNumber hits an assertionFailure crash
  // (EXC_BREAKPOINT / SIGTRAP) when the token hasn't been received yet.
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    if FirebaseApp.app() != nil {
      Auth.auth().setAPNSToken(deviceToken, type: .unknown)
    }
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    // Log but don't crash — simulator doesn't support APNs
    print("[Firebase Phone Auth] APNs registration failed: \(error.localizedDescription)")
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }

  // Forward silent remote notifications to Firebase so Phone Auth can
  // complete device verification via the APNs silent push flow.
  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    if FirebaseApp.app() != nil && Auth.auth().canHandleNotification(userInfo) {
      completionHandler(.noData)
      return
    }
    super.application(
      application,
      didReceiveRemoteNotification: userInfo,
      fetchCompletionHandler: completionHandler
    )
  }

  // Forward custom URL schemes to Firebase (required for reCAPTCHA fallback
  // flow when APNs silent push is blocked by a carrier or MDM policy).
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if FirebaseApp.app() != nil && Auth.auth().canHandle(url) {
      return true
    }
    return super.application(app, open: url, options: options)
  }
}

