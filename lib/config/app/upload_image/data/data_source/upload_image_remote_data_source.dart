import 'dart:io';

import 'package:chat_app/config/app/upload_image/data/model/upload_image_response.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:share_plus/share_plus.dart';

abstract class UploadImageRemoteDataSource {
  Future<UploadImageModel> postImage(XFile imageXFile);
}

class UploadImageRemoteDataSourceImpl implements UploadImageRemoteDataSource {
  @override
  Future<UploadImageModel> postImage(XFile imageXFile) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to upload a photo.');
    final extension = imageXFile.name.split('.').last.toLowerCase();
    const formats = {
      'jpg': 'jpeg',
      'jpeg': 'jpeg',
      'png': 'png',
      'webp': 'webp'
    };
    if (!formats.containsKey(extension) ||
        await imageXFile.length() > 10 * 1024 * 1024) {
      throw const FormatException(
          'Choose a JPG, PNG or WebP image up to 10 MB.');
    }
    final id = FirebaseFirestore.instance.collection('uploads').doc().id;
    final storage = FirebaseStorage.instance;
    storage.setMaxUploadRetryTime(const Duration(seconds: 30));
    final ref = storage.ref('photos/$uid/$id.$extension');
    final result = await ref.putFile(
      File(imageXFile.path),
      SettableMetadata(contentType: 'image/${formats[extension]}'),
    );
    return UploadImageModel(
        body: 'OK', photo: await result.ref.getDownloadURL());
  }
}
