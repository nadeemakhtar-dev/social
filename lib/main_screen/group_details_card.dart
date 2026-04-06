import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:social/main_screen/friend_requests_screen.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';

class GroupDetailsCard extends StatelessWidget {
  const GroupDetailsCard({
    super.key,
    required this.isDarkMode,
    required this.groupProvider,
    required this.isAdmin
  });

  final bool isDarkMode;
  final GroupProvider groupProvider;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {

    final uid = context.read<AuthenticationProvider>().userModel!.uid;
    //get request Widget

    Widget getRequestWidget(){
      //check if user is admin

      if(isAdmin){
        if(groupProvider.groupModel.awaitingApprovalUIDs.isNotEmpty){
          return  InkWell(
            onTap: (){
              //navigate to add members screen
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context){
                 return  FriendRequestScreen(
                    groupID: groupProvider.groupModel.groupID,
                  );
                })
              );
            },
            child: CircleAvatar(
                        radius: 18,
                        backgroundColor: isDarkMode ? Colors.white : Colors.black,
                        child: Icon(
                          Icons.person_add,
                          color: isDarkMode ? Colors.black : Colors.white,
                          size: 17,
                        ),
                      ),
          );
        } else {
          return SizedBox();
        }

      }else {
        return SizedBox();
      }
    }

    return Card(
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [

    userImageWidget(
      imageURL: groupProvider.groupModel.groupImage,
      radius: 40,
      onTap: () {},
    ),

    const SizedBox(width: 12),

    /// FIX: Expanded prevents overflow
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            groupProvider.groupModel.groupName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.openSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [

              InkWell(
                onTap: isAdmin
                    ? () {
                        showAnimatedDialog(
                          context: context,
                          title: 'Change group type',
                          content:
                              'Are you sure you want to change ${groupProvider.groupModel.isPrivate ? 'private' : 'public'} ? ',
                          textAction: 'Change',
                          onActionTap: (value) {
                            groupProvider.changeGroupType();
                          },
                        );
                      }
                    : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isAdmin
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    groupProvider.groupModel.isPrivate
                        ? "Private"
                        : "Public",
                    style: GoogleFonts.aBeeZee(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              getRequestWidget(),
            ],
          ),
        ],
      ),
    ),
  ],
),
            Divider(
              color: Colors.grey,
              thickness: 1,
            ),
    
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Text(
                  groupProvider.groupModel.groupName,style: GoogleFonts.openSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700
                  )
                ),
                  Text(
                  groupProvider.groupModel.groupDescription,style: GoogleFonts.openSans(
                    fontSize: 12,
                    // fontWeight: FontWeight.w700
                  )
                ),
              ],
            )
    
    
          ],
        ),
      ),
    );
  }
}