import 'package:flutter/material.dart';
import 'package:social/authentication/landing_screen.dart';
import 'package:social/authentication/login_screen.dart';
import 'package:social/authentication/otp_screen.dart';
import 'package:social/authentication/user_information_screen.dart';
import 'package:social/main_screen/aboutAppScreen.dart';
import 'package:social/main_screen/chat_screen.dart';
import 'package:social/main_screen/friend_requests_screen.dart';
import 'package:social/main_screen/friends_screen.dart';
import 'package:social/main_screen/group_information_screen.dart';
import 'package:social/main_screen/group_settings_screen.dart';
import 'package:social/main_screen/home_screen.dart';
import 'package:social/main_screen/logoutFeedbackScreen.dart';
import 'package:social/main_screen/privacyPolicy.dart';
import 'package:social/main_screen/profile_screen.dart';
import 'package:social/main_screen/settings_screen.dart';
import 'package:social/main_screen/termsAndConditions.dart';
import 'package:social/main_screen/testingScreens/flutter_contacts_example.dart';
import 'package:social/utlities/Constants.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    Constants.landingScreen: (context) => LandingScreen(),
    Constants.loginScreen: (context) => const LoginScreen(),
    Constants.otpScreen: (context) => const OTPScreen(),
    Constants.userInformationScreen: (context) => const UserInformationScreen(),
    Constants.homeScreen: (context) => const HomeScreen(),
    Constants.profileScreen: (context) => const ProfileScreen(),
    Constants.settingsScreen: (context) => const SettingsScreen(),
    Constants.friendRequestsScreen: (context) => FriendRequestScreen(),
    Constants.friendsScreen: (context) => FriendsScreen(),
    Constants.chatScreen: (context) => ChatScreen(),
    Constants.groupSettingsScreen: (context) => GroupSettingsScreen(),
    Constants.groupInformationScreen: (context) => GroupInformationScreen(),
    Constants.privacyPolicyScreen: (context) => PrivacyPolicyScreen(),
    Constants.termsAndConditionsScreen: (context) => TermsConditionsScreen(),
    Constants.aboutAppScreen: (context) => AboutAppScreen(),
    Constants.flutter_contacts_example: (context) => FlutterContactsExample(),
    Constants.logoutFeedBackScreen: (context) => LogoutFeedBackScreen(),
  };
}