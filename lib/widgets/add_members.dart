import 'package:flutter/material.dart';
import 'package:social/providers/group_provider.dart';

class AddMembers extends StatelessWidget {
  const AddMembers({
    super.key,
    required this.groupProvider,
    required this.isAdmin,
    required this.onPressed
  });

  final GroupProvider groupProvider;
  final bool isAdmin;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("2 Members",style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18
        ),),
        isAdmin ? SizedBox() : 
        Row(children: [
          Text("Add Members",style: TextStyle(
            color: Colors.blueAccent,
            fontSize: 18
          ),),
          SizedBox(
            width: 10,
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.blueAccent[200],
            child: IconButton(onPressed: onPressed, icon: Icon(Icons.person_add,
            size: 20,
            color: Colors.blue[800],)),
          )
        ],)
      ],
    
    );
  }
}