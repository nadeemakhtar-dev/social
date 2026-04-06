import 'dart:io';
import 'package:path_provider/path_provider.dart';

class MediaStorage {

  static Future<String> save(File file, String messageID) async {

    final dir = await getExternalStorageDirectory();

    final path = "${dir!.path}/chat_media/$messageID.jpg";

    await file.copy(path);

    return path;
  }
}