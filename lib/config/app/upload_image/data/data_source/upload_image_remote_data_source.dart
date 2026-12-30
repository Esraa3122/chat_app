import 'dart:io';

import 'package:chat_app/config/app/upload_image/data/model/upload_image_response.dart';
import 'package:chat_app/core/services/cloudinary_service.dart';
import 'package:share_plus/share_plus.dart';

abstract class UploadImageRemoteDataSource {
  Future<UploadImageModel> postImage(XFile imageXFile);
}

class UploadImageRemoteDataSourceImpl implements UploadImageRemoteDataSource {
  final CloudinaryService service;
  UploadImageRemoteDataSourceImpl(this.service);

  @override
  Future<UploadImageModel> postImage(XFile imageXFile) async {
    final url = await service.upload(File(imageXFile.path));
    return UploadImageModel(body: 'OK', photo: url);
  }
}
