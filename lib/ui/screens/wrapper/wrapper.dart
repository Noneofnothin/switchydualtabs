import 'dart:developer';
import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/ui/screens/auth/login/login_screen.dart';
import 'package:chat_app/ui/screens/bottom_navigation/bottom_navigation_screen.dart';
import 'package:chat_app/ui/screens/other/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Wrapper extends StatelessWidget {
  final DatabaseService defaultDbService;
  final DatabaseService secondDbService;

  const Wrapper({
    super.key,
    required this.defaultDbService,
    required this.secondDbService,
  });

  @override
  Widget build(BuildContext context) {
    log("Wrapper Screen");

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text("Something went wrong!"));
        }

        if (user == null) {
          log("User logged out");
          return const LoginScreen();
        } else {
          log("User logged in");

          // Load user from the default database
          userProvider.loadUser(user.uid, dbService: defaultDbService);

          return BottomNavigationScreen(
            defaultDbService: defaultDbService,
            secondDbService: secondDbService,
          );
        }
      },
    );
  }
}
