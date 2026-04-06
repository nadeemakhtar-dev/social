import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/assets_manager.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {

  @override
  void initState() {
    super.initState();

    /// wait one frame before context usage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAuthenticationState();
    });
  }
@override
Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final primary = theme.colorScheme.primary;

  return Scaffold(
    backgroundColor: theme.colorScheme.background,

    body: Stack(
      children: [

        /// SUBTLE THEME-AWARE BACKGROUND
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      const Color(0xff0F172A),
                      const Color(0xff111827),
                    ]
                  : [
                      const Color(0xffF8FAFC),
                      const Color(0xffEEF2FF),
                    ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        /// CENTER CONTENT
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// LOGO (no container)
              Image.asset(
                isDark ? AssetsManager.appLogo : AssetsManager.appLogo,
                height: 120,
              ),

              const SizedBox(height: 30),

              /// APP NAME
              Text(
                "Social",
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: isDark
                      ? Colors.white
                      : Colors.black87,
                ),
              ),

              const SizedBox(height: 10),

              /// TAGLINE
              Text(
                "Connect • Chat • Share",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? Colors.white70
                      : Colors.black54,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),

        /// BOTTOM LOADER
        Positioned(
          bottom: 70,
          left: 0,
          right: 0,
          child: Column(
            children: [

              LoadingAnimationWidget.fourRotatingDots(
                color: primary,
                size: 30,
              ),

              // const SizedBox(height: 14),

              // Text(
              //   "Loading...",
              //   style: theme.textTheme.bodySmall?.copyWith(
              //     color: isDark
              //         ? Colors.white60
              //         : Colors.black45,
              //   ),
              // ),
            ],
          ),
        ),
      ],
    ),
  );
}
  // void checkAuthenticationState() async {

  //   final authProvider =
  //       context.read<AuthenticationProvider>();

  //   bool isAuthenticated =
  //       await authProvider.checkAuthenticationState();

  //   navigate(isAuthenticated: isAuthenticated);
  // }

  void checkAuthenticationState() async {
  final authProvider = context.read<AuthenticationProvider>();

  final start = DateTime.now();

  bool isAuthenticated =
      await authProvider.checkAuthenticationState();

  final end = DateTime.now();
  final diff = end.difference(start);

  /// minimum splash duration = 2 sec
  if (diff.inMilliseconds < 2000) {
    await Future.delayed(
      Duration(milliseconds: 2000 - diff.inMilliseconds),
    );
  }

  navigate(isAuthenticated: isAuthenticated);
}

  void navigate({
    required bool isAuthenticated,
  }) {

    if (isAuthenticated) {

      Navigator.pushReplacementNamed(
          context,
          Constants.homeScreen);

    } else {

      Navigator.pushReplacementNamed(
          context,
          Constants.loginScreen);
    }
  }
}