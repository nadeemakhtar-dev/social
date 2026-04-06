import 'dart:io';

import 'package:avatar_maker/avatar_maker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:social/models/user_model.dart';
import 'package:social/providers/authentication_provider.dart';
import 'package:social/utlities/global_methods.dart';

class AvatarSelectionScreen extends StatefulWidget {
  final AvatarMakerController controller;
  final String gender;
  final UserModel userModel;

  const AvatarSelectionScreen({
    super.key,
    required this.controller,
    required this.gender,
    required this.userModel
  });

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {

@override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
 
  Future<String> saveAvatarSvg(AvatarMakerController controller) async {
  // 🔥 get SVG directly from controller
  final svg = controller.getAvatarSVGSync();

  final dir = await getApplicationDocumentsDirectory();

  final file = File('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.svg');

  await file.writeAsString(svg);

  return file.path;
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: Colors.black54
        ),
        title:  Text("Create Avatar",style: GoogleFonts.mavenPro(
          fontSize: 20,
          color: Colors.black54
        ),),
        backgroundColor: Colors.white,

        actions: [
       IconButton(

        onPressed: () async {
  final svgString = widget.controller.getAvatarSVGSync();

  await context
      .read<AuthenticationProvider>()
      .updateAvatar(svgString);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text("Avatar saved successfully 🎉"),
    ),
  );
},
    // onPressed: () async {
    //   final svgString = widget.controller.getAvatarSVGSync();

    //   // ✅ Save in model
    //   widget.userModel.avatar = svgString;

    //   // ✅ Show success snackbar (NO navigation)
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text(
    //         "Avatar saved successfully 🎉",
    //         style: GoogleFonts.mavenPro(),
    //       ),
    //       behavior: SnackBarBehavior.floating,
    //       duration: const Duration(seconds: 2),
    //     ),
    //   );
    // },
    icon: const Icon(Icons.bookmark_added_rounded),
  )
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 🔥 Avatar Preview Card
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.grey.shade200
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  AvatarMakerAvatar(
                    controller: widget.controller,
                    radius: 100,
                    // backgroundColor: isDark ? Colors.black : Colors.white,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Preview",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 Customizer Section
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white
                      : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                ),
                child: AvatarMakerCustomizer(
                  controller: widget.controller,
                ),
              ),
            ),
          ],
        ),
      ),

      // 🔥 Bottom CTA (clean UX)
      // bottomNavigationBar: SafeArea(
      //   child: Padding(
      //     padding: const EdgeInsets.all(16),
      //     child: ElevatedButton(
      //       style: ElevatedButton.styleFrom(
      //         padding: const EdgeInsets.symmetric(vertical: 14),
      //         shape: RoundedRectangleBorder(
      //           borderRadius: BorderRadius.circular(14),
      //         ),
      //       ),
      //       onPressed: () {
      //         Navigator.pop(context);
      //       },
      //       child: const Text(
      //         "Save Avatar",
      //         style: TextStyle(fontSize: 16),
      //       ),
      //     ),
      //   ),
      // ),
    );
  }
}