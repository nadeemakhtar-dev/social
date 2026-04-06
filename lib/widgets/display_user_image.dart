import 'dart:io';

import 'package:flutter/material.dart';
import 'package:social/utlities/assets_manager.dart';

class DisplayUserImage extends StatelessWidget {
  const DisplayUserImage({
    super.key,
  required this.finalFileImage,
  required this.radius,
  required this.onPressed
  });


final File? finalFileImage;
final double radius;
final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return finalFileImage == null
                  ? Stack(
                      children: [
                        CircleAvatar(
                          radius: radius, //64
                          backgroundImage: AssetImage(AssetsManager.userIcon),
                        ),
                        Positioned(
                          bottom: 10,
                          right: 0,
                          child: InkWell(
                            onTap: onPressed,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Theme.of(context).primaryColor,
                              child: Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        CircleAvatar(
                          radius: radius, //64
                          backgroundImage: FileImage(
                            File(finalFileImage!.path),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: onPressed,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Theme.of(context).primaryColor,
                              child: Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
  }
}