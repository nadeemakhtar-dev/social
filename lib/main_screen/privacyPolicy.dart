import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                "Privacy Policy",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 8),

              Text("Last updated: March 8, 2026"),

              SizedBox(height: 20),

              Text(
                "Welcome to our messaging app. Your privacy is important to us. "
                "This Privacy Policy explains how we collect, use, and protect "
                "your information when you use our application.",
              ),

              SizedBox(height: 20),

              Text(
                "Information We Collect",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text("• Name, profile photo, and user ID"),
              Text("• Messages, images, videos, and files shared"),
              Text("• Device information and app usage data"),

              SizedBox(height: 20),

              Text(
                "How We Use Your Information",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text("• To deliver and sync messages"),
              Text("• Improve app performance and features"),
              Text("• Ensure security and prevent misuse"),

              SizedBox(height: 20),

              Text(
                "Message Privacy",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text(
                "Messages are only visible to the sender and the intended "
                "recipient(s). We do not sell or share your personal messages.",
              ),

              SizedBox(height: 20),

              Text(
                "Contact Us",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text(
                "If you have questions about this policy, contact us at:\n"
                "support@yourapp.com",
              ),

              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}