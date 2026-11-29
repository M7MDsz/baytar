import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase.dart';

/// A file the user picked. On a phone it has a [path]; in a browser there is no file path, only its [bytes].
class PickedFile {
  const PickedFile({required this.name, required this.size, this.path, this.bytes});

  /// The file's own name, with its extension (on the web the only place the extension is kept).
  final String name;
  final int size;
  final String? path;
  final Uint8List? bytes;

  String get extension => extensionOf(name);
}

/// Uploads a picked file: its bytes in a browser, the file itself on a phone.
Future<String> uploadPicked(String bucket, String path, PickedFile file, {String? contentType}) => file.bytes != null
    ? uploadBytes(bucket, path, file.bytes!, contentType: contentType)
    : uploadFile(bucket, path, File(file.path!), contentType: contentType);

/// Uploads an image_picker file. In a browser its path is a blob: URL, so it is read as bytes; dart:io's File
/// does not exist there.
Future<String> uploadXFile(String bucket, String path, XFile file, {String? contentType}) async => kIsWeb
    ? uploadBytes(bucket, path, await file.readAsBytes(), contentType: contentType)
    : uploadFile(bucket, path, File(file.path), contentType: contentType);

/// An image the user just picked, for a preview: the blob: URL in a browser, the file on a phone.
ImageProvider pickedImage(String localPath) => kIsWeb ? NetworkImage(localPath) : FileImage(File(localPath));

/// Every private bucket keeps a user's files under `<user id>/...`; the storage policies check that prefix.
String userFilePath(String folder, String extension) {
  final stamp = DateTime.now().millisecondsSinceEpoch;
  // 2^32 as a literal: on the web `1 << 32` is 0 (JavaScript shifts are 32-bit) and nextInt(0) throws.
  final salt = Random().nextInt(0x100000000).toRadixString(16);
  return '$currentUserId/$folder/$stamp-$salt.${extension.toLowerCase()}';
}

Future<String> uploadFile(String bucket, String path, File file, {String? contentType}) async {
  await db.storage.from(bucket).upload(
        path,
        file,
        fileOptions: FileOptions(contentType: contentType, upsert: true),
      );
  return path;
}

Future<String> uploadBytes(String bucket, String path, Uint8List bytes, {String? contentType}) async {
  await db.storage.from(bucket).uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: contentType, upsert: true),
      );
  return path;
}

Future<String> signedUrl(String bucket, String path) =>
    db.storage.from(bucket).createSignedUrl(path, 60 * 60);

String extensionOf(String filePath) {
  final dot = filePath.lastIndexOf('.');
  return dot < 0 ? '' : filePath.substring(dot + 1).toLowerCase();
}
