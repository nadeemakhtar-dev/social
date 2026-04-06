import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';

class FriendWidget extends StatelessWidget {
  const FriendWidget({
    super.key,
    required this.friend,
    required this.viewType,
    this.isAdminView = false,
    this.groupID = ""
    });

    final UserModel friend;
    final FriendViewType viewType;
    final bool isAdminView;
    final String groupID;

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthenticationProvider>().userModel!.uid;
    final name =  uid == friend.uid ? 'You' : friend.name;
   bool getValue() {
  final groupProvider = context.watch<GroupProvider>();

  return isAdminView
      ? groupProvider.groupAdminsList
          .any((user) => user.uid == friend.uid)
      : groupProvider.groupMembersList
          .any((user) => user.uid == friend.uid);
}

return InkWell(
  onTap: () {
    if (viewType == FriendViewType.friends) {
      Navigator.pushNamed(
        context,
        Constants.chatScreen,
        arguments: {
          Constants.contactUID: friend.uid,
          Constants.contactName: friend.name,
          Constants.contactImage: friend.image,
          Constants.groupID: "",
        },
      );
    } else if (viewType == FriendViewType.allUsers) {
      Navigator.pushNamed(
        context,
        Constants.profileScreen,
        arguments: friend.uid,
      );
    } else {
      if (groupID.isNotEmpty) {
        Navigator.pushNamed(
          context,
          Constants.profileScreen,
          arguments: friend.uid,
        );
      }
    }
  },
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      children: [
        /// PROFILE IMAGE
        Stack(
          children: [
            userImageWidget(
              imageURL: friend.image,
              radius: 24,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  Constants.profileScreen,
                  arguments: friend.uid,
                );
              },
            ),

            /// ONLINE DOT (optional)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                height: 12,
                width: 12,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(width: 14),

        /// NAME + STATUS
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                uid == friend.uid ? 'You' : friend.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                friend.aboutMe.isEmpty
                    ? "Hey there! I'm using Social"
                    : friend.aboutMe,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),

        /// TRAILING (KEEP YOUR LOGIC)
        if (viewType == FriendViewType.friendRequests)
          ElevatedButton(
            onPressed: () async {
              if (groupID.isEmpty) {
                await context
                    .read<AuthenticationProvider>()
                    .acceptFriendRequest(friendID: friend.uid)
                    .whenComplete(() {
                  showSnackBar(
                      context, "You are now friends with ${friend.name}");
                });
              } else {
                await context
                    .read<GroupProvider>()
                    .acceptRequestToJoinGroup(
                        groupID: groupID, friendID: friend.uid)
                    .whenComplete(() {
                  Navigator.pop(context);
                  showSnackBar(context,
                      "${friend.name} is now a member of this group");
                });
              }
            },
            child: const Text("Accept"),
          )
        else if (viewType == FriendViewType.groupView)
          Checkbox(
            value: getValue(),
            onChanged: (value) {
              if (isAdminView) {
                if (value == true) {
                  context
                      .read<GroupProvider>()
                      .addMembersToAdmins(groupAdmin: friend);
                } else {
                  context
                      .read<GroupProvider>()
                      .removeAdmin(groupAdmin: friend);
                }
              } else {
                if (value == true) {
                  context
                      .read<GroupProvider>()
                      .addmemberToGroup(groupMember: friend);
                } else {
                  context
                      .read<GroupProvider>()
                      .removeGroupMember(groupMember: friend);
                }
              }
            },
          ),
      ],
    ),
  ),
);
    // return ListTile(
    //   minLeadingWidth: 0,
    //       contentPadding: EdgeInsets.only(left: -10),
    //       leading: userImageWidget(
    //         imageURL: friend.image,
    //         radius: 20,
    //         onTap: () {
    //           // navigate to friend's profile
    //           Navigator.pushNamed(context, Constants.profileScreen,arguments: friend.uid);
    //         },
    //       ),
    //       title: Text(name),
    //       subtitle:  Text(friend.aboutMe,maxLines: 2,overflow: TextOverflow.ellipsis,),
    //       trailing: viewType == FriendViewType.friendRequests ?  ElevatedButton(
    //         onPressed: () async{
    //           if(groupID.isEmpty){

    //             await context.read<AuthenticationProvider>()
    //             .acceptFriendRequest(friendID: friend.uid)
    //             .whenComplete((){
    //               showSnackBar(context, "You are now friends with ${friend.name}");
    //             });
    //           } else{
    //             //accept group request
    //             await context

    //             .read<GroupProvider>()
    //             .acceptRequestToJoinGroup(groupID: groupID, friendID: friend.uid)
    //             .whenComplete((){
    //               Navigator.pop(context);
    //               showSnackBar(context, "${friend.name} is now a member of this group");
    //             });
    //           }

              

    //       }, child:  Text("Accept")
    //       ) : viewType == FriendViewType.groupView ? Checkbox(
    //         value: getValue(),
    //          onChanged: (value)
    //       {
    //         if(isAdminView){
    //            if(value == true){
    //           context.read<GroupProvider>()
    //           .addMembersToAdmins(groupAdmin: friend);
    //         } else{
    //           context.read<GroupProvider>()
    //           .removeAdmin(groupAdmin: friend);
    //         }

    //         }else {
    //            if(value == true){
    //           context.read<GroupProvider>()
    //           .addmemberToGroup(groupMember: friend);
    //         } else{
    //           context.read<GroupProvider>()
    //           .removeGroupMember(groupMember: friend);
    //         }

    //         }

           

    //       }) : null,
    //       onTap: (){

    //         if(viewType == FriendViewType.friends){

    //             //Navigate to Chat Screen with multiple Arguments
    //             //1. Friend UID --- 2. Friend Name --- 3. Friend Image --- 4. GroupID with an empty String

    //             Navigator.pushNamed(context, Constants.chatScreen,
    //             arguments: {
    //               Constants.contactUID : friend.uid,
    //              Constants.contactName : friend.name,
    //              Constants.contactImage :  friend.image,
    //              Constants.groupID :  ""
    //            });


    //           }else if(viewType == FriendViewType.allUsers){
    //           Navigator.pushNamed(context, Constants.profileScreen,arguments: friend.uid);
    //           } else {
    //             //check the checkBox
    //             if(groupID.isNotEmpty){
    //               Navigator.pushNamed(context, Constants.profileScreen,arguments: friend.uid);
    //             } 
    //           }

    //       },
    //     );
  }
}