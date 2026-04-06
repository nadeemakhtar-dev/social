import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/friend_widget.dart';
import 'package:social/widgets/settings_list_tile.dart';
import 'package:social/widgets/settings_switch_list_tile.dart';

class GroupSettingsScreen extends StatefulWidget {
  const GroupSettingsScreen({super.key});

  @override
  State<GroupSettingsScreen> createState() => _GroupSettingsScreenState();
}

class _GroupSettingsScreenState extends State<GroupSettingsScreen> {

  String getGroupAdminsNames({
    required GroupProvider groupProvider,
    required String uid,
  }){
    // check if there are group members

    if(groupProvider.groupMembersList.isEmpty){
      return 'To Assign Admin Roles, Please add group members in the previous screen';
    } else {
      List<String> groupAdminNames = [];

      //get the list of group Admins
      List<UserModel> groupAdminsList = groupProvider.groupAdminsList;

      //get a list of names from the group Admins List

      List<String> groupAdminsNamesList = groupAdminsList.map((groupAdmin) {
        return groupAdmin.uid == uid ? 'You' : groupAdmin.name;
      }).toList();

      //add these names to the group Admin Names List
      groupAdminNames.addAll(groupAdminsNamesList);

      return groupAdminNames.length == 2
      ? '${groupAdminNames[0]} and ${groupAdminNames[1]}'
       : groupAdminNames.length > 2 ? 
       '${groupAdminNames.sublist(0,groupAdminNames.length - 1 ).join(' , ')} and ${groupAdminNames.last}'
        : 'You';
          }
  }

 Color getAdminsContainerColor({
  required BuildContext context,
  required GroupProvider groupProvider,
}) {
  final colors = Theme.of(context).colorScheme;

  if (groupProvider.groupMembersList.isEmpty) {
    return colors.surfaceContainerHighest; // subtle disabled feel
  }

  return colors.primaryContainer; // active state
}

Color getAdminIconColor({
  required GroupProvider groupProvider
}){
  // final colors = Theme.of(context).colorScheme;

  if(groupProvider.groupMembersList.isEmpty){
    return Colors.grey;
  } 
  return Colors.black;
}

  @override
  Widget build(BuildContext context) {
    //get the list of group Admins
      List<UserModel> groupAdminsList = context.read<GroupProvider>().groupAdminsList;
    print("Group Admin Names ${groupAdminsList.length}");
    final uid = context.read<AuthenticationProvider>().userModel!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text("Group Settings "),
      ),
      body: Consumer<GroupProvider>(
        builder: (context,groupProvider,child) {
           return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 10),
          child: Column(
            children: [
              SettingsSwitchListTile(
                title: 'Edit Group Settings', 
                subtitle: 'Only Admins can change group settings..', 
                icon: Icons.edit, 
                containerColor: Colors.blue, 
                value: groupProvider.groupModel.editSettings, 
                onChanged: (value){
                  groupProvider.setEditSettings(value: value);
          
                }),
                SizedBox(
                  height: 10,
                ),
        
                SettingsSwitchListTile(
                title: 'Approve New Members', 
                subtitle: 'New members will be added only after admin approval', 
                icon: Icons.approval, 
                containerColor: Colors.blue, 
                value: groupProvider.groupModel.approveMembers, 
                onChanged: (value){
                  groupProvider.setApproveNewMembers(value: value);
          
                }),
        
                SizedBox(
                  height: 10,
                ),

                groupProvider.groupModel.approveMembers ? 
        
                SettingsSwitchListTile(
                title: 'Request to join', 
                subtitle: 'Request incoming members to send a request to join', 
                icon: Icons.request_page, 
                containerColor: Colors.green, 
                value: groupProvider.groupModel.requestToJoin, 
                onChanged: (value){
                  groupProvider.setRequestToJoin(value: value);
          
                }) : SizedBox.shrink(),
        
        
                SizedBox(
                  height: 10,
                ),
        
                SettingsSwitchListTile(
                title: 'Lock Messages', 
                subtitle: 'Only allow admins to send messages,else will be viewer', 
                icon: Icons.lock_clock, 
                containerColor: Colors.deepPurple, 
                value: groupProvider.groupModel.lockMessages, 
                onChanged: (value){
                  groupProvider.setLockMessages(value: value);

          
                }),
        
                SizedBox(
                  height: 10,
                ),
        
                Card(
                  color: getAdminsContainerColor(context: context, groupProvider: groupProvider),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8,right: 8),
                    child: SettingsListTile(
                    title: 'Group Admins', 
                    subtitle: getGroupAdminsNames(
                      groupProvider: groupProvider,
                      uid: uid
                      ), 
                    icon: Icons.admin_panel_settings, 
                    iconContainerColor: getAdminIconColor(groupProvider: groupProvider),
                    onTap: (){
                      if(groupProvider.groupMembersList.isEmpty){
                        return showSnackBar(context, "No members selected");
                      }
                      showBottomSheet(context: context, builder: (context){
                        return SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Select Group Admins",style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold
                                    ),),
                                    TextButton(
                                      onPressed: (){
                                        Navigator.of(context).pop();
                                      },
                                      child: Text("Done",style: TextStyle(
                                        color: Colors.blue,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold
                                      ),),
                                    ),
                            
                                  ],
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: groupProvider.groupMembersList.length,
                                    itemBuilder: (context,index){
                                      final friend = groupProvider.groupMembersList[index];
                                    
                                    return FriendWidget(
                                      friend: friend, 
                                      viewType: FriendViewType.groupView,
                                      isAdminView: true,
                                      );
                                  })
                                  )
                              ],
                            ),
                          ),

                        );
                      });
                            
                    }),
                  ),
                ),
            ],
          ),
        );

        }
        
      )
    );
  }
}