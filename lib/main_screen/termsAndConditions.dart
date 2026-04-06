import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                "Terms & Conditions",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 8),

              Text("Last updated: March 8, 2026"),

              SizedBox(height: 20),

              Text(
                "By using this messaging app, you agree to the following terms "
                "and conditions.",
              ),

              SizedBox(height: 20),

              Text(
                "Acceptable Use",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text("You agree not to:"),
              Text("• Harass or abuse other users"),
              Text("• Send spam or malicious content"),
              Text("• Share illegal content"),
              Text("• Attempt to disrupt the service"),

              SizedBox(height: 20),

              Text(
                "User Accounts",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text(
                "You are responsible for maintaining the confidentiality of "
                "your account and any activities under it.",
              ),

              SizedBox(height: 20),

              Text(
                "Service Availability",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text(
                "We aim to keep the service running smoothly but do not "
                "guarantee uninterrupted availability.",
              ),

              SizedBox(height: 20),

              Text(
                "Changes to Terms",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10),

              Text(
                "We may update these terms periodically. Continued use of the "
                "app means you accept the updated terms.",
              ),

              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}