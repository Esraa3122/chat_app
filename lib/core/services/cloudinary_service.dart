import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UploadFailure implements Exception {
  final String key;
  const UploadFailure(this.key);
  @override
  String toString() => key.tr();
}

class CloudinaryService {
  final Dio _client;
  final String cloud;
  final String preset;
  final bool Function() signedIn;

  CloudinaryService({
    Dio? client,
    this.cloud = const String.fromEnvironment('CLOUDINARY_CLOUD_NAME',
        defaultValue: 'duljb1fz3'),
    this.preset = const String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET',
        defaultValue: 'echat_demo'),
    bool Function()? isSignedIn,
  })  : _client = client ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              sendTimeout: const Duration(seconds: 45),
              receiveTimeout: const Duration(seconds: 25),
              followRedirects: false,
            )),
        signedIn =
            isSignedIn ?? (() => FirebaseAuth.instance.currentUser != null);

  static bool validUrl(String url, {required bool audio, String? account}) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'res.cloudinary.com' ||
        uri.userInfo.isNotEmpty ||
        uri.port != 443) {
      return false;
    }
    final path = uri.pathSegments;
    return path.length >= 4 &&
        path.first.isNotEmpty &&
        (account == null || path.first == account) &&
        path[1] == (audio ? 'video' : 'image') &&
        path[2] == 'upload';
  }

  Future<String> upload(File file,
      {bool audio = false,
      CancelToken? cancelToken,
      ProgressCallback? onProgress}) async {
    if (!signedIn()) throw const UploadFailure('user_not_logged_in');
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(cloud) || preset.trim().isEmpty) {
      throw const UploadFailure('media_not_configured');
    }
    final extension = file.path.split('.').last.toLowerCase();
    final allowed =
        audio ? const ['m4a'] : const ['jpg', 'jpeg', 'png', 'webp'];
    final length = await file.length();
    if (length == 0 ||
        length > 10 * 1024 * 1024 ||
        !allowed.contains(extension)) {
      throw UploadFailure(audio ? 'voice_invalid' : 'image_invalid');
    }
    // Cloudinary uses the video resource type for audio-only files.
    final resource = audio ? 'video' : 'image';
    final form = FormData.fromMap({
      'upload_preset': preset,
      'file': await MultipartFile.fromFile(file.path,
          filename: 'attachment.$extension'),
    });
    try {
      final res = await _client.post<Map<String, dynamic>>(
        'https://api.cloudinary.com/v1_1/$cloud/$resource/upload',
        data: form,
        cancelToken: cancelToken,
        onSendProgress: onProgress,
      );
      final url = res.data?['secure_url'];
      if (url is! String || !validUrl(url, audio: audio, account: cloud)) {
        throw const UploadFailure('media_invalid_response');
      }
      return url;
    } on DioException catch (error) {
      final code = error.response?.statusCode;
      if (code == 400 || code == 401 || code == 403 || code == 404) {
        throw const UploadFailure('media_rejected');
      }
      throw const UploadFailure('media_failed');
    }
  }
}
