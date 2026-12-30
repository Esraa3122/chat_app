import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/core/helpers/shared_prefrences.dart';
import 'package:chat_app/core/services/google_sign_in_service.dart';
import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/features/Login/presentation/screens/widgets/button_sign_in_with_google.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:chat_app/features/sign_up/domain/entities/user_entity.dart';
import 'package:chat_app/features/sign_up/domain/repositories/sign_up_repository.dart';
import 'package:chat_app/features/sign_up/domain/use_cases/google_login_use_case.dart';
import 'package:chat_app/features/sign_up/domain/use_cases/sign_up_use_case.dart';
import 'package:chat_app/features/sign_up/presentation/manager/sign_up_cubit/sign_up_cubit.dart';
import 'package:dartz/dartz.dart' show Either, Right, Left;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'more_screens_test.dart'
    show setUpMoreTests, TestTranslations, ReviewApp;

class _Google extends Fake implements SignUpRepository {
  bool returning = false;
  PhoneNumber? number;
  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle(
      {required RequestPhone requestPhone}) async {
    if (!returning) {
      number = await requestPhone();
      if (number == null) return const Left(SignInCancelled());
    }
    return Right(UserModel(
        uid: 'member',
        name: 'Member',
        email: 'test@example.org',
        phone: '1234567890',
        countryCode: '+20',
        gender: '',
        birthday: ''));
  }

  SignUpCubit create() => SignUpCubit(
      signUpUseCase: SignUpUseCase(repository: this),
      googleSignInUseCase: GoogleSignInUseCase(signUpRepository: this),
      cacheHelper: CacheHelper());
}

void main() {
  setUpMoreTests();
  test('Only this project can provide the public OAuth client', () {
    expect(
        GoogleSignInService.matchesProject(
            '123-ab_cd.apps.googleusercontent.com', '123'),
        isTrue);
    expect(
        GoogleSignInService.matchesProject(
            '123-client.apps.googleusercontent.com', '456'),
        isFalse);
    expect(
        GoogleSignInService.matchesProject(
            '123-a.apps.googleusercontent.com.example.org', '123'),
        isFalse);
  });
  test('Demo OAuth configuration stays scoped to its Android project', () {
    expect(GoogleSignInService.webClientFor('896533594906', override: ''),
        endsWith('.apps.googleusercontent.com'));
    expect(GoogleSignInService.webClientFor('123', override: ''), isNull);
    expect(
        () => GoogleSignInService.webClientFor('123',
            override: '456-client.apps.googleusercontent.com'),
        throwsA(isA<Exception>()));
    expect(
        GoogleSignInService.webClientFor('123',
            override: '123-abc.apps.googleusercontent.com'),
        '123-abc.apps.googleusercontent.com');
  });
  test('Returning Google profile signs in without another phone prompt',
      () async {
    final repo = _Google()..returning = true;
    final cubit = repo.create();
    addTearDown(cubit.close);
    await cubit.signInWithGoogle(() async => fail('Unexpected phone prompt'));
    expect(cubit.state, isA<GoogleSignInSuccess>());
  });
  test('Cancelling phone entry returns to idle without an error alert',
      () async {
    final cubit = _Google().create();
    addTearDown(cubit.close);
    await cubit.signInWithGoogle(() async => null);
    expect(cubit.state, isA<GoogleSignInInitial>());
  });
  testWidgets('New Google profile completes its phone from the original button',
      (tester) async {
    final repo = _Google();
    final router = GoRouter(routes: [
      GoRoute(
          path: '/',
          builder: (_, state) => Scaffold(
              body: BlocProvider(
                  create: (_) => repo.create(),
                  child: const GoogleSignInButton()))),
      GoRoute(
          path: AppRoutes.home,
          builder: (_, state) => const Scaffold(body: Text('Done'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(EasyLocalization(
        path: 'assets/languages',
        supportedLocales: const [Locale('en'), Locale('ar')],
        startLocale: const Locale('en'),
        saveLocale: false,
        assetLoader: TestTranslations(),
        child: ReviewApp(router)));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(GoogleSignInButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('enter_valid_number'.tr()), findsOneWidget);
    await tester.enterText(find.byType(TextField), '01234567890');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(repo.number?.key, '201234567890');
    expect(find.text('Done'), findsOneWidget);
  });
}
