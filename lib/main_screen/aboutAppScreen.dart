import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:social/utlities/assets_manager.dart';

class AboutAppScreen extends StatefulWidget {
  const AboutAppScreen({super.key});

  @override
  State<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends State<AboutAppScreen> {
  String version = "";

  @override
  void initState() {
    super.initState();
    getAppInfo();
  }

  Future<void> getAppInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      version = "${info.version} (${info.buildNumber})";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About App"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// APP ICON + NAME
              Center(
                child: Column(
                  children: [
                     SizedBox(
                      width: 100,
                      height: 100,
                      child: Image.asset(AssetsManager.appLogo)),
                    const SizedBox(height: 12),
                    const Text(
                      "Social",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Version $version",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// ABOUT DESCRIPTION
              const Text(
                "About",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "Social is a modern social messaging platform designed to "
                "help people connect, communicate, and share moments instantly. "
                "The app allows users to send messages, share media, react to "
                "conversations, and stay connected with friends and communities "
                "in a secure and reliable environment.",
                style: TextStyle(fontSize: 15, height: 1.5),
              ),

              const SizedBox(height: 24),

              /// FEATURES
              const Text(
                "Features",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text("• Real-time messaging"),
              const Text("• Media sharing (photos, videos, audio)"),
              const Text("• Message reactions and replies"),
              const Text("• Group conversations"),
              const Text("• Secure cloud synchronization"),

              const SizedBox(height: 24),

              /// LEGAL
              const Text(
                "Legal & Copyright",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "© 2026 Social. All rights reserved.\n\n"
                "All trademarks, logos, and brand names are the property "
                "of their respective owners. The use of this application "
                "is subject to the Terms & Conditions and Privacy Policy. "
                "Unauthorized reproduction or distribution of any part of "
                "this application may violate copyright laws.",
                style: TextStyle(height: 1.5),
              ),

              const SizedBox(height: 24),

              /// DISCLAIMER
              const Text(
                "Disclaimer",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "This application is provided \"as is\" without warranties "
                "of any kind. While we strive to ensure reliability and "
                "security, we do not guarantee uninterrupted service or "
                "error-free operation.",
                style: TextStyle(height: 1.5),
              ),

              const SizedBox(height: 30),

              /// FOOTER
              Center(
                child: Text(
                  "Made with ❤️ for better communication",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}