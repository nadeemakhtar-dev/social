import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';

class GroupMembers extends StatelessWidget {
  const GroupMembers({super.key, required this.memberUIDs});

  final List<String> memberUIDs;

  @override
  Widget build(BuildContext context) {

    final groupProvider = context.watch<GroupProvider>();
    final authProvider = context.read<AuthenticationProvider>();

    final members = groupProvider.groupMembersList;

    if (members.isEmpty) {
      return const SizedBox(); // no loader in app bar
    }

    List<String> names = members.map((e) {
      return e.name == authProvider.userModel!.name ? "You" : e.name;
    }).toList();

    String getFormattedNames(List<String> names) {
      if (names.isEmpty) return "";

      if (names.length == 1) return names.first;

      if (names.length == 2) {
        return "${names[0]} and ${names[1]}";
      }

      return "${names.sublist(0, names.length - 1).join(', ')} and ${names.last}";
    }

    return Text(
      getFormattedNames(names),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w300,
      ),
    );
  }
}