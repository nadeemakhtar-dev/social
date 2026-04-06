import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/main_screen/private_group_screen.dart';
import 'package:social/main_screen/public_group_screen.dart';
import 'package:social/models/group_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/widgets/chat_message_widget.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthenticationProvider>().userModel!.uid;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Groups"),
      ),
      body: StreamBuilder<List<GroupModel>>(
        stream: context.read<GroupProvider>().getPrivateGroupsStream(userID: uid),
        builder: (context, privateSnap) {

          if (privateSnap.connectionState == ConnectionState.waiting) {
            return  Center(child: LoadingAnimationWidget.staggeredDotsWave(
              color: Colors.blue,
              size: 20
            ));
          }

          return StreamBuilder<List<GroupModel>>(
            stream: context.read<GroupProvider>().getPublicGroupsStream(userID: uid),
            builder: (context, publicSnap) {

              if (publicSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final privateGroups = privateSnap.data ?? [];
              final publicGroups = publicSnap.data ?? [];

              final allGroups = [
                ...privateGroups.map((g) => {"group": g, "type": "private"}),
                ...publicGroups.map((g) => {"group": g, "type": "public"}),
              ];

              if (allGroups.isEmpty) {
                return const Center(child: Text("No groups found"));
              }

              return ListView.builder(
                itemCount: allGroups.length,
                itemBuilder: (context, index) {
                  final groupModel = allGroups[index]["group"] as GroupModel;
                  final String type = allGroups[index]["type"] as String;

                  return ChatMessageWidget(
                    group: groupModel,
                    isGroup: true,
                    isMuted: false,
                    onTap: () {
                      context.read<GroupProvider>()
                          .setGroupModel(groupModel: groupModel)
                          .whenComplete(() {
                        Navigator.pushNamed(
                          context,
                          Constants.chatScreen,
                          arguments: {
                            Constants.contactUID: groupModel.groupID,
                            Constants.contactName: groupModel.groupName,
                            Constants.contactImage: groupModel.groupImage,
                            Constants.groupID: groupModel.groupID
                          },
                        );
                      });
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}