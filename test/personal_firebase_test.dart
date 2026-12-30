import 'dart:convert';
import 'dart:io';

import 'package:chat_app/features/sign_up/data/data_sources/profile_store.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('The Android build and Firebase CLI target the same project', () {
    final google =
        jsonDecode(File('android/app/google-services.json').readAsStringSync());
    final config = jsonDecode(File('.firebaserc').readAsStringSync());
    final name = google['client'][0]['client_info']['android_client_info']
        ['package_name'];
    expect(name, 'com.esraamosad.echat');
    expect(File('android/app/build.gradle').readAsStringSync(),
        contains('applicationId "$name"'));
    expect(google['project_info']['project_id'], config['projects']['default']);
    expect(google.containsKey('private_key'), isFalse);
  });

  test('Shared directory entries contain no private profile fields', () {
    final user = UserModel(
        uid: 'demo',
        name: 'Demo',
        email: 'test@example.org',
        phone: '01234567890',
        countryCode: '+20',
        gender: 'test',
        birthday: 'test');
    expect(ProfileStore.directoryEntry(user), {
      'uid': 'demo',
      'name': 'Demo',
      'profile_pic_url': null,
    });
    expect(
        ProfileStore.requirePhone('012 345-67890', '+20').key, '201234567890');
  });
}
