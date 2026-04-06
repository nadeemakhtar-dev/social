import 'dart:io';

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/app_bar_back_button.dart';
import 'package:social/widgets/cached_user_avatar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDarkMode = false;
  bool isThemeLoaded = false;


Future<void> getThemeMode() async {
  final savedThemeMode = await AdaptiveTheme.getThemeMode();

  setState(() {
    isDarkMode = savedThemeMode == AdaptiveThemeMode.dark;
    isThemeLoaded = true;
  });
}

  @override
  void initState() {
    super.initState();
        getThemeMode();
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: const Text("Logout"),
      content: const Text("Are you sure you want to logout?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () async {
              await context.read<AuthenticationProvider>().logout();

              Navigator.pushNamedAndRemoveUntil(
                context,
                Constants.loginScreen,
                (route) => false,
              );
          },
          child: const Text(
            "Logout",
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthenticationProvider>().userModel!;
    // final uid = ModalRoute.of(context)!.settings.arguments as String;
    final uid = currentUser.uid;

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text("Settings"),
      //   centerTitle: true,
      //   leading: AppBarBackButton(
      //     onPressed: () => Navigator.pop(context),
      //   ),
      // ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// PROFILE HEADER
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
             leading: CachedUserAvatar(
  user: currentUser,
  radius: 30,
),
              title: Text(
                currentUser.name ?? "User",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(currentUser.phoneNumber ?? ""),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
             onTap: () {
  Navigator.pushNamed(
    context,
    Constants.profileScreen,
    arguments: currentUser.uid,
  );
},
            ),
          ),

          const SizedBox(height: 20),

          /// GENERAL SETTINGS
          const Text(
            "General",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [

                /// DARK MODE
    //            isThemeLoaded
    // ? SwitchListTile(
    //     title: const Text("Dark Mode"),
    //     secondary: Icon(
    //       isDarkMode ? Icons.dark_mode : Icons.light_mode,
    //     ),
    //     value: isDarkMode,
    //     onChanged: (value) {
    //       setState(() => isDarkMode = value);

    //       if (value) {
    //         AdaptiveTheme.of(context).setDark();
    //       } else {
    //         AdaptiveTheme.of(context).setLight();
    //       }
    //     },
    //   )
    // : const SizedBox(
    //     height: 60,
    //     child: Center(
    //       child: CircularProgressIndicator(strokeWidth: 2),
    //     ),
    //   ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.person_4_outlined),
                  title: const Text("Avatar"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: const Text("Notifications"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// SUPPORT
          const Text(
            "Accounts",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [

                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: const Text("Account"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text("Privacy"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
                 const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.bubble_chart),
                  title: const Text("Chats"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          /// SUPPORT
          const Text(
            "Support",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [

                // ListTile(
                //   leading: const Icon(Icons.help_outline),
                //   title: const Text("Help Center"),
                //   trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                //   onTap: () {},
                // ),
                //  const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: const Text("Invite a friend"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    
                  },
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text("About App"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                     Navigator.of(context).pushNamed(Constants.aboutAppScreen);
                  },
                ),
                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text("Privacy Policy"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.of(context).pushNamed(Constants.privacyPolicyScreen);
                  },
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text("Terms & Conditions"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.of(context).pushNamed(Constants.termsAndConditionsScreen);
                  },
                ),

                Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  child: Material(
    color: Colors.redAccent.withOpacity(0.12),
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      // onTap: () => _showLogoutDialog(context),
      onTap: (){
        Navigator.of(context).pushNamed(Constants.logoutFeedBackScreen);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child:  Icon(
                Icons.move_down,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(width: 14),
             Expanded(
              child: Text(
                "Take a leave ",
                
                style: GoogleFonts.openSans(
                  fontSize: 16,
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.redAccent,
            ),
          ],
        ),
      ),
    ),
  ),
)
              ],
            ),
          ),

          const SizedBox(height: 60),

          // Divider(
          //   thickness: 1,
          //   color: Colors.grey,
          // )

          // /// LOGOUT
          // if (currentUser.uid == uid)
          //   Card(
          //     color: Colors.blue.shade50,
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(16),
          //     ),
          //     child: ListTile(
          //       leading:  Icon(Icons.logout, color: Colors.blue[600]),
          //       title: const Text(
          //         "Logout",
          //         style: TextStyle(color: Colors.blue),
          //       ),
          //       onTap: () async {
          //         showDialog(
          //           context: context,
          //           builder: (context) => AlertDialog(
          //             title: const Text("Logout"),
          //             content: const Text(
          //                 "Are you sure you want to logout?"),
          //             actions: [
          //               TextButton(
          //                 onPressed: () => Navigator.pop(context),
          //                 child: const Text("Cancel"),
          //               ),
          //               TextButton(
          //                 onPressed: () async {
          //                   await context
          //                       .read<AuthenticationProvider>()
          //                       .logout()
          //                       .whenComplete(() {
          //                     Navigator.pushNamedAndRemoveUntil(
          //                       context,
          //                       Constants.loginScreen,
          //                       (route) => false,
          //                     );
          //                   });
          //                 },
          //                 child: const Text("Logout"),
          //               ),
          //             ],
          //           ),
          //         );
          //       },
          //     ),
          //   ),
        ],
      ),
    );
  }
}


