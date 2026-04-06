import 'dart:io';

import 'package:avatar_maker/avatar_maker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flip_card/controllers/flip_card_controllers.dart';
import 'package:flutter_flip_card/flipcard/flip_card.dart';
import 'package:flutter_flip_card/modal/flip_side.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:provider/provider.dart';
import 'package:social/main_screen/avatarCreateScreen.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/services/hive_service.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/app_bar_back_button.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {


File? finalFileImage;
OverlayEntry? _uploadOverlay;

late FlipCardController _flipController;

List<UserModel> _cachedFriends = [];

// late Future<List<UserModel>> _friendsFuture;

List<String>? _lastFriendsIds;

// late Future<List<UserModel>> _friendsFuture;
Future<List<UserModel>>? _friendsFuture;




@override
  void initState() {

    super.initState();
     _flipController = FlipCardController();

  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
  }

void _initFriendsFuture(List<String> ids) {
  if (_lastFriendsIds != null && listEquals(_lastFriendsIds, ids)) return;

  _lastFriendsIds = List.from(ids);

  final hive = HiveService();

  final localData = hive.getFriends(ids);

  _cachedFriends =
      localData.map((e) => UserModel.fromMap(e)).toList();

  // ❌ NO setState here
  _friendsFuture =
      context.read<AuthenticationProvider>().getFriendsSmart(ids);
}

@override
  void dispose() {

    super.dispose();
  }

void selectImage(bool fromCamera) async {
  Navigator.pop(context); // CLOSE SHEET FIRST

  File? fileImage = await pickImage(
    fromCamera: fromCamera,
    onFail: (message) {
      showSnackBar(context, message);
    },
  );

  if (fileImage == null) return;

  await cropImage(fileImage.path);
}

Future<void> chooseAvatar() async {
  final controller = NonPersistentAvatarMakerController();

  // 👇 get current user (already synced from Firestore)
  final user = context.read<AuthenticationProvider>().userModel!;

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AvatarSelectionScreen(
        controller: controller,
        gender: user.gender, 
        userModel: user,
      ),
    ),
  );
}

// Future<File> _convertSvgToFile(String svgString) async {
//   final DrawableRoot svgRoot = await svg.fromSvgString(svgString, svgString);

//   final picture = svgRoot.toPicture(size: const Size(512, 512));
//   final image = await picture.toImage(512, 512);

//   final byteData =
//       await image.toByteData(format: ui.ImageByteFormat.png);

//   final bytes = byteData!.buffer.asUint8List();

//   final dir = await getTemporaryDirectory();
//   final file = File(
//     '${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.png',
//   );

//   return await file.writeAsBytes(bytes);
// }

Future<void> cropImage(String filePath) async {
  CroppedFile? croppedFile = await ImageCropper().cropImage(
    sourcePath: filePath,
    maxHeight: 800,
    maxWidth: 800,
    compressQuality: 90,

    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: 'Crop Image',
        toolbarColor: Colors.black,
        toolbarWidgetColor: Colors.white,
        lockAspectRatio: false,
      ),
      IOSUiSettings(
        title: 'Crop Image',
      ),
    ],
  );

  if (croppedFile != null) {
    final file = File(croppedFile.path);
    updateProfileImage(file);
  }
}

void showUploadLoader() {
  _uploadOverlay = OverlayEntry(
    builder: (context) => Positioned(
      top: 80,
      left: 0,
      right: 0,
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: const Color.fromARGB(143, 0, 0, 0),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: Colors.black26, blurRadius: 10),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 18,
                  width: 18,
                  child: LoadingAnimationWidget.staggeredDotsWave(color: Colors.white, size: 15)
                ),
               const  SizedBox(width: 12),
                Text(
                  "Uploading...",
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  // Overlay.of(context).insert(_uploadOverlay!);
  final overlay = Overlay.of(context);
if (overlay != null && _uploadOverlay != null) {
  overlay.insert(_uploadOverlay!);
}
}

void hideUploadLoader() {
  _uploadOverlay?.remove();
  _uploadOverlay = null;
}

void showImagePickerSheet() {
  showModalBottomSheet(
    context: context,
    builder: (_) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.25,
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.add_reaction),
              title: Text("Create Avatar"),
              onTap: () async {
  Navigator.pop(context);
  await chooseAvatar();
},
            ),
            ListTile(
              leading: Icon(CupertinoIcons.camera),
              title: Text('Take Photo'),
              onTap: () => selectImage(true),
            ),
            ListTile(
              leading: Icon(CupertinoIcons.photo),
              title: Text('Choose from Gallery'),
              onTap: () => selectImage(false),
            ),
          ],
        ),
      );
    },
  );
}

  void editBioSheet(String bio) {
  TextEditingController controller =
      TextEditingController(text: bio);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Edit Bio"),
          TextField(
            controller: controller,
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              final user =
                  context.read<AuthenticationProvider>().userModel!;

              context.read<AuthenticationProvider>().updateProfile(
                    name: user.name,
                    aboutMe: controller.text.trim(),
                  );

              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    ),
  );
}

void showImagePickerOptions() {
  showModalBottomSheet(
    context: context,
    builder: (_) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            ListTile(
              leading: Icon(Icons.personal_injury),
              title: Text("Choose avatar"),
              onTap: () async {
                Navigator.pop(context);

              
              },
            ),

            ListTile(
              leading: Icon(Icons.camera_alt),
              title: Text("Take Photo"),
              onTap: () async {
                Navigator.pop(context);

                final file = await pickImage(
                  fromCamera: true,
                  onFail: (error) {
                    showSnackBar(context, error);
                  },
                );

                if (file != null) {
                  updateProfileImage(file);
                }
              },
            ),

            ListTile(
              leading: Icon(Icons.photo),
              title: Text("Choose from Gallery"),
              onTap: () async {
                Navigator.pop(context);

                final file = await pickImage(
                  fromCamera: false,
                  onFail: (error) {
                    showSnackBar(context, error);
                  },
                );

                if (file != null) {
                  updateProfileImage(file);
                }
              },
            ),
          ],
        ),
      );
    },
  );
}


void updateProfileImage(File file) async {
  final provider = context.read<AuthenticationProvider>();
  final user = provider.userModel!;

  // showUploadLoader();   // ⭐ show floating loader

  await provider.updateProfile(
    name: user.name,
    aboutMe: user.aboutMe,
    imageFile: file,
  );

  // hideUploadLoader();   // ⭐ hide loader
if (!mounted) return;
  showSnackBar(context, "Profile picture updated 🚀");
}

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthenticationProvider>().userModel!;

    //get user data from arguments
    final uid = ModalRoute.of(context)!.settings.arguments as String;

    // final authUser = context.watch<AuthenticationProvider>().userModel;
    final authUser = context.read<AuthenticationProvider>().userModel;
    

    return Scaffold(
      appBar: AppBar(
        title: Text("Profile"),
        leading: AppBarBackButton(
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        centerTitle: true,
        // actions: [
        //   currentUser.uid == uid
        //       ? IconButton(onPressed: () async{
        //      //navigate to Settings Screen
        //      Navigator.of(context).pushNamed(
        //       Constants.settingsScreen,
        //       // arguments: uid,
        //       );
        //       }, icon: Icon(CupertinoIcons.settings)
        //       )
        //       : SizedBox.shrink(),
        // ],
      ),
      body: StreamBuilder(
        stream: context.read<AuthenticationProvider>().userStream(userID: uid),
        builder:
            (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Something went wrong'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: LoadingAnimationWidget.fourRotatingDots(
                    color: Theme.of(context).primaryColor,
                    size: 20,
                  ),
                );
              }

              final userModel = UserModel.fromMap(
                snapshot.data!.data() as Map<String, dynamic>,
              );

              final isMe = currentUser.uid == userModel.uid;
final isFriend = userModel.friendsUIDs.contains(currentUser.uid);


// final mutualFriends = userModel.friendsUIDs
//     .where((id) => currentUser.friendsUIDs.contains(id))
//     .toList();
final mutualFriends = currentUser.friendsUIDs
    .where((id) => userModel.friendsUIDs.contains(id))
    .toList();



final friendsToShow = isMe || isFriend ? userModel.friendsUIDs : mutualFriends;
// _initFriendsFuture(friendsToShow);
_initFriendsFuture(friendsToShow);
              return SingleChildScrollView(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
    child: Column(
      children: [
modernEditableAvatar(
  user: isMe ? authUser! : userModel,
  isMe: isMe,
  onEditTap: showImagePickerSheet,
),

        const SizedBox(height: 18),

        /// NAME
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              userModel.name,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.verified,
              size: 18,
              color: Colors.blue,
            ),
          ],
        ),

        const SizedBox(height: 6),

        /// PHONE
        Text(
          userModel.phoneNumber,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 28),

        /// ACTION BUTTONS
        buildFriendRequestButton(
          currentUser: currentUser,
          userModel: userModel,
        ),

        const SizedBox(height: 12),

        buildFriendsButton(
          currentUser: currentUser,
          userModel: userModel,
        ),

        const SizedBox(height: 30),

        /// ABOUT SECTION
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "About",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 10),

       ultraModernBioCard(
  bio: userModel.aboutMe,
  isMe: currentUser.uid == userModel.uid,
 onEditTap: () {
    editBioSheet(userModel.aboutMe);
 }
),  

  const SizedBox(height: 30),

/// FRIENDS SECTION
if ((isMe && userModel.friendsUIDs.isNotEmpty) ||
    (isFriend && userModel.friendsUIDs.isNotEmpty)) ...[
  Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        "Friends",
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(context).pushNamed(Constants.friendsScreen);
        },
        child: Text(
          "See all",
          style: GoogleFonts.inter(fontSize: 13),
        ),
      )
    ],
  ),

  const SizedBox(height: 10),


Column(
  children: [
    if (_cachedFriends.isNotEmpty)
      buildFriendsList(_cachedFriends, currentUser)
    else if (_friendsFuture != null)
    FutureBuilder<List<UserModel>>(
      future: _friendsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(); // or loader
        }
    
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox();
        }
    
        final friends = snapshot.data!;
    
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: friends.length > 6 ? 6 : friends.length,
          itemBuilder: (context, index) {
            final friend = friends[index];
            final isCurrentUser = friend.uid == currentUser.uid;
    
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: userImageWidget(
                imageURL: friend.image,
                radius: 22,
                onTap: () {},
              ),
              title: Text(
                isCurrentUser ? "You" : friend.name,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing:
                  isCurrentUser ? null : const Icon(Icons.chevron_right),
              onTap: () {
                if (!isCurrentUser) {
                  Navigator.pushNamed(
                    context,
                    Constants.profileScreen,
                    arguments: friend.uid,
                  );
                }
              },
            );
          },
        );
      },
    ),
  ],
)
]
      ],
    ),
  ),
);
            },
      ),
    );
  }

  Widget buildFriendsList(List<UserModel> friends, UserModel currentUser) {
  return ListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: friends.length > 6 ? 6 : friends.length,
    itemBuilder: (context, index) {
      final friend = friends[index];
      // final friend = friends[index];
        final isCurrentUser = friend.uid == currentUser.uid;


      return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: userImageWidget(
            imageURL: friend.image,
            radius: 22,
            onTap: () {},
          ),
          title: Text(
            isCurrentUser ? "You" : friend.name,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing:
              isCurrentUser ? null : const Icon(Icons.chevron_right),
          onTap: () {
            if (!isCurrentUser) {
              Navigator.pushNamed(
                context,
                Constants.profileScreen,
                arguments: friend.uid,
              );
            }
          },
        );
    },
  );
}

Widget ultraModernBioCard({
  required String bio,
  required bool isMe,
  required VoidCallback onEditTap,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),

      /// TRUE MATERIAL 3 SURFACE COLOR
      color: theme.colorScheme.surface,

      /// DARK MODE SAFE BORDER
      border: Border.all(
        color: theme.colorScheme.outlineVariant.withOpacity(.35),
      ),

      /// ADAPTIVE SHADOW
      boxShadow: [
        if (!isDark)
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 25,
            offset: const Offset(0, 10),
          )
        else
          BoxShadow(
            color: Colors.black.withOpacity(.6),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
      ],
    ),
    child: Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "About Me",
              style: theme.textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              bio.isEmpty ? "No bio yet" : bio,
              style: theme.textTheme.bodyMedium!.copyWith(
                height: 1.6,
                color: theme.colorScheme.onSurface.withOpacity(.75),
              ),
            ),
          ],
        ),

        if (isMe)
          Positioned(
            top: 0,
            right: 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: onEditTap,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primaryContainer,
                ),
                child: Icon(
                  Icons.edit_rounded,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

Widget modernEditableAvatar({
  required UserModel user,
  required bool isMe,
  required VoidCallback onEditTap,
}) {
  // ImageProvider imageProvider;

  // if (user.imageLocalPath != null &&
  //     File(user.imageLocalPath!).existsSync()) {
  //   imageProvider = FileImage(File(user.imageLocalPath!));
  // } else {
  //   imageProvider = NetworkImage(user.image);
  // }

ImageProvider? imageProvider;

if (user.imageLocalPath != null) {
  imageProvider = FileImage(File(user.imageLocalPath!));
} else if (user.image.isNotEmpty) {
  imageProvider = CachedNetworkImageProvider(user.image);
}

final controller = FlipCardController();

  return Stack(
  alignment: Alignment.center,
  children: [
    Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Colors.blue, Colors.purple],
        ),
      ),
      child: GestureDetector(
        onTap: () {
          controller.flipcard(); // 👈 flip on tap
        },
        child: FlipCard(
          controller: controller,
          rotateSide: RotateSide.right,
          disableSplashEffect: false,
          axis: FlipAxis.vertical,
          frontWidget: CircleAvatar(
            radius: 65,
            backgroundImage: imageProvider,
            child:  imageProvider == null
    ? Icon(Icons.person)
    : null,
          ),
backWidget: CircleAvatar(
  radius: 65,
  backgroundColor: Colors.grey.shade200,
  child: ClipOval(
    child: user.avatar.isNotEmpty
        ? SvgPicture.string(
            user.avatar,
            width: 130,
            height: 130,
            fit: BoxFit.cover,
          )
        : Icon(
            Icons.person,
            size: 50,
            color: Colors.grey.shade700,
          ),
  ),
),


  
        ),
      ),
    ),

    if (isMe)
      Positioned(
        bottom: 6,
        right: 6,
        child: GestureDetector(
          onTap: onEditTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).primaryColor,
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
      ),
  ],
);

}

  //friend request button
  Widget buildFriendRequestButton({
    required UserModel currentUser,
    required UserModel userModel,
  }) {
    if (currentUser.uid == userModel.uid &&
        userModel.friendRequestsUIDs.isNotEmpty) {
      return buildElevatedButton(
        label:  "View Friend Requests",
             backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,

       onPressed: (){
        //Navigate to  Friend Requests Screen
        Navigator.of(context).pushNamed(Constants.friendRequestsScreen);

       },
       width: MediaQuery.of(context).size.width * 0.7,
       );
    } else {
      return SizedBox.shrink();
    }
  }

Widget modernBioCard({
  required String bio,
  required VoidCallback onEditTap,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      color: Theme.of(context).cardColor,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 20,
          spreadRadius: 2,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Stack(
      children: [

        /// CONTENT
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "About",
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              bio.isEmpty
                  ? "Hey there 👋 I am using this app"
                  : bio,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.6,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),

        /// EDIT ICON TOP RIGHT
        Positioned(
          top: 0,
          right: 0,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: onEditTap,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).primaryColor.withOpacity(.1),
                ),
                child: Icon(
                  Icons.edit_rounded,
                  size: 18,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
  

  //Friends Button
  Widget buildFriendsButton({
    required UserModel currentUser,
    required UserModel userModel,
  }) {
    if (currentUser.uid == userModel.uid && userModel.friendsUIDs.isNotEmpty) {
      return buildElevatedButton(
        label: "View Friends",
        backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,
         onPressed: (){
          //Navigate to Friends Screen
          Navigator.of(context).pushNamed(Constants.friendsScreen);

      },
      width: MediaQuery.of(context).size.width * 0.7,
      );
    } else {
     if(currentUser.uid != userModel.uid){

      //show cancel friend request if the user sent us friend request
      
      if(userModel.friendRequestsUIDs.contains(currentUser.uid)){
   
         //Show Send Friend Request Button
      return buildElevatedButton(
        label: "Cancel Request",
            backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,
         onPressed: () async{
         
          //Send Friend Request to another user
          await context
          .read<AuthenticationProvider>()
          .cancelFriendRequest(friendID: userModel.uid).whenComplete((){
            showSnackBar(context, 'Friend Request Cancelled');
          });

         },
         width: MediaQuery.of(context).size.width * 0.7,
         );
      } else if(userModel.sentFriendRequestsUIDs.contains(currentUser.uid)){
        return buildElevatedButton(
        label: "Accept Request",
            backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,
         onPressed: () async{
         
          //Send Friend Request to another user
          await context
          .read<AuthenticationProvider>()
          .acceptFriendRequest(friendID: userModel.uid).whenComplete((){
            showSnackBar(context, 'You are now friends with ${userModel.name}');
          });

         },
         width: MediaQuery.of(context).size.width * 0.7,
         );

      } else if(userModel.friendsUIDs.contains(currentUser.uid)){

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            buildElevatedButton(
              label: "Unfriend",
                   backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,
               onPressed: () async{

                //show unfriend dialog to ask the user if sure to unfriend
                 showDialog(context: context,
                 builder: (context) => AlertDialog(
                  title: Text("Logout"),
                  content: Text("Are you sure you want to unfriend ${userModel.name} ?",
                  textAlign: TextAlign.center,
                  ),
                  actions: [
                    TextButton(onPressed: (){
                      Navigator.pop(context);

                    }, child: Text("Cancel")
                    ),
                    TextButton(
                      style: ButtonStyle(
                        
                      ),
                      onPressed: () async{
                       //remove Friend
                 await context
              .read<AuthenticationProvider>()
              .removeFriend(friendId: userModel.uid).whenComplete((){
                showSnackBar(context, 'You are no longer friends');
              });
              
                    }, child: Text("Unfriend"))
                  ],
                 ));
            
            
              //   //remove Friend
              //    await context
              // .read<AuthenticationProvider>()
              // .removeFriend(friendId: userModel.uid).whenComplete((){
              //   showSnackBar(context, 'You are no longer friends');
              // });
            
               },
               width: MediaQuery.of(context).size.width * 0.4 ,
            ),

            buildElevatedButton(
              label: "Chat",
                   backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,
               onPressed: () async{

                //Navigate to Chat Screen
                Navigator.pushNamed(context, Constants.chatScreen,
                arguments: {
                  Constants.contactUID : userModel.uid,
                 Constants.contactName : userModel.name,
                 Constants.contactImage :  userModel.image,
                 Constants.groupID :  ""
               });

               },
               width: MediaQuery.of(context).size.width * 0.4,
            ),
            
          ],
        );
      }
    
       else {
       
         return buildElevatedButton(
        label: "Send Request",
             backgroundColor: Theme.of(context).cardColor,
        textColor: Theme.of(context).colorScheme.primary,
         onPressed: () async{
         
          //Send Friend Request to another user
          await context
          .read<AuthenticationProvider>()
          .sendFriendRequest(friendID: userModel.uid).whenComplete((){
            showSnackBar(context, 'Friend Request Sent');
          });

         },
         width: MediaQuery.of(context).size.width * 0.7,
         );
        
      }
      
     }
     else {
      return SizedBox.shrink();
     }
    } 
  }

  Widget buildElevatedButton({
    required String label,
    required VoidCallback onPressed,
    required double width,
    required Color backgroundColor,
    required Color textColor
  }){
    return SizedBox(
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 5,
          backgroundColor:  Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30)
          )
        ),
        onPressed: onPressed,
       child: Text(
        
        label.toUpperCase(),
      style: GoogleFonts.openSans(
        fontWeight: FontWeight.w800,
        color: Colors.black
        ),
      
      )
      ),
    );
  }
}
