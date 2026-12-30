import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/features/sign_up/domain/entities/user_entity.dart';
import 'package:chat_app/features/sign_up/domain/repositories/sign_up_repository.dart';
import 'package:dartz/dartz.dart';

class GoogleSignInUseCase {
  final SignUpRepository signUpRepository;

  GoogleSignInUseCase({required this.signUpRepository});

  Future<Either<Failure, UserEntity>> call(
      {required RequestPhone requestPhone}) async {
    return await signUpRepository.signInWithGoogle(
      requestPhone: requestPhone,
    );
  }
}
