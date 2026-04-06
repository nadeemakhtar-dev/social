import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';

class LogoutFeedBackScreen extends StatefulWidget {
  const LogoutFeedBackScreen({super.key});

  @override
  State<LogoutFeedBackScreen> createState() => _LogoutFeedBackScreenState();
}

class _LogoutFeedBackScreenState extends State<LogoutFeedBackScreen> {
  final TextEditingController feedbackController = TextEditingController();
  String? selectedReason;
  bool isLoading = false;
  final List reasons = [
    "I need a break",
    "Privacy concerns",
    "Too many notifications",
    "App is not useful",
    "Found a better alternative",
    "Technical issues / bugs",
    "Other",
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

void submitLogOut() async {
  if (selectedReason == null) {
    showSnackBar(context, "Select a reason first");
    return;
  }

  final auth = context.read<AuthenticationProvider>();

  /// 🔥 Psychological Interception Logic
  if (selectedReason == "Too many notifications") {
    showNotificationSuggestionDialog();
    return;
  }

  if (selectedReason == "I need a break") {
    showDisableDialog();
    return;
  }

  if (selectedReason == "Technical issues / bugs") {
    showSupportDialog();
    return;
  }

  setState(() => isLoading = true);

  try {
    await auth.saveLogoutFeedback(
      reason: selectedReason!,
      feedback: feedbackController.text.trim(),
    );

    await auth.logout();

    Navigator.pushNamedAndRemoveUntil(
      context,
      Constants.loginScreen,
      (route) => false,
    );
  } catch (e) {
    showSnackBar(context, e.toString());
  } finally {
    setState(() => isLoading = false);
  }
}

void showNotificationSuggestionDialog() {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Too many notifications?"),
        content: const Text(
          "You can turn off notifications instead of logging out.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Still logout"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              /// TODO → open notification settings screen
              /// or disable notifications in firestore

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Notifications disabled")),
              );
            },
            child: const Text("Turn off notifications"),
          ),
        ],
      );
    },
  );
}

void showSupportDialog() {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Facing issues?"),
        content: const Text(
          "Let us help you fix the problem before you leave.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              submitRealLogout(); // proceed logout
            },
            child: const Text("Logout anyway"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              /// TODO → navigate to support chat
              /// Navigator.pushNamed(context, Constants.supportScreen);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Support contacted")),
              );
            },
            child: const Text("Contact Support"),
          ),
        ],
      );
    },
  );
}

Future<void> submitRealLogout() async {
  setState(() => isLoading = true);

  try {
    final auth = context.read<AuthenticationProvider>();

    await auth.saveLogoutFeedback(
      reason: selectedReason!,
      feedback: feedbackController.text.trim(),
    );

    await auth.logout();

    Navigator.pushNamedAndRemoveUntil(
      context,
      Constants.loginScreen,
      (route) => false,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Logout failed: $e")),
    );
  } finally {
    setState(() => isLoading = false);
  }
}

  void showDeleteProfileDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete Account"),
          content: Text(
            "This action is permanent and can't be undone ",
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                //Delete Account Logic
              },
              child: Text("Delete",style: TextStyle(color: Colors.red),),
            ),
          ],
        );
      },
    );
  }

  void showDisableDialog(){
    showDialog(
      context: context,
      builder: (context){
        return AlertDialog(
          title: const Text("Disable Account"),
      content: const Text(
            "Your account will be hidden until you login again.",
    textAlign: TextAlign.center,
        ),
      actions: [
  TextButton(
    child: const Text("Cancel"),
          onPressed: () => Navigator.pop(context),
            ),
    TextButton(
        child: const Text("Disable"),
  onPressed: () async {
                  await context
                      .read<AuthenticationProvider>()
                      .logout()
                      .whenComplete(() {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      Constants.loginScreen,
                      (route) => false,
                    );
                  });
                },              ),
          ],



        );
      }
    );
  }


  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

 @override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final color = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;

  return Scaffold(
    backgroundColor: theme.scaffoldBackgroundColor,
    appBar: AppBar(
      elevation: 0,
      centerTitle: true,
      title: Text(
        "Before you leave",
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    body: Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            children: [

              /// HERO
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: isDark
                        ? [
                            color.primary.withOpacity(.15),
                            Colors.transparent
                          ]
                        : [
                            color.primary.withOpacity(.08),
                            Colors.transparent
                          ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Taking a break?",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Help us make the experience better for you.",
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              /// REASONS
              Text(
                "Why are you leaving?",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 14),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: reasons.map((reason) {
                  final selected = selectedReason == reason;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedReason = reason;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: selected
                            ? color.primary
                            : theme.cardColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.04),
                            blurRadius: 10,
                          )
                        ],
                      ),
                      child: Text(
                        reason,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : theme.textTheme.bodyMedium?.color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              /// FEEDBACK
              Text(
                "Tell us more (optional)",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: theme.cardColor,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: feedbackController,
                  maxLines: 4,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: "Your feedback matters...",
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Divider(color: theme.dividerColor),

              const SizedBox(height: 20),

              /// ACCOUNT ACTIONS
              Text(
                "Account",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 14),

              _modernActionTile(
                context,
                icon: Icons.pause_circle_outline,
                title: "Disable temporarily",
                onTap: showDisableDialog,
              ),

              const SizedBox(height: 10),

              _modernActionTile(
                context,
                icon: Icons.delete_outline,
                title: "Delete permanently",
                onTap: showDeleteProfileDialog,
                danger: true,
              ),
            ],
          ),
        ),

        /// CTA
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              height: 56,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitLogOut,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? LoadingAnimationWidget.staggeredDotsWave(
                        color: Colors.white,
                        size: 22,
                      )
                    :  Text(
                        "Continue",
                        style: GoogleFonts.openSans(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _modernActionTile(
  BuildContext context, {
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  bool danger = false,
}) {
  final theme = Theme.of(context);
  final color = theme.colorScheme;

  return Material(
    color: theme.cardColor,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon,
                color: danger ? color.error : color.primary),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: danger ? color.error : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


}
