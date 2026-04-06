import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:social/enums/enums.dart';
import 'package:social/widgets/friends_list.dart';


class FriendRequestScreen extends StatefulWidget {
  const FriendRequestScreen({super.key, this.groupID = ""});

  final String groupID;
  @override
  State<FriendRequestScreen> createState() => _FriendRequestScreenState();

}

class _FriendRequestScreenState extends State<FriendRequestScreen> {
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Requests"),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        child: Column(
          children: [
            //Cupertino Search Bar
            CupertinoSearchTextField(
              placeholder: "Search",
              style: GoogleFonts.openSans(
                color: Colors.white,
              ),
              onChanged: (value){
                print(value);
              },
        
            ),
            SizedBox(
              height: 15,
            ),
            Expanded(child: FriendsList(
              viewType: FriendViewType.friendRequests,
              groupID: widget.groupID,
        
            )
            )
          ],
        ),
      ),

    );
  }
}