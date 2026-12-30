import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/core/usecases/usecase.dart';
import 'package:chat_app/features/chats/domain/repositories/chats_repositories.dart';
import 'package:chat_app/features/sign_up/domain/entities/user_entity.dart';
import 'package:dartz/dartz.dart';

class SearchUsersUseCase implements UseCase<List<UserEntity>, PhoneNumber> {
  final ChatsRepositories repository;

  SearchUsersUseCase({required this.repository});

  @override
  Future<Either<Failure, List<UserEntity>>> call(PhoneNumber phone) async {
    return await repository.searchUserByPhone(phone: phone);
  }
}
