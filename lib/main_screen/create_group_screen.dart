import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:social/enums/enums.dart';
import 'package:social/models/group_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/providers/group_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/app_bar_back_button.dart';
import 'package:social/widgets/display_user_image.dart';
import 'package:social/widgets/friends_list.dart';
import 'package:social/widgets/group_type_list_tile.dart';
import 'package:social/widgets/settings_list_tile.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {


final TextEditingController groupNameController = TextEditingController();

final TextEditingController groupDescriptionController = TextEditingController();
String userImage = "";

  File? finalFileImage;



  void selectImage(bool fromCamera) async {
  File? fileImage = await pickImage(
    fromCamera: fromCamera,
    onFail: (message) {
      showSnackBar(context, message);
    },
  );

  if (fileImage == null) return;

  // 👇 pass picked image directly to cropper
  await cropImage(fileImage.path);

  popContext();
}

popContext(){
  Navigator.pop(context);
}


 
  Future<void> cropImage(String filePath) async {
  CroppedFile? croppedFile = await ImageCropper().cropImage(
    sourcePath: filePath,
    maxHeight: 800,
    maxWidth: 800,
    compressQuality: 90,
  );

  if (croppedFile != null) {
    setState(() {
      finalFileImage = File(croppedFile.path);
    });
  }
}


  popDialog() {
    Navigator.of(context).pop();
  }

  void showBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.16,
          child: Column(
            children: [
              ListTile(
                leading: Icon(CupertinoIcons.camera),
                title: Text('Take Photo'),
                onTap: () {
                  selectImage(true);
                  // Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: Icon(CupertinoIcons.photo),
                title: Text('Choose from Gallery'),
                onTap: () {
                  selectImage(false);
                  // Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    
    
  }

  @override
  void dispose() {
    groupNameController.dispose();
    groupDescriptionController.dispose();
    super.dispose();
    
  }

  

  GroupType groupValue = GroupType.private;

  //create group


Future<void> createGroup() async {
  final uid = context.read<AuthenticationProvider>().userModel!.uid;
  final groupProvider = context.read<GroupProvider>();

  final groupName = groupNameController.text.trim();
  final groupDescription = groupDescriptionController.text.trim();

  // 🔹 LIGHT UI VALIDATION (UX only)
  if (groupName.isEmpty) {
    showSnackBar(context, "Enter group name");
    return;
  }

  if (groupDescription.isEmpty) {
    showSnackBar(context, "Enter description");
    return;
  }

  // 🔹 CREATE MODEL (NO LOGIC HERE)
  GroupModel groupModel = GroupModel(
    creatorUID: uid,
    groupName: groupName,
    groupDescription: groupDescription,
    groupImage: '',
    groupID: '',
    lastMessage: '',
    senderUID: '',
    messagetype: MessageEnum.text,
    messageID: '',
    timeSent: DateTime.now(),
    createdAt: DateTime.now(),
    isPrivate: groupValue == GroupType.private,
    editSettings: true,
    approveMembers: false,
    lockMessages: false,
    requestToJoin: false,
    memberUIDs: [], // provider handles this
    adminsUIDs: [], // provider handles this
    awaitingApprovalUIDs: [],
  );

  // 🔥 JUST CALL PROVIDER
  await groupProvider.createGroup(
    newGroupModel: groupModel,
    fileImage: finalFileImage,
    onSuccess: () {
      if (!mounted) return;

      groupProvider.resetGroup();

      showSnackBar(context, "Group created 🚀");
      Navigator.pop(context);
    },
    onFail: (error) {
      showSnackBar(context, error);
    },
  );
}

//Old one code below
//   void createGroup(){
//     final uid = context.read<AuthenticationProvider>().userModel!.uid;
//     final groupProvider = context.read<GroupProvider>();
//     if(groupNameController.text.isEmpty ){
//       showSnackBar(context, "Group name can't be empty");
//       return;
//     }
//     if(groupNameController.text.length < 3){
//       showSnackBar(context, "Enter valid group name");
//       return;
//     }

//     //check if the group description is empty
//     if(groupDescriptionController.text.isEmpty ){
//       showSnackBar(context, "Group Description can't be empty");
//       return;
//     }
//     if(groupDescriptionController.text.length < 2){
//       showSnackBar(context, "Enter valid group description");
//       return;
//     }

//     //check if the group image is empty
//     if(finalFileImage == null){
//       showSnackBar(context, 'Please select an image for group');
//       return;
//     }

//     GroupModel groupModel = GroupModel(
//       creatorUID: uid, 
//       groupName: groupNameController.text, 
//       groupDescription: groupDescriptionController.text, 
//       groupImage: '', 
//       groupID: '', 
//       lastMessage: '', 
//       senderUID: '', 
//       messagetype: MessageEnum.text, 
//       messageID: '', 
//       timeSent: DateTime.now(), 
//       createdAt: DateTime.now(), 
//       isPrivate: groupValue == GroupType.private ? true : false, 
//       editSettings: true, 
//       approveMembers: false, 
//       lockMessages: false, 
//       requestToJoin: false, 
//       memberUIDs: [], 
//       adminsUIDs: [], 
//       awaitingApprovalUIDs: []
//       );

//       //create group 

//       groupProvider.createGroup(
//         newGroupModel: groupModel, 
//         fileImage: finalFileImage, 
//         onSuccess: () {
//   if (!mounted) return;
//    groupProvider.resetGroup();

//   showSnackBar(context, "Group Created successfully");
//   Navigator.of(context).pop();

//   // Navigator.pushNamedAndRemoveUntil(
//   //   context,
//   //   Constants.homeScreen,
//   //   (route) => false,
//   // );
// },
//         onFail: (error){
//           showSnackBar(context, error);
//           print(error);

//         }
//         );
//   }

  @override
Widget build(BuildContext context) {

  final groupProvider = context.watch<GroupProvider>();
  

  return Scaffold(
    resizeToAvoidBottomInset: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,

    appBar: AppBar(
      elevation: 0,
      centerTitle: true,
      title: const Text("Create Group"),
      leading: AppBarBackButton(
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: groupProvider.isLoading
              ? LoadingAnimationWidget.staggeredDotsWave(
                  color: Colors.blue,
                  size: 22,
                )
              : IconButton(
                  icon: const Icon(Icons.check_circle, size: 28),
                  // onPressed: createGroup,
                  onPressed: groupProvider.isLoading ? null : createGroup,
                ),
        )
      ],
    ),

    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
      
          /// GROUP IMAGE
          Center(
            child: Column(
              children: [
                DisplayUserImage(
                  finalFileImage: finalFileImage,
                  radius: 60,
                  onPressed: showBottomSheet,
                ),
                const SizedBox(height: 6),
                Text(
                  "Add Group Photo",
                  style: GoogleFonts.openSans(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                )
              ],
            ),
          ),
      
          const SizedBox(height: 10),
      
          /// GROUP TYPE
          buildGrouptype(),
      
          const SizedBox(height: 18),
      
          /// GROUP NAME
          TextField(
        controller: groupNameController,
        maxLength: 20,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: "Group Name",
          counterText: '',
          filled: true,
          fillColor: Theme.of(context).cardColor,
      
          border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: const Color.fromARGB(255, 81, 80, 80),
      ),
          ),
      
          enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: Color.fromARGB(255, 81, 80, 80),
      ),
          ),
      
          focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: Theme.of(context).primaryColor,
        width: 1.5,
      ),
          ),
      
          contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      
          const SizedBox(height: 14),
      
          /// GROUP DESCRIPTION
          TextField(
        controller: groupDescriptionController,
        maxLength: 20,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          hintText: "Group Description",
          counterText: '',
          filled: true,
          fillColor: Theme.of(context).cardColor,
      
          border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: Color.fromARGB(255, 81, 80, 80),
      ),
          ),
      
          enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: Color.fromARGB(255, 81, 80, 80),
      ),
          ),
      
          focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: Theme.of(context).primaryColor,
        width: 1.5,
      ),
          ),
      
          contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      
          const SizedBox(height: 10),
      
          /// SETTINGS
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: SettingsListTile(
                title: 'Group Settings',
                icon: CupertinoIcons.settings,
                iconContainerColor: Colors.blue,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    Constants.groupSettingsScreen,
                  );
                },
              ),
            ),
          ),
      
          const SizedBox(height: 5),
      
          /// MEMBERS TITLE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              "Selected Members",
              style: GoogleFonts.openSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      
          const SizedBox(height: 10),
      
          /// SEARCH
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: CupertinoSearchTextField()
            ),
      
          const SizedBox(height: 12),
      
          /// FRIEND LIST
          Expanded(
            child: Container(
              height: 330,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: FriendsList(
                viewType: FriendViewType.groupView,
              ),
            ),
          ),
      
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

 Column buildGrouptype() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      Text(
        "Group Type",
        style: GoogleFonts.openSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),

      const SizedBox(height: 8),

      Row(
        children: [

          Expanded(
            child: GroupTypeListTile(
              title: GroupType.private.name,
              value: GroupType.private,
              groupValue: groupValue,
              onChanged: (value) {
                setState(() {
                  groupValue = value!;
                });
              },
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: GroupTypeListTile(
              title: GroupType.public.name,
              value: GroupType.public,
              groupValue: groupValue,
              onChanged: (value) {
                setState(() {
                  groupValue = value!;
                });
              },
            ),
          ),
        ],
      ),
    ],
  );
}
}