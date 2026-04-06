import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:social/models/user_model.dart';

class CachedUserAvatar extends StatelessWidget {
  final UserModel user;
  final double radius;
  final VoidCallback? onTap;

  const CachedUserAvatar({
    super.key,
    required this.user,
    this.radius = 25,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider imageProvider;

    if (user.imageLocalPath != null &&
        File(user.imageLocalPath!).existsSync()) {
      imageProvider = FileImage(File(user.imageLocalPath!));
    } else {
      imageProvider = CachedNetworkImageProvider(user.image);
    }

    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: radius,
        backgroundImage: imageProvider,
      ),
    );
  }
}