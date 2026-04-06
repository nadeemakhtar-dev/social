import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:social/main_screen/group_settings_screen.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/settings_list_tile.dart';

class SettingsAndMedia extends StatelessWidget {
  const SettingsAndMedia({
    super.key,
    required this.groupProvider,
    required this.isAdmin
  });

  final GroupProvider groupProvider;
  final bool isAdmin; 

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            SettingsListTile(
              title: 'Media', 
              icon: Icons.image, 
              iconContainerColor: Colors.blueGrey, 
              onTap: (){
        
              }
              ),
              Divider(
                thickness: 0.5,
                color: Colors.grey,
              ),
               SettingsListTile(
              title: 'Group Settings', 
              icon: CupertinoIcons.settings_solid, 
              iconContainerColor: Colors.grey, 
              onTap: (){
                if(!isAdmin) {
                  //show Snackbar
                showSnackBar(context, "Only admin can change group settings");

                } else {
                  groupProvider.updateGroupAdminsList().whenComplete((){
                    //Navigate to the group settings Screen
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => GroupSettingsScreen()));
        
                  });                   
                

                }
               
              }
              ),
        
            
          ],
        ),
      ),
    );
  }
}
