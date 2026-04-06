import 'package:flutter/material.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/settings_list_tile.dart';

class ExitGroupCard extends StatelessWidget {
  const ExitGroupCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
     elevation: 2,
           child: Padding(
             padding: const EdgeInsets.symmetric(horizontal: 8),
             child: SettingsListTile(
               title: 'Exit Group', 
               icon: Icons.exit_to_app, 
               iconContainerColor: Colors.red, 
               onTap: (){
                 //exit group
                 showAnimatedDialog(
                   context: context,
                  title: "Exit Group", 
                  content: "Are you sure you want to exit this group ?", 
                  textAction: "Exit", 
                  onActionTap: (value){
                   if(value){
                     //exit group
                   }
    
                  });
               }),
           ),
          );
  }
}
