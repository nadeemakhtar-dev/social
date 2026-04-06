import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:social/enums/enums.dart';
import 'package:social/widgets/app_bar_back_button.dart';
import 'package:social/widgets/friends_list.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Friends"),
        centerTitle: true,
        leading: AppBarBackButton(
          onPressed: (){
            Navigator.pop(context);
          }
          ),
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
            Expanded(child: FriendsList(viewType: FriendViewType.friends)
            )
          ],
        ),
      ),

    );
  }
}