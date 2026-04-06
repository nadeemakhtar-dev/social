import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/global_methods.dart';

class GroupMembersCard extends StatelessWidget {
  const GroupMembersCard({
    super.key,
    required this.isAdmin,
    required this.groupProvider,
  });

  final bool isAdmin;
  final GroupProvider groupProvider;

  @override
  Widget build(BuildContext context) {

    final members = groupProvider.groupMembersList;

    return Card(
      elevation: 2,
      child: Column(
        children: [

          /// Loading state
          if (members.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: Colors.blue,
                  size: 20,
                ),
              ),
            )

          /// Members list
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: members.length,
              itemBuilder: (context, index) {

                final member = members[index];

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: userImageWidget(
                      imageURL: member.image,
                      radius: 40,
                      onTap: () {},
                    ),
                    title: Text(member.name),
                    subtitle: Text(
                      member.aboutMe,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    trailing: groupProvider.groupModel.adminsUIDs.contains(member.uid)
                        ? Icon(Icons.admin_panel_settings, color: Colors.blue[600])
                        : const SizedBox(),

                 onTap: () {
showGeneralDialog(
  context: context,
  barrierDismissible: true,
  barrierLabel: "member",
  barrierColor: Colors.black.withOpacity(0.4),
  transitionDuration: const Duration(milliseconds: 220),
  pageBuilder: (context, anim1, anim2) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 360,
            ),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 40,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                userImageWidget(
                  imageURL: member.image,
                  radius: 38,
                  onTap: () {},
                ),

                const SizedBox(height: 14),

                Text(
                  member.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 18),

                Divider(
                  thickness: 0.6,
                  color: theme.dividerColor.withOpacity(0.6),
                ),

                _modernActionTile(
                  context,
                  icon: Icons.person_2_outlined,
                  title: "View profile",
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      '/profileScreen',
                      arguments: member.uid,
                    );
                  },
                ),

                _modernActionTile(
                  context,
                  icon: Icons.notifications_off_outlined,
                  title: "Mute notifications",
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),

                if (isAdmin)
                  _modernActionTile(
                    context,
                    icon: Icons.remove_circle_outline,
                    title: "Remove from group",
                    isDestructive: true,
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  },
  transitionBuilder: (context, anim, secAnim, child) {
    return ScaleTransition(
      scale: CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutBack,
      ),
      child: FadeTransition(
        opacity: anim,
        child: child,
      ),
    );
  },
);
},
                    onLongPress: !isAdmin
                        ? null
                        : () {
                            showAnimatedDialog(
                              context: context,
                              title: 'Remove Member',
                              content: "Are you sure you want to remove ${member.name} from the group?",
                              textAction: 'Remove',
                              onActionTap: (value) {},
                            );
                          },
                  ),
                );
              },
              separatorBuilder: (context, index) {
                return Divider(
                  thickness: 1,
                  height: 1,
                  color: Colors.grey.shade300,
                  indent: 20,
                  endIndent: 20,
                );
              },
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
  bool isDestructive = false,
  
}) {
  final theme = Theme.of(context);

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: isDestructive
                ? theme.colorScheme.error
                : theme.iconTheme.color,
          ),
          const SizedBox(width: 14),
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isDestructive
                  ? theme.colorScheme.error
                  : null,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}
}