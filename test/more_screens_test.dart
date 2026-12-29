import "dart:io";
import "dart:convert";
import "package:flutter_test/flutter_test.dart";
import "package:chat_app/shared_widgets/app_version_text.dart";
import "package:chat_app/features/more/data/models/help_question_model.dart";
import "package:chat_app/features/more/presentation/screens/widgets/help_answer_sheet.dart";
import 'package:chat_app/config/app/app_cubit/app_cubit.dart';
import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/config/routes/based_rout.dart';
import 'package:chat_app/config/themes/app_theme.dart';
import 'package:chat_app/core/helpers/shared_prefrences.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/more/presentation/manager/more_cubit/more_cubit.dart';
import 'package:chat_app/features/more/presentation/screens/more_screen.dart';
import 'package:chat_app/features/more/presentation/screens/about_app_screen.dart';
import 'package:chat_app/features/more/presentation/screens/help_center_screen.dart';
import 'package:chat_app/features/splash/presentation/views/splash_screen.dart';
import 'package:chat_app/features/splash/presentation/views/onbording_screen.dart';
import 'package:chat_app/injection_container.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewApp extends StatelessWidget {
  final GoRouter router;
  final bool dark;
  const ReviewApp(this.router, {super.key, this.dark = false});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (_, child) {
          final theme = dark ? themeDark() : themeLight();
          return MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => AppCubit()..isDark = dark),
                BlocProvider(
                    create: (_) => MoreCubit(cacheHelper: CacheHelper())),
              ],
              child: MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  theme: theme.copyWith(
                      textTheme: theme.textTheme.apply(
                          fontFamily: FontFamilyHelper.getLocalizedFontFamily(
                              context))),
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: context.localizationDelegates,
                  routerConfig: router));
        });
  }
}

GoRouter reviewRouter(String start, PageController controller) =>
    GoRouter(initialLocation: start, routes: [
      GoRoute(
          path: '/more',
          builder: (context, state) => Scaffold(
                body: SafeArea(
                  child: PageView(
                    controller: controller,
                    children: [
                      const Text('Chats destination'),
                      const Text('Groups destination'),
                      const Text('Profile destination'),
                      MoreScreen(onTabTapped: controller.jumpToPage),
                    ],
                  ),
                ),
              )),
      GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen()),
      GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen()),
      GoRoute(
          path: AppRoutes.login,
          builder: (context, state) =>
              const Scaffold(body: Text('Login destination'))),
      GoRoute(
          path: AppRoutes.aboutApp,
          pageBuilder: (context, state) => fadeScaleTransitionPage(
              key: state.pageKey, child: const AboutAppScreen())),
      GoRoute(
          path: AppRoutes.helpCenter,
          pageBuilder: (context, state) => fadeScaleTransitionPage(
              key: state.pageKey, child: const HelpCenterScreen())),
    ]);

class TestTranslations extends AssetLoader {
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync());
}

Future<GoRouter> startScreen(WidgetTester tester, String path,
    {bool arabic = false}) async {
  tester.view.physicalSize = const Size(340, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final controller = PageController(initialPage: 3);
  addTearDown(controller.dispose);
  final router = reviewRouter(path, controller);
  addTearDown(router.dispose);
  final locale = Locale(arabic ? 'ar' : 'en');
  await tester.pumpWidget(EasyLocalization(
      path: 'assets/languages',
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: locale,
      saveLocale: false,
      assetLoader: TestTranslations(),
      child: ReviewApp(router, dark: arabic)));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  return router;
}

void setUpMoreTests() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    getIt.registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance());
  });
  tearDownAll(() async {
    await getIt.reset();
  });
}

void main() {
  setUpMoreTests();
  test('About version and both FAQ translations match the project', () {
    expect(File('pubspec.yaml').readAsStringSync(),
        contains('version: ${AppVersionText.version}+'));
    for (final lang in ['en', 'ar']) {
      final data =
          jsonDecode(File('assets/languages/$lang.json').readAsStringSync());
      for (final model in helpQuestions) {
        expect(data[model.question], isNotEmpty);
        expect(data[model.answer], isNotEmpty);
        expect(data[model.category], isNotEmpty);
      }
    }
  });
  testWidgets('More opens About and Help and returns without replacing More',
      (tester) async {
    final router = await startScreen(tester, '/more');
    await tester.tap(find.text('About App'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutAppScreen), findsOneWidget);
    expect(find.textContaining(AppVersionText.version), findsOneWidget);
    await tester.tap(find.text('Help Center'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpCenterScreen), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(MoreScreen), findsOneWidget);
    await tester.tap(find.text('Help Center'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpCenterScreen), findsOneWidget);
  });
  testWidgets('Filter, search, read an answer, clear an empty result',
      (tester) async {
    await startScreen(tester, AppRoutes.helpCenter);
    await tester.ensureVisible(find.text('Chats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chats'));
    await tester.pumpAndSettle();
    expect(find.textContaining('specific message'), findsOneWidget);
    expect(find.textContaining('password'), findsNothing);
    await tester.enterText(find.byType(TextField), 'SWIPE');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('specific message'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpAnswerSheet), findsOneWidget);
    expect(find.textContaining('swipe a received'), findsOneWidget);
    await tester.tapAt(const Offset(12, 40));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'no such question');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show all questions'));
    await tester.pumpAndSettle();
    expect(find.textContaining('new account'), findsOneWidget);
  });
  testWidgets('Arabic dark layout searches and displays answers in RTL',
      (tester) async {
    await startScreen(tester, AppRoutes.helpCenter, arabic: true);
    expect(find.text('مركز المساعدة'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'استعيدها');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('نسيت كلمة المرور'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpAnswerSheet), findsOneWidget);
    expect(find.textContaining('مجلد الرسائل'), findsOneWidget);
  });
  testWidgets(
      'Skip keeps the original last-page destination and Next opens login',
      (tester) async {
    await startScreen(tester, AppRoutes.onboarding);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cross-Platform'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Login destination'), findsOneWidget);
  });
  testWidgets(
      'Splash plays before onboarding and Get started still opens login',
      (tester) async {
    await startScreen(tester, AppRoutes.splash);
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Login destination'), findsOneWidget);
  });
}
