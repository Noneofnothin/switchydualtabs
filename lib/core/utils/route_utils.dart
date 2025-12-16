import 'package:chat_app/core/constants/string.dart';
import 'package:chat_app/core/models/user_model.dart';
import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/ui/screens/auth/login/login_screen.dart';
import 'package:chat_app/ui/screens/auth/signup/signup_screen.dart';
import 'package:chat_app/ui/screens/bottom_navigation/chats_list/chat_room/chat_screen.dart';
import 'package:chat_app/ui/screens/bottom_navigation/chats_list/chat_room/chat_room_work/chat_screen_work.dart';
import 'package:chat_app/ui/screens/splash/splash_screen.dart';
import 'package:chat_app/ui/screens/wrapper/wrapper.dart';
import 'package:flutter/material.dart';

class RouteUtils {
  static late DatabaseService defaultDbService;
  static late DatabaseService secondDbService;

  // Set the database services from main
  static void setDatabaseServices({
    required DatabaseService defaultDb,
    required DatabaseService secondDb,
  }) {
    defaultDbService = defaultDb;
    secondDbService = secondDb;
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case signup:
        return MaterialPageRoute(
          builder: (context) => SignupScreen(
            defaultDbService: defaultDbService,
            secondDbService: secondDbService,
          ),
        );
      case login:
        return MaterialPageRoute(builder: (context) => const LoginScreen());
      case wrapper:
        return MaterialPageRoute(
          builder: (context) => Wrapper(
            defaultDbService: defaultDbService,
            secondDbService: secondDbService,
          ),
        );
      case chatRoom:
        return MaterialPageRoute(
          builder: (context) => ChatScreen(
            receiver: args as UserModel,
          ),
        );
      case chatRoomWork: // ✅ Added route for Work chat screen
        return MaterialPageRoute(
          builder: (context) => ChatScreenWork(
            receiver: args as UserModel,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text("No Route Found")),
          ),
        );
    }
  }
}
