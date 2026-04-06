import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/models/group_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/chat_message_widget.dart';

class PublicGroupScreen extends StatefulWidget {
  const PublicGroupScreen({super.key});

  @override
  State<PublicGroupScreen> createState() => _PublicGroupScreenState();
}

class _PublicGroupScreenState extends State<PublicGroupScreen> {
  @override
  Widget build(BuildContext context) {
       final uid = context.read<AuthenticationProvider>().userModel!.uid;
    return SafeArea(child: 
    Column(
      children: [
        Padding(padding: EdgeInsets.all(8.0),
        child: CupertinoSearchTextField(
          onChanged: (value){

          },

        ),
        
        ),
        StreamBuilder<List<GroupModel>>(
          stream: context.read<GroupProvider>().getPublicGroupsStream(userID: uid),
           builder: (context,snapshot){
            if(snapshot.connectionState == ConnectionState.waiting){
              return Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: Colors.blue, size: 20),

              );
            }
            if(snapshot.data!.isEmpty){

              return Center(
                child: Text("No Private groups"),
              );
            }

            return Expanded(
              child: ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context,index){
                  final groupModel = snapshot.data![index];
                   final dateTime = formatDate(groupModel.timeSent, [hh, ":", nn, ' ', am]);
                  return ChatMessageWidget(
                    group: groupModel, 
                    isGroup: true, 
                   onTap: () {

  // 1️⃣ If admin or member → enter group
  if (groupModel.memberUIDs.contains(uid) ||
      groupModel.adminsUIDs.contains(uid)) {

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
    },
    
    
    );

    return;
  }

  // 2️⃣ If request already sent
  if (groupModel.awaitingApprovalUIDs.contains(uid)) {
    showSnackBar(context, "Request already sent");
    return;
  }

  // 3️⃣ If request-to-join enabled
  if (groupModel.requestToJoin) {

    showAnimatedDialog(
      context: context,
      title: "Request to join",
      content: "You need to join this group to view the content. Join?",
      textAction: "Request to join",
      onActionTap: (value) async {
        if (value) {
          await context.read<GroupProvider>().sendRequestToJoinGroup(
            groupID: groupModel.groupID,
            uid: uid,
            groupName: groupModel.groupName,
            groupImage: groupModel.groupImage,
          );

          showSnackBar(context, "Request Sent");
        }
      },
    );

    return;
  }
},
isMuted: false,
                    );
                })
              );
           })
      ],
    )
    );
  }
}