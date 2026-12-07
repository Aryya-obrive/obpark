import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'Screens/splash/SplashScreen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.instance.initialize();
  } catch (error) {
    debugPrint('Firebase initialization failed: $error');
  }
  try {
    await dotenv.load(fileName: '.env');
  } catch (error) {
    // Local development may intentionally omit the ignored .env file.
    debugPrint('Optional .env file was not loaded: $error');
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  ));
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: NotificationService.navigatorKey,
      title: 'OBPARK',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Michroma',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        timePickerTheme: const TimePickerThemeData(
          hourMinuteTextStyle: TextStyle(
            fontSize: 36, // Reduced to prevent text wrap with wide Michroma font
          ),
        ),
      ),
      builder: (context, child) {
        return child!;
      },
      home: const SplashScreen(),
    );
  }
}


