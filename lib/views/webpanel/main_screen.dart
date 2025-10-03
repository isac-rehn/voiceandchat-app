import 'package:chat_app/services/appwrite/appwrite_service.dart';
import 'package:chat_app/views/authentication/signin_screen.dart';
import 'package:chat_app/views/webpanel/allstates.dart';
import 'package:chat_app/views/webpanel/events.dart';
import 'package:chat_app/views/webpanel/login.dart';
import 'package:chat_app/views/webpanel/subscription_plan.dart';
import 'package:chat_app/views/webpanel/user_management.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  String selectedPage = "Users";

  Widget _getPage() {
    switch (selectedPage) {
      case "States":
        return StatesListScreen();
      case "Events":
        return EventsCrudScreen();
      case "Subscriptions":
        return SubscriptionPlansScreen();
      case "Users":
        return UserManagementScreen();
      default:
        return Center(child: Text("Users Page"));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            destinations: const [
              NavigationRailDestination(
                  icon: Icon(Icons.person), label: Text("Users")),
              NavigationRailDestination(
                  icon: Icon(Icons.map), label: Text("States")),
              NavigationRailDestination(
                  icon: Icon(Icons.event), label: Text("Events")),
              NavigationRailDestination(
                  icon: Icon(Icons.money), label: Text("Subscriptions")),
              NavigationRailDestination(
                  icon: Icon(Icons.logout), label: Text("Logout")),
            ],
            selectedIndex: [
              "Users",
              "States",
              "Events",
              "Subscriptions",
              "Logout"
            ].indexOf(selectedPage),
            onDestinationSelected: (index) {
              if (index == 4) {
                AppwriteService().logout();
                Get.offAll(() => ResponsiveLoginScreen());
              } else {
                setState(() {
                  selectedPage =
                      ["Users", "States", "Events", "Subscriptions"][index];
                });
              }
            },
          ),
          VerticalDivider(),
          Expanded(child: _getPage()),
        ],
      ),
    );
  }
}
