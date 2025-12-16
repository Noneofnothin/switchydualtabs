import 'package:chat_app/core/constants/string.dart';
import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/ui/screens/bottom_navigation/bottom_navigation_viewmodel.dart';
import 'package:chat_app/ui/screens/bottom_navigation/chats_list/chats_list_screen.dart';
import 'package:chat_app/ui/screens/bottom_navigation/chats_list/chats_list_screen_work.dart';
import 'package:chat_app/ui/screens/bottom_navigation/profile/profile_screen.dart';
import 'package:chat_app/ui/screens/other/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

class BottomNavigationScreen extends StatelessWidget {
  final DatabaseService defaultDbService;
  final DatabaseService secondDbService;

  const BottomNavigationScreen({
    super.key,
    required this.defaultDbService,
    required this.secondDbService,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).user;

    // Dynamically create screens with the database services
    final List<Widget> screens = [
      ChatsListScreenWork(dbService: secondDbService), // ✅ second DB
      ChatsListScreen(dbService: defaultDbService),    // ✅ default DB
      const ProfileScreen(),
    ];

    const items = [
      BottomNavigationBarItem(
          label: "", icon: BottomNavButton(iconPath: homeIcon)),
      BottomNavigationBarItem(
          label: "", icon: BottomNavButton(iconPath: chatsIcon)),
      BottomNavigationBarItem(
          label: "", icon: BottomNavButton(iconPath: profileIcon)),
    ];

    return ChangeNotifierProvider(
      create: (context) => BottomNavigationViewmodel(),
      child: Consumer<BottomNavigationViewmodel>(builder: (context, model, _) {
        return currentUser == null
            ? const Center(child: CircularProgressIndicator())
            : Scaffold(
                body: screens[model.currentIndex],
                bottomNavigationBar: CustomNavBar(
                  onTap: model.setIndex,
                  items: items,
                ),
              );
      }),
    );
  }
}


class CustomNavBar extends StatelessWidget {
  const CustomNavBar({super.key, this.onTap, required this.items});

  final void Function(int)? onTap;
  final List<BottomNavigationBarItem> items;

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.only(
      topLeft: Radius.circular(30.0),
      topRight: Radius.circular(30.0),
    );

    return Container(
        decoration: const BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(color: Colors.black38, spreadRadius: 0, blurRadius: 10),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BottomNavigationBar(
            onTap: onTap,
            items: items,
          ),
        ));
  }
}

class BottomNavButton extends StatelessWidget {
  const BottomNavButton({super.key, required this.iconPath});
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Image.asset(
        iconPath,
        height: 35,
        width: 35,
      ),
    );
  }
}
