import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/features/chats/domain/use_cases/create_chats_use_case.dart';
import 'package:chat_app/features/chats/domain/use_cases/search_chats_use_case.dart';
import 'package:chat_app/features/sign_up/domain/entities/user_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'create_chats_state.dart';

class CreateChatsCubit extends Cubit<CreateChatsState> {
  final CreateChatsUseCase createChatsUseCase;
  final SearchUsersUseCase searchUsersUseCase;

  final TextEditingController phoneController = TextEditingController();

  final ValueNotifier<String> selectedCountryCode =
      ValueNotifier<String>('+20');

  CreateChatsCubit({
    required this.createChatsUseCase,
    required this.searchUsersUseCase,
  }) : super(CreateChatsInitial());

  void updateCountryCode(String code) {
    selectedCountryCode.value = code;
    searchUsers(phoneController.text);
  }

  int _searchId = 0;
  Future<void> searchUsers(String phone) async {
    final request = ++_searchId;
    if (phone.isEmpty) {
      emit(CreateChatsInitial());
      return;
    }

    emit(UsersSearchingState());

    final fullPhoneForSearch =
        PhoneNumber.parse(phone, selectedCountryCode.value);
    if (fullPhoneForSearch == null) {
      emit(CreateChatsInitial());
      return;
    }

    final result = await searchUsersUseCase.call(fullPhoneForSearch);
    if (isClosed || request != _searchId) return;

    result.fold(
      (failure) {
        emit(CreateChatsErrorState(errMsg: failure.massage));
      },
      (usersList) {
        emit(UsersSearchSuccessState(foundUsers: usersList));
      },
    );
  }

  Future<void> createChat(String phone) async {
    emit(CreateChatsLoadingState());

    final fullPhone = PhoneNumber.parse(phone, selectedCountryCode.value);
    if (fullPhone == null) {
      emit(CreateChatsInitial());
      return;
    }

    final result = await createChatsUseCase.call(fullPhone);

    result.fold((failure) {
      emit(CreateChatsErrorState(errMsg: failure.massage));
    }, (chatRoomData) {
      emit(CreateChatsSuccessState(chatsEntity: chatRoomData));
    });
  }
}
