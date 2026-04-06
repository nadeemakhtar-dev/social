import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/contact.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/main_screen/contactPageScreen.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/widgets/friend_widget.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  List<Contact> phoneContacts = [];
  Set<String> contactNumbers = {};
  bool contactsLoaded = false;

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  /// LOAD CONTACTS WITH CACHE
  Future<void> loadContacts() async {
    /// USE MEMORY CACHE
    if (ContactCache.cachedContacts != null) {
      phoneContacts = ContactCache.cachedContacts!;
      contactNumbers = ContactCache.cachedNumbers!;
      contactsLoaded = true;

      if (mounted) setState(() {});
      return;
    }

    /// PERMISSION
    if (!await FlutterContacts.requestPermission(readonly: true)) {
      contactsLoaded = true;
      if (mounted) setState(() {});
      return;
    }

    final contacts = await FlutterContacts.getContacts(withProperties: true);

    List<Contact> tempContacts = [];
    Set<String> numbers = {};

    for (var contact in contacts) {
      if (contact.phones.isEmpty) continue;

      for (var phone in contact.phones) {
        numbers.add(cleanPhone(phone.number));
      }

      tempContacts.add(contact);
    }

    /// SAVE CACHE
    ContactCache.cachedContacts = tempContacts;
    ContactCache.cachedNumbers = numbers;

    phoneContacts = tempContacts;
    contactNumbers = numbers;
    contactsLoaded = true;

    if (mounted) setState(() {});
  }

  /// CLEAN PHONE NUMBER
  String cleanPhone(String phone) {
    phone = phone
        .replaceAll(" ", "")
        .replaceAll("-", "")
        .replaceAll("(", "")
        .replaceAll(")", "");

    if (phone.startsWith("+91")) {
      phone = phone.substring(3);
    }

    return phone;
  }

 @override
Widget build(BuildContext context) {
  final auth = context.watch<AuthenticationProvider>();
  final currentUser = auth.userModel;

  final isDark = Theme.of(context).brightness == Brightness.dark;

  /// LOADING CONTACTS FIRST
  if (!contactsLoaded) {
    return Scaffold(
      body: Center(
        child: LoadingAnimationWidget.staggeredDotsWave(
          color: Theme.of(context).primaryColor,
          size: 30,
        ),
      ),
    );
  }

  /// USER NOT READY
  if (currentUser == null) {
    return const Scaffold(
      body: Center(child: Text("Loading user...")),
    );
  }

  return Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          /// SEARCH BAR
          // Padding(
          //   padding: const EdgeInsets.all(8),
          //   child: CupertinoSearchTextField(
          //     placeholder: "Search people",
          //     prefixIcon: const Icon(CupertinoIcons.search),
          //   ),
          // ),
      
          Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 24),
      
        const Text(
          "New Chat",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      
      
      ],
        ),
      ),
      
        Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: CupertinoSearchTextField(
      backgroundColor: Colors.grey[300],
      placeholder: "Search name or number",
        ),
      ),
      
      
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: auth.getAllUsersStream(userID: currentUser.uid),
              builder: (context, snapshot) {
      
                /// FIRESTORE LOADING
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: LoadingAnimationWidget.staggeredDotsWave(
                      color: Theme.of(context).primaryColor,
                      size: 30,
                    ),
                  );
                }
      
                if (snapshot.hasError) {
                  return const Center(child: Text("Something went wrong"));
                }
      
                final docs = snapshot.data!.docs;
      
                List<UserModel> appContacts = [];
                List<Contact> otherContacts = [];
      
                /// MATCH APP USERS WITH PHONE CONTACTS
                for (var doc in docs) {
                  final user =
                      UserModel.fromMap(doc.data() as Map<String, dynamic>);
      
                  String phone = cleanPhone(user.phoneNumber);
      
                  if (contactNumbers.contains(phone)) {
                    appContacts.add(user);
                  }
                }
      
                /// FIND NON APP CONTACTS
                for (var contact in phoneContacts) {
                  String phone = contact.phones.isNotEmpty
                      ? cleanPhone(contact.phones.first.number)
                      : "";
      
                  bool exists = appContacts.any(
                    (u) => cleanPhone(u.phoneNumber) == phone,
                  );
      
                  if (!exists) {
                    otherContacts.add(contact);
                  }
                }
      
                return ListView( 
                  physics: BouncingScrollPhysics(),
      
                  children: [
      
                    buildTopActions(isDark),
                    if (appContacts.isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          "On Social",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
      
                    ...appContacts.map(
                      (user) => FriendWidget(
                        friend: user,
                        viewType: FriendViewType.allUsers,
                      ),
                    ),
      
                    if (otherContacts.isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          "Invite to Social",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
      
                    ...otherContacts.map(
                      (contact) => whatsappInviteTile(contact)
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
      
  
  
  );
}

Widget buildTopActions(bool isDark) {
  return Column(
    children: [
      actionTile(Icons.group, "New Group",isDark),
      actionTile(Icons.person_add, "New Contact",isDark),
      actionTile(Icons.groups, "New Community",isDark),
    ],
  );
}

Widget actionTile(IconData icon, String title,bool isDark) {
  return ListTile(
    leading: CircleAvatar(
      backgroundColor: isDark ? Colors.white.withOpacity(0.15) :  Colors.black12,
      child: Icon(icon, color: Theme.of(context).colorScheme.primary),
    ),
    title: Text(title),
    onTap: () {},
  );
}

Widget sectionTitle(String text) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade600,
      ),
    ),
  );
}

Widget whatsappUserTile(UserModel user) {
  return InkWell(
    onTap: () {},
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            child: const Icon(Icons.person, color: Colors.white),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Hey there! I'm using Social",
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).textTheme.bodySmall!.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget whatsappInviteTile(Contact contact) {
  final theme = Theme.of(context);

  return InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ContactPageScreen(contact),
        ),
      );
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            child: const Icon(Icons.person, color: Colors.white),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.displayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  contact.phones.isNotEmpty
                      ? contact.phones.first.number
                      : "",
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).textTheme.bodySmall!.color,
                  ),
                ),
              ],
            ),
          ),

          /// WhatsApp-style button
          TextButton(
            onPressed: () {},
            child: const Text("INVITE"),
          ),
        ],
      ),
    ),
  );
}
}

/// SIMPLE MEMORY CACHE
class ContactCache {
  static List<Contact>? cachedContacts;
  static Set<String>? cachedNumbers;
}