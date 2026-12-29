import 'dart:async';

import 'package:chat_app/core/error/firebase_error_logger.dart';
import 'package:chat_app/core/helpers/shared_prefrences.dart';
import 'package:chat_app/features/chats/domain/entities/chats_entity.dart';
import 'package:chat_app/features/chats/domain/use_cases/get_chat_use_case.dart';
import 'package:chat_app/injection_container.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'get_chats_state.dart';

class GetChatsCubit extends Cubit<GetChatsState> {
  final GetChatsUseCase getChatsUseCase;
  final FirebaseAuth _auth;
  StreamSubscription? _chatSubscription;
  int _request = 0;

  GetChatsCubit({required this.getChatsUseCase, FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance,
        super(GetChatsInitial());

  Future<void> fetchChats() async {
    if (isClosed) return;
    final request = ++_request;
    bool isCurrent() => !isClosed && request == _request;

    _chatSubscription?.cancel();
    emit(GetChatsLoading());

    final user = await _waitForUser();
    if (!isCurrent()) return;
    if (user == null) {
      emit(GetChatsError(errMsg: 'user_is_not_logged_in'.tr()));
      return;
    }

    try {
      await user.getIdToken(true);
    } catch (e, stackTrace) {
      if (!isCurrent()) return;
      printFirebaseError(e, stackTrace);
      await _clearSession();
      if (isCurrent()) {
        emit(GetChatsError(errMsg: 'user_is_not_logged_in'.tr()));
      }
      return;
    }

    if (!isCurrent()) return;
    _chatSubscription = getChatsUseCase.call().listen((eitherResult) {
      if (!isCurrent()) return;
      eitherResult.fold(
        (failure) async {
          if (failure.massage.contains('permission-denied')) {
            await _clearSession();
          }
          if (isCurrent()) emit(GetChatsError(errMsg: failure.massage));
        },
        (chatsList) {
          emit(GetChatsSuccess(chatsList: chatsList));
        },
      );
    }, onError: (error) async {
      if (!isCurrent()) return;
      printFirebaseError(error);
      if (error.toString().contains('permission-denied')) {
        await _clearSession();
      }
      if (isCurrent()) emit(GetChatsError(errMsg: error.toString()));
    });
  }

  Future<User?> _waitForUser() async {
    final current = _auth.currentUser;
    if (current != null) return current;

    try {
      return await _auth
          .authStateChanges()
          .firstWhere((user) => user != null)
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearSession() async {
    await _auth.signOut();
    await getIt<CacheHelper>().saveData(key: 'isLoggedIn', val: false);
  }

  @override
  Future<void> close() {
    _chatSubscription?.cancel();
    return super.close();
  }
}
