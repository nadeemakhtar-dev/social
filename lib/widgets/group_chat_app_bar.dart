import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/models/group_model.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/group_members.dart';

class GroupChatAppBar extends StatefulWidget {
  const GroupChatAppBar({super.key,required this.groupID});

  final String groupID;

  @override
  State<GroupChatAppBar> createState() => _GroupChatAppBarState();
}

class _GroupChatAppBarState extends State<GroupChatAppBar> {

  late Stream<DocumentSnapshot> groupStream;

  @override
void initState() {
  super.initState();

  final provider = context.read<GroupProvider>();

  groupStream = provider.groupStream(groupID: widget.groupID);

  provider.updateGroupMembersList();
}


  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: groupStream,
        builder:
            (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Something went wrong'));
              }

            if (!snapshot.hasData) {
  return const SizedBox();
}

              final groupModel = GroupModel.fromMap(
                snapshot.data!.data() as Map<String, dynamic>,
              );

              return GestureDetector(
                onTap: (){
                  //navigate to the group information screen
                // context.read<GroupProvider>().updateGroupMembersList().whenComplete((){
                  //  Navigator.pushNamed(context, Constants.groupInformationScreen);
                // });
                  Navigator.pushNamed(context, Constants.groupInformationScreen);
                },
                child: Row(
                    children: [
                      userImageWidget(
                        imageURL: groupModel.groupImage,
                         radius: 20,
                          onTap: (){
                         //navigate to group profile with groupID as argument
                
                         }
                         ),
                         SizedBox(
                          width: 10,
                         ),
                         Expanded(
                           child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(groupModel.groupName),
                               GroupMembers(memberUIDs: groupModel.memberUIDs)
                              
                           
                              
                           
                            ],
                           ),
                         )
                    ],
                  ),
              );
            },
      );
  }
}