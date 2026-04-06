import 'package:flutter/material.dart';
import 'package:flutter_contacts/contact.dart';

class ContactPageScreen extends StatelessWidget {
  final Contact contact;

  const ContactPageScreen(this.contact, {super.key});

  @override
  Widget build(BuildContext context) {
    final phone = contact.phones.isNotEmpty
        ? contact.phones.first.number
        : '(none)';

    final email = contact.emails.isNotEmpty
        ? contact.emails.first.address
        : '(none)';

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(contact.displayName),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),

            /// Avatar
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                contact.displayName.isNotEmpty
                    ? contact.displayName[0].toUpperCase()
                    : "?",
                style: const TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),

            const SizedBox(height: 16),

            /// Name
            Text(
              contact.displayName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            /// Contact Info Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text("First Name"),
                      subtitle: Text(
                        contact.name.first.isNotEmpty
                            ? contact.name.first
                            : "(none)",
                      ),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text("Last Name"),
                      subtitle: Text(
                        contact.name.last.isNotEmpty
                            ? contact.name.last
                            : "(none)",
                      ),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text("Phone"),
                      subtitle: Text(phone),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text("Email"),
                      subtitle: Text(email),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// Action Buttons
          
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.message),
                        label: const Text("Message"),
                      ),

                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.call),
                        label: const Text("Call"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  /// Invite Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // invite logic
                      },
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text("Invite to Social"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
     
    );
  }
}
