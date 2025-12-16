import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/core/utils/route_utils.dart';
import 'package:chat_app/firebase_options.dart';
import 'package:chat_app/firebase_options_second.dart';
import 'package:chat_app/ui/screens/other/user_provider.dart';
import 'package:chat_app/ui/screens/splash/splash_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

late final DatabaseService defaultDbService;
late final DatabaseService secondDbService;
late final FirebaseApp secondApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize default Firebase app
  try {
    Firebase.app();
  } catch (_) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // Initialize second Firebase app
  try {
    secondApp = Firebase.app('SwitclyWork');
  } catch (_) {
    secondApp = await Firebase.initializeApp(
      name: 'SwitclyWork',
      options: SecondFirebaseOptions.currentPlatform,
    );
  }

  // Initialize DatabaseService instances
  defaultDbService = DatabaseService(); // default app
  secondDbService = DatabaseService(
    fire: FirebaseFirestore.instanceFor(app: secondApp),
  ); // second app

  // Set DB services in RouteUtils
  RouteUtils.setDatabaseServices(
    defaultDb: defaultDbService,
    secondDb: secondDbService,
  );

  runApp(ChatApp(
    defaultDbService: defaultDbService,
    secondDbService: secondDbService,
  ));
}

class ChatApp extends StatelessWidget {
  final DatabaseService defaultDbService;
  final DatabaseService secondDbService;

  const ChatApp({
    super.key,
    required this.defaultDbService,
    required this.secondDbService,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      builder: (context, child) => MultiProvider(
        providers: [
          Provider<DatabaseService>.value(value: defaultDbService),
          Provider<DatabaseService>.value(value: secondDbService),
          ChangeNotifierProvider(
            create: (context) => UserProvider(defaultDbService),
          ),
        ],
        child: MaterialApp(
          onGenerateRoute: RouteUtils.onGenerateRoute,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
