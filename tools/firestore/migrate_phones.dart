// Run from the repo root as the project admin. Read-only unless --apply is given.
import 'dart:convert';
import 'dart:io';

import 'package:chat_app/core/validations/phone_number.dart';

typedef Json = Map<String, dynamic>;

class PhoneMigration {
  final String project;
  final bool emulator;
  final client = HttpClient();
  PhoneMigration(this.project, this.emulator);
  String get root => 'projects/$project/databases/(default)/documents';
  String get host =>
      emulator ? 'http://127.0.0.1:8778' : 'https://firestore.googleapis.com';
  String _token = '';

  Future<Json> call(String suffix, {Json? body}) async {
    final request = await client.openUrl(
        body == null ? 'GET' : 'POST', Uri.parse('$host/v1/$root$suffix'));
    request.followRedirects = false;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_token');
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      throw StateError(
          'Firestore HTTP ${response.statusCode}. Check project access and rerun the audit after concurrent changes.');
    }
    return jsonDecode(text) as Json;
  }

  Future<void> run(bool apply) async {
    if (emulator) {
      _token = 'owner';
    } else {
      final auth = await Process.run('gcloud', ['auth', 'print-access-token'],
          runInShell: Platform.isWindows);
      if (auth.exitCode != 0) {
        throw StateError(
            'Sign in to the Google Cloud CLI as an authorized admin.');
      }
      _token = auth.stdout.toString().trim();
    }
    String page = '';
    final byNumber = <String, List<Json>>{};
    var invalid = 0, current = 0, eligible = 0, duplicates = 0;
    do {
      final data = await call(
          '/users?pageSize=200&pageToken=${Uri.encodeQueryComponent(page)}');
      for (final doc in data['documents'] ?? const []) {
        final fields = doc['fields'];
        final uid = fields?['uid']?['stringValue'];
        final parsed = PhoneNumber.parse(fields?['phone']?['stringValue'] ?? '',
            fields?['country_code']?['stringValue'] ?? '+20');
        if (parsed == null ||
            uid == null ||
            doc['name'] != '$root/users/$uid') {
          invalid++;
          continue;
        }
        (byNumber[parsed.key] ??= []).add(doc);
      }
      page = data['nextPageToken'] ?? '';
    } while (page.isNotEmpty);

    for (final entry in byNumber.entries) {
      if (entry.value.length != 1) {
        duplicates += entry.value.length;
        continue;
      }
      final record = entry.value.single;
      final fields = record['fields'];
      if (fields['phone_version']?['integerValue'] == '2') {
        current++;
        continue;
      }
      final uid = fields['uid']['stringValue'] as String;
      final code = fields['country_code']?['stringValue'] ?? '+20';
      final phone = PhoneNumber.parse(fields['phone']['stringValue'], code)!;
      final previous = fields['phone_key']?['stringValue'] ?? '';
      eligible++;
      if (!apply) continue;
      final updated = {
        'phone_version': {'integerValue': '2'},
        'country_code': {'stringValue': '+${phone.dial}'},
        'phone': {'stringValue': phone.national},
        'phone_key': {'stringValue': phone.key}
      };
      // Abort the entire per-user write on a conflicting claim or changed profile.
      await call(':commit', body: {
        'writes': [
          {
            'update': {
              'name': '$root/phoneOwners/${phone.key}',
              'fields': {
                'uid': {'stringValue': uid}
              }
            },
            'currentDocument': {'exists': false}
          },
          {
            'update': {'name': record['name'], 'fields': updated},
            'updateMask': {'fieldPaths': updated.keys.toList()},
            'currentDocument': {'updateTime': record['updateTime']}
          },
          if (RegExp(r'^[0-9]{7,15}$').hasMatch(previous))
            {'delete': '$root/phoneLookup/$previous/entries/$uid'}
        ]
      });
    }
    stdout.writeln(
        'Project $project. Current $current. ${apply ? "Migrated" : "Eligible"} $eligible. Skipped duplicate profiles $duplicates. Invalid $invalid.');
  }
}

Future<void> main(List<String> args) async {
  final demo = args.contains('--emulator');
  final project =
      jsonDecode(File('.firebaserc').readAsStringSync())['projects']['default'];
  if (!demo && !args.contains('--project=$project')) {
    throw ArgumentError(
        'Specify --project=<project ID from .firebaserc>. Default mode is read-only.');
  }
  final migration = PhoneMigration(demo ? 'demo-echat' : project, demo);
  try {
    await migration.run(args.contains('--apply'));
  } finally {
    migration.client.close(force: true);
  }
}
