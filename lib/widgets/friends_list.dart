import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/friend_widget.dart';

class FriendsList extends StatefulWidget {
  const FriendsList({super.key,required this.viewType, this.groupID = ""});

  final FriendViewType viewType;
  final String groupID;

  @override
  State<FriendsList> createState() => _FriendsListState();
}

class _FriendsListState extends State<FriendsList> {

  //  late Future<List<UserModel>> _friendsFuture;



@override
void initState() {
  super.initState();

  Future.microtask(() {
    context.read<AuthenticationProvider>().loadFriends();
  });
}
  // @override
  // void initState() {
  //   super.initState();
  //   final uid =
  //       context.read<AuthenticationProvider>().userModel!.uid;

  //   _friendsFuture = widget.viewType == FriendViewType.friends
  //       ? context.read<AuthenticationProvider>().getFriendsList(uid)
  //       : widget.viewType == FriendViewType.friendRequests
  //           ? context
  //               .read<AuthenticationProvider>()
  //               .getFriendRequestsList(uid: uid , groupID: widget.groupID)
  //           : context.read<AuthenticationProvider>().getFriendsList(uid);
  // }


//   @override
//   Widget build(BuildContext context) {
   
//      return FutureBuilder<List<UserModel>>(

    
//   future: _friendsFuture,
//   builder: (context, snapshot) {
//     // 1️⃣ Loading FIRST
//     if (snapshot.connectionState == ConnectionState.waiting) {
//       return Center(
//         child: LoadingAnimationWidget.staggeredDotsWave(
//           color: Colors.lightBlue,
//           size: 15,
//         ),
//       );
//     }

//     // 2️⃣ Error
//     if (snapshot.hasError) {
//       return const Center(
//         child: Text("Something went wrong"),
//       );
//     }

//     // 3️⃣ Empty state (AFTER loading is done)
//     if (!snapshot.hasData || snapshot.data!.isEmpty) {
//       return Center(
//         child: Text(
//           "No friends yet",
//           style: GoogleFonts.geistMono(fontSize: 16),
//         ),
//       );
//     }

//     // 4️⃣ Success
//     return ListView.builder(
//       itemCount: snapshot.data!.length,
//       itemBuilder: (context, index) {
//         final data = snapshot.data![index];
//         return FriendWidget(friend: data, viewType: widget.viewType,groupID : widget.groupID);
//         // return ListTile(
//         //   contentPadding: EdgeInsets.only(left: -10),
//         //   leading: userImageWidget(
//         //     imageURL: data.image,
//         //     radius: 30,
//         //     onTap: () {
//         //       // navigate to friend's profile
//         //       Navigator.pushNamed(context, Constants.profileScreen,arguments: data.uid);
//         //     },
//         //   ),
//         //   title: Text(data.name),
//         //   subtitle: Text(data.aboutMe,maxLines: 2,overflow: TextOverflow.ellipsis,),
//         //   trailing: ElevatedButton(
//         //     onPressed: () async{

//         //       if(viewType == FriendViewType.friends){

//         //         //Navigate to Chat Screen with multiple Arguments
//         //         //1. Friend UID --- 2. Friend Name --- 3. Friend Image --- 4. GroupID with an empty String

//         //         Navigator.pushNamed(context, Constants.chatScreen,
//         //         arguments: {
//         //           Constants.contactUID : data.uid,
//         //          Constants.contactName : data.name,
//         //          Constants.contactImage :  data.image,
//         //          Constants.groupID :  ""
//         //        });


//         //       }else if(viewType == FriendViewType.friendRequests){
//         //         await context
//         //   .read<AuthenticationProvider>()
//         //   .acceptFriendRequest(friendID: data.uid).whenComplete((){
//         //     showSnackBar(context, 'You are now friends with ${data.name}');
//         //   });
//         //       } else {

//         //         //check the checkBox
//         //       }

//         //   }, child: viewType == FriendViewType.friends ?  Text("Chat") : Text("Accept")
//         //   )
//         // );
//       },
//     );
//   },
// );

//   }
@override
Widget build(BuildContext context) {
  final provider = context.watch<AuthenticationProvider>();

  final friends = provider.friends;

  // 🔄 Loading (only first time)
  if (!provider.isFriendsLoaded && provider.isLoading) {
    return Center(
      child: LoadingAnimationWidget.staggeredDotsWave(
        color: Colors.lightBlue,
        size: 15,
      ),
    );
  }

  // 😶 Empty
  if (friends.isEmpty) {
    return Center(
      child: Text(
        "No friends yet",
        style: GoogleFonts.geistMono(fontSize: 16),
      ),
    );
  }

  // ✅ List
  return ListView.builder(
    itemCount: friends.length,
    itemBuilder: (context, index) {
      final data = friends[index];

      return FriendWidget(
        friend: data,
        viewType: widget.viewType,
        groupID: widget.groupID,
      );
    },
  );
}

}