import 'dart:async';
import 'dart:io';

import 'package:chat_app/core/services/cloudinary_service.dart';
import 'package:chat_app/features/message/data/data_sources/voice_recorder.dart';
import 'package:chat_app/features/message/domain/entities/voice_note.dart';
import 'package:chat_app/features/message/presentation/manager/voice_cubit/voice_cubit.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/voice_player.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const url = 'https://res.cloudinary.com/sample/video/upload/v1/note.m4a';

class TestRecorder extends VoiceRecorder {
  final Future<bool> permission;
  bool recording = false;
  TestRecorder(File draft, this.permission) {
    file = draft;
  }
  @override
  Future<bool> hasPermission() => permission;
  @override
  Future<void> start() async => recording = true;
  @override
  Stream<double> get levels => Stream.value(.3);
  @override
  Future<File?> finish() async {
    recording = false;
    return file;
  }

  @override
  Future<void> clear() async {
    recording = false;
    await super.clear();
  }
}

void main() {
  late Directory dir;
  late File draft;
  late Dio dio;
  late CloudinaryService media;
  late List<RequestOptions> requests;
  late String responseUrl;
  setUp(() {
    dir = Directory.systemTemp.createTempSync();
    draft = File('${dir.path}/private.m4a')..writeAsBytesSync([1, 2]);
    requests = [];
    responseUrl = url;
    dio = Dio()
      ..interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {'secure_url': responseUrl}));
      }));
    media = CloudinaryService(
        client: dio, cloud: 'sample', preset: 'demo', isSignedIn: () => true);
  });
  tearDown(() {
    dio.close();
    dir.deleteSync(recursive: true);
  });

  test('Unsigned multipart sends just the preset and file on the proper route',
      () async {
    expect(await media.upload(draft, audio: true), url);
    responseUrl = 'https://res.cloudinary.com/sample/image/upload/v1/a.png';
    final photo = File('${dir.path}/private.png')..writeAsBytesSync([1]);
    expect(await media.upload(photo), responseUrl);
    expect(requests.map((r) => r.uri.toString()), [
      'https://api.cloudinary.com/v1_1/sample/video/upload',
      'https://api.cloudinary.com/v1_1/sample/image/upload',
    ]);
    for (final r in requests) {
      final form = r.data as FormData;
      expect(Map.fromEntries(form.fields), {'upload_preset': 'demo'});
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, startsWith('attachment.'));
    }
  });
  test('No upload when logged out, over 10 MiB or wrong format', () async {
    final guest = CloudinaryService(client: dio, isSignedIn: () => false);
    await expectLater(
        guest.upload(draft, audio: true), throwsA(isA<UploadFailure>()));
    await expectLater(media.upload(draft), throwsA(isA<UploadFailure>()));
    draft.openSync(mode: FileMode.write)
      ..truncateSync(10 * 1024 * 1024 + 1)
      ..closeSync();
    await expectLater(
        media.upload(draft, audio: true), throwsA(isA<UploadFailure>()));
    expect(requests, isEmpty);
  });
  test('Rejects a different cloud in the upload response', () async {
    responseUrl = url.replaceFirst('sample', 'other');
    await expectLater(
        media.upload(draft, audio: true), throwsA(isA<UploadFailure>()));
  });
  test('Voice payload validates duration, source and samples', () {
    final payload = const VoiceNote(url, 3, [.2, .5]).encode();
    expect(VoiceNote.parse(payload)?.levels, [.2, .5]);
    for (final broken in [
      '{',
      payload.replaceFirst('https:', 'http:'),
      payload.replaceFirst('res.cloudinary.com', 'example.org'),
      payload.replaceFirst('video', 'image'),
      const VoiceNote(url, 121, []).encode()
    ]) {
      expect(VoiceNote.parse(broken), isNull);
    }
  });
  test('Denied permission returns to idle', () async {
    final cubit = VoiceCubit(media, TestRecorder(draft, Future.value(false)));
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.phase, VoicePhase.idle);
    expect(cubit.state.error, 'voice_permission');
    expect(requests, isEmpty);
  });
  test('Releasing while waiting for permission does not start recording',
      () async {
    final permission = Completer<bool>();
    final recorder = TestRecorder(draft, permission.future);
    final cubit = VoiceCubit(media, recorder);
    addTearDown(cubit.close);
    final pending = cubit.start();
    await cubit.finish();
    permission.complete(true);
    await pending;
    expect(recorder.recording, isFalse);
    expect(cubit.state.phase, VoicePhase.idle);
    expect(requests, isEmpty);
  });
  test('Cancel removes local draft without contacting Cloudinary', () async {
    final cubit = VoiceCubit(media, TestRecorder(draft, Future.value(true)));
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.phase, VoicePhase.recording);
    await cubit.cancel();
    expect(draft.existsSync(), isFalse);
    expect(requests, isEmpty);
  });
  test('Preview stays local and a failed message can retry without reupload',
      () async {
    final cubit = VoiceCubit(media, TestRecorder(draft, Future.value(true)));
    addTearDown(cubit.close);
    await cubit.start();
    await Future<void>.delayed(const Duration(milliseconds: 560));
    await cubit.finish();
    expect(cubit.state.phase, VoicePhase.preview);
    expect(requests, isEmpty);
    await cubit.send((_) async => throw StateError('offline'));
    expect(cubit.state.error, 'voice_send_failed');
    expect(draft.existsSync(), isTrue);
    String? sent;
    await cubit.send((payload) async {
      sent = payload;
    });
    expect(VoiceNote.parse(sent!)?.url, url);
    expect(requests, hasLength(1));
    expect(cubit.state.phase, VoicePhase.idle);
    expect(draft.existsSync(), isFalse);
  });
  testWidgets('Compact player can cycle speed before playback', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: SizedBox(
                width: 160,
                child: VoicePlayer(
                    source: url,
                    seconds: 65,
                    levels: [.1, .3],
                    color: Colors.black)))));
    expect(find.text('1:05'), findsOneWidget);
    for (final speed in ['1:05', '1.5×', '2×']) {
      await tester.tap(find.text(speed));
      await tester.pump();
    }
    expect(find.text('1×'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1:05'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
