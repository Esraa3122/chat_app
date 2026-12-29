import 'dart:async';

import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/features/chats/domain/entities/chats_entity.dart';
import 'package:chat_app/features/chats/domain/use_cases/get_chat_use_case.dart';
import 'package:chat_app/features/chats/presentation/manager/get_chats_cubit/get_chats_cubit.dart';
import 'package:chat_app/features/groups/domain/entities/groups_entity.dart';
import 'package:chat_app/features/groups/domain/use_cases/create_groups_use_case.dart';
import 'package:chat_app/features/groups/domain/use_cases/get_all_users_use_case.dart';
import 'package:chat_app/features/groups/domain/use_cases/get_groups_use_case.dart';
import 'package:chat_app/features/groups/presentation/manager/groups_cubit/groups_cubit.dart';
import 'package:dartz/dartz.dart' show Either, Right;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _Create extends Fake implements CreateGroupsUseCase {}

class _Users extends Fake implements GetAllUsersUseCase {}

class _Groups extends Fake implements GetGroupsUseCase {
  final streams = <StreamController<Either<Failure, List<GroupsEntity>>>>[];
  @override
  Stream<Either<Failure, List<GroupsEntity>>> call() {
    final stream =
        StreamController<Either<Failure, List<GroupsEntity>>>(sync: true);
    streams.add(stream);
    return stream.stream;
  }
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  final _User currentUser = _User();
}

class _User extends Fake implements User {
  final pending = <Completer<String?>>[];

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) {
    final token = Completer<String?>();
    pending.add(token);
    return token.future;
  }
}

class _Chats extends Fake implements GetChatsUseCase {
  final streams = <StreamController<Either<Failure, List<ChatsEntity>>>>[];

  @override
  Stream<Either<Failure, List<ChatsEntity>>> call() {
    final stream =
        StreamController<Either<Failure, List<ChatsEntity>>>(sync: true);
    streams.add(stream);
    return stream.stream;
  }
}

void main() {
  test('Chats ignore late requests and stop listening on close', () async {
    final source = _Chats();
    final auth = _Auth();
    final cubit = GetChatsCubit(getChatsUseCase: source, auth: auth);
    final pending = auth.currentUser.pending;
    final first = cubit.fetchChats();
    await Future<void>.delayed(Duration.zero);
    final second = cubit.fetchChats();
    await Future<void>.delayed(Duration.zero);
    pending.last.complete('newer');
    await second;
    pending.first.complete('older');
    await first;
    expect(source.streams.length, 1);
    final refresh = cubit.fetchChats();
    await Future<void>.delayed(Duration.zero);
    pending.last.complete('fresh');
    await refresh;
    expect(source.streams.first.hasListener, isFalse);
    source.streams.last.add(const Right([]));
    expect(cubit.state, isA<GetChatsSuccess>());
    await cubit.close();
    for (final stream in source.streams) {
      expect(stream.hasListener, isFalse);
      await stream.close();
    }
  });

  test('Closing during token refresh cannot start a new chat subscription',
      () async {
    final source = _Chats();
    final auth = _Auth();
    final cubit = GetChatsCubit(getChatsUseCase: source, auth: auth);
    final refresh = cubit.fetchChats();
    await Future<void>.delayed(Duration.zero);
    await cubit.close();
    auth.currentUser.pending.single.complete('late');
    await refresh;
    expect(source.streams, isEmpty);
  });

  test('Refreshing groups keeps only one listener and close cancels it',
      () async {
    final source = _Groups();
    final cubit = GroupsCubit(
        createGroupsUseCase: _Create(),
        getGroupsUseCase: source,
        getAllUsersUseCase: _Users());
    for (int i = 0; i < 10; i++) {
      cubit.fetchGroups();
    }
    final listeners = source.streams.where((item) => item.hasListener).length;
    source.streams.last.add(const Right([]));
    expect(cubit.state, isA<GroupsLoaded>());
    await cubit.close();
    final remaining = source.streams.where((item) => item.hasListener).length;
    for (final controller in source.streams) {
      await controller.close();
    }
    expect([listeners, remaining], [1, 0]);
  });
}
