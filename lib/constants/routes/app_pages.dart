import 'package:chat_app/constants/events_details.dart';
import 'package:chat_app/constants/routes/app_routes.dart';
import 'package:chat_app/views/authentication/signin_screen.dart';
import 'package:chat_app/views/authentication/forgot_password.dart';
import 'package:chat_app/views/authentication/signup_screen.dart';
import 'package:chat_app/views/authentication/signup_sucess.dart';
import 'package:chat_app/views/main/live_screen.dart';
import 'package:chat_app/views/main/event_screen.dart';
import 'package:chat_app/views/main/leaderboard_screen.dart';
import 'package:chat_app/views/main/chat_screen.dart';
import 'package:chat_app/views/main/notication_screen.dart';
import 'package:chat_app/views/main/private_chat_screen.dart';

import 'package:chat_app/views/main/profile_page.dart';
import 'package:chat_app/views/main/profile_screen2.dart';
import 'package:chat_app/views/main/socialfeeds_screen.dart';
import 'package:chat_app/views/main/subscription_screen.dart';
import 'package:chat_app/views/onbaording/onbaording_screen.dart';
import 'package:chat_app/views/webpanel/login.dart';
import 'package:get/get.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.loginWeb,
      page: () => ResponsiveLoginScreen(),
    ),
    GetPage(
      name: AppRoutes.onBoardingScreen,
      page: () => OnboardingScreen(),
    ),
    GetPage(
      name: AppRoutes.signUpScreen,
      page: () => SignUpScreen(),
    ),
    GetPage(
      name: AppRoutes.signUpSucess,
      page: () => SignupSucess(),
    ),
    GetPage(
      name: AppRoutes.signInScreen,
      page: () => SigninScreen(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => ForgotPassword(),
    ),
    GetPage(
      name: AppRoutes.profilePage,
      page: () => ProfilePage(),
    ),
    GetPage(
      name: AppRoutes.liveScreen,
      page: () => LiveScreen(),
    ),
    GetPage(
      name: AppRoutes.chatScreen,
      page: () => ChatScreen(),
    ),
    GetPage(
      name: AppRoutes.eventScreen,
      page: () => EventScreen(),
    ),
    GetPage(
      name: AppRoutes.eventDetailScreen,
      page: () => EventDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.subscriptionScreen,
      page: () => SubscriptionScreen(),
    ),
    GetPage(
      name: AppRoutes.laderboardScreen,
      page: () => LeaderboardScreen(),
    ),
    GetPage(
      name: AppRoutes.privateChatScreen,
      page: () => PrivateChatScreen(),
    ),
    GetPage(
      name: AppRoutes.notificationScreen,
      page: () => NotificationScreen(),
    ),
    GetPage(
      name: AppRoutes.profileScreen2,
      page: () => ProfileScreen2(),
    ),
    GetPage(
      name: AppRoutes.socialFeedScreen,
      page: () => SocialFeedScreen(),
    ),
  ];
}
