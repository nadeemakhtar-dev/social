import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/main_screen/group_details_card.dart';
import 'package:social/main_screen/settings_and_media.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/GroupMembersCard.dart';
import 'package:social/widgets/add_members.dart';
import 'package:social/widgets/app_bar_back_button.dart';
import 'package:social/widgets/exit_group_card.dart';
import 'package:social/widgets/settings_list_tile.dart';

class GroupInformationScreen extends StatefulWidget {
  const GroupInformationScreen({super.key});

  @override
  State<GroupInformationScreen> createState() => _GroupInformationScreenState();
}

class _GroupInformationScreenState extends State<GroupInformationScreen> {

  @override
  void initState() {
    
    super.initState();

     Future.microtask(() {
    context.read<GroupProvider>().updateGroupMembersList();
    context.read<GroupProvider>().updateGroupAdminsList();
  });
  }
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
      final uid = context.read<AuthenticationProvider>().userModel!.uid;

   
    return Consumer<GroupProvider>(
      
      builder: (context,groupProvider,child){
         //Check the user for admin role
    bool isAdmin = groupProvider.groupModel.adminsUIDs.contains(uid);
    bool isMember = context.read<GroupProvider>().groupModel.memberUIDs.contains(uid);
   
        return Scaffold(
      appBar: AppBar(
        leading: AppBarBackButton(onPressed: (){
          Navigator.pop(context);
        }),
        centerTitle: true,
        title: Text("Group Information"),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20,horizontal: 10),
        child: SingleChildScrollView(
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GroupDetailsCard(
                isDarkMode: isDarkMode,
                groupProvider: groupProvider,
                isAdmin:isAdmin
                ),
            SizedBox(
              height: 10,
            ),
            SettingsAndMedia(
              groupProvider: groupProvider,
              isAdmin: isAdmin,
            ),
            Divider(
              thickness: 0.5,
              color: Colors.grey.shade400,
            ),
            SizedBox(
              height: 10,
            ),
            AddMembers(
              groupProvider:groupProvider,
              isAdmin:isAdmin,
              onPressed: (){
                //show bottom sheet to add members

              },
            ),
            SizedBox(
              height: 20,
            ),
            GroupMembersCard(isAdmin: isAdmin,groupProvider:groupProvider),
            SizedBox(
              height: 20,
            ),
              isMember ?  ExitGroupCard()  : SizedBox(),
            ],
          ),
        ),
      )
    );
      },
    );
  }
}





