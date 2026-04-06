import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:rounded_loading_button_plus/rounded_loading_button.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/Constants.dart';
import 'package:social/utlities/assets_manager.dart';
import 'package:holdbutton/holdbutton.dart';
import 'package:social/utlities/global_methods.dart';
import 'package:social/widgets/display_user_image.dart';

class UserInformationScreen extends StatefulWidget {
  const UserInformationScreen({super.key});

  @override
  State<UserInformationScreen> createState() => _UserInformationScreenState();
}

class _GenderTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _GenderTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = selected
        ? Theme.of(context).primaryColor
        : Theme.of(context).textTheme.bodyMedium!.color;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textColor, size: 18),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 6),
              if (selected)
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).primaryColor,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserInformationScreenState extends State<UserInformationScreen> {
  final RoundedLoadingButtonController _btnController =
      RoundedLoadingButtonController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _aboutMeController = TextEditingController();
  String? _selectedGender = 'male';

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

  popContext() {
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
          height: MediaQuery.of(context).size.height * 0.17,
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
    _btnController.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile Setup'),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 15.0,
                right: 15.0,
                top: 16.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DisplayUserImage(
                        finalFileImage: finalFileImage,
                        radius: 64,
                        onPressed: () {
                          showBottomSheet();
                        },
                      ),
                      SizedBox(height: 20),

                     ElegantInput(
  label: "Full Name",
  controller: _nameController,
),


                      SizedBox(height: 10),

                      ElegantInput(
  label: "About you",
  controller: _aboutMeController,
  maxLines: 4,
),
                      SizedBox(height: 16),

                      // Gender selection tiles
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Text(
                            'Gender',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          _GenderTile(
                            label: 'Male',
                            icon: Icons.male,
                            selected: _selectedGender == 'male',
                            onTap: () =>
                                setState(() => _selectedGender = 'male'),
                          ),
                          SizedBox(width: 8),
                          _GenderTile(
                            label: 'Female',
                            icon: Icons.female,
                            selected: _selectedGender == 'female',
                            onTap: () =>
                                setState(() => _selectedGender = 'female'),
                          ),
                          SizedBox(width: 8),
                          _GenderTile(
                            label: 'Other',
                            icon: Icons.transgender,
                            selected: _selectedGender == 'other',
                            onTap: () =>
                                setState(() => _selectedGender = 'other'),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      SizedBox(height: 20),
                      RoundedLoadingButton(
                        controller: _btnController,
                        color: Colors.blue[800],
                        successIcon: Icons.check,
                        failedIcon: Icons.close,
                        successColor: Colors.green,
                        errorColor: Colors.red,
                        resetDuration: Duration(seconds: 5),
                        onPressed: () {
                          // Handle button press
                          if (_nameController.text.isEmpty ||
                              _nameController.text.length < 3) {
                            showSnackBar(context, "Please enter your name ");
                            _btnController.reset();
                            return;
                          }
                          //save user data to firestore

                          saveUserDateToFireStore();
                        },
                        child: Text(
                          'Continue',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.copyWith(color: Colors.white),
                        ),
                      ),

                      Expanded(child: SizedBox.shrink()),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void saveUserDateToFireStore() async {
    final authProvider = context.read<AuthenticationProvider>();

    UserModel userModel = UserModel(
      uid: authProvider.uid!,
      name: _nameController.text.trim(),
      phoneNumber: authProvider.phoneNumber!,
      image: "",
      avatar: "",
      imageLocalPath: "",
      gender: _selectedGender ?? 'male',
      token: "",
      aboutMe: _aboutMeController.text.trim(),
      lastSeen: "",
      createdAt: "",
      isOnline: true,
      friendsUIDs: [],
      friendRequestsUIDs: [],
      sentFriendRequestsUIDs: [],
    );

    authProvider.saveUserDataToFirestore(
      userModel: userModel,
      fileImage: finalFileImage,
      onSuccess: () async {
        _btnController.success();

        await authProvider.saveUserDataToSharedPreferences();
        navigateToHomeScreen();
      },
      onFail: () async {
        _btnController.error();
        showSnackBar(context, "Failed to save user Data");
        await Future.delayed(Duration(seconds: 2));
        _btnController.reset();
      },
    );
  }

  void navigateToHomeScreen() {
    Navigator.of(context).pushReplacementNamed(Constants.homeScreen);
  }
}

class ElegantInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;

  const ElegantInput({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(.2),
        ),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: .2,
        ),
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          labelStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
