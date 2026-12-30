import 'dart:async';

import 'package:chat_app/core/app_constants/story_constants.dart';
import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/features/groups/data/data_sources/group_directory.dart';
import 'package:chat_app/features/groups/data/models/groups_model.dart';
import 'package:chat_app/features/post_details/data/model/comment_model.dart';
import 'package:chat_app/features/post_details/domain/entities/comment_entity.dart';
import 'package:chat_app/features/post_details/domain/repositories/comments_repository.dart';
import 'package:chat_app/features/post_details/domain/use_case/add_comment_usecase.dart';
import 'package:chat_app/features/post_details/domain/use_case/get_comments_usecase.dart';
import 'package:chat_app/features/post_details/domain/use_case/toggle_comment_like_usecase.dart';
import 'package:chat_app/features/post_details/presentation/manager/comments_cubit/comments_cubit.dart';
import 'package:chat_app/features/profile/presentation/manager/cubit/profile_cubit.dart';
import 'package:chat_app/features/profile/presentation/screens/widgets/user_posts_section.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:chat_app/features/social/data/models/story_model.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:chat_app/features/social/presentation/manager/social_cubit/social_cubit.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/posts/comments_bottom_sheet.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/stories/list_of_color_story.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import 'more_screens_test.dart'
    show ReviewApp, TestTranslations, setUpMoreTests;

final me = UserModel(
    uid: 'me',
    name: 'Alex',
    email: 'example@example.org',
    phone: '1234567890',
    countryCode: '+20',
    gender: '',
    birthday: '');
final post =
    SocialEntity(id: 'p', userId: 'a', userName: 'A', postText: 'Hello');
CommentModel entry(String id, {String? parent}) => CommentModel.fromJson({
      'id': id,
      'user_id': 'a',
      'user_name': 'Maya',
      'post_id': 'p',
      'comment_text': 'Hello',
      if (parent != null) 'parent_id': parent,
    });

class _Database extends Fake implements FirebaseFirestore {}

class _Directory extends GroupDirectory {
  _Directory() : super(_Database());
  int subscriptions = 0;
  final events = StreamController<Profiles>.broadcast();
  @override
  Stream<Profiles> watch(List<String> ids) {
    subscriptions++;
    return events.stream;
  }
}

class _Feed extends Cubit<SocialState> implements SocialCubit {
  _Feed() : super(SocialLoaded([post]));
  @override
  List<SocialEntity> allPosts = [post];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends Cubit<ProfileState> implements ProfileCubit {
  _Profile() : super(ProfileLoaded(me));
  @override
  UserModel get currentUser => me;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Comments implements CommentsRepository {
  final root = entry('root');
  CommentEntity? saved;
  int taps = 0;
  bool failed = false;
  final wait = Completer<void>();
  @override
  Stream<Either<Failure, List<CommentEntity>>> getComments(String postId) =>
      Stream.value(Right([root]));
  @override
  Future<Either<Failure, void>> addComment(CommentEntity comment) async {
    if (failed) return const Left(ServerFailure('Try again'));
    saved = comment;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> toggleLike(
      String postId, String commentId) async {
    taps++;
    await wait.future;
    return const Right(null);
  }

  CommentsCubit start() => CommentsCubit(
      getCommentsUseCase: GetCommentsUseCase(commentsRepository: this),
      addCommentUseCase: AddCommentUseCase(commentsRepository: this),
      toggleLikeUseCase: ToggleCommentLikeUseCase(this))
    ..fetchComments('p');
}

Future<void> showPage(WidgetTester tester, Widget child,
    {bool arabic = false}) async {
  tester.view.physicalSize = const Size(320, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (context, state) => Scaffold(body: child))
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(EasyLocalization(
      path: 'assets/languages',
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: Locale(arabic ? 'ar' : 'en'),
      saveLocale: false,
      assetLoader: TestTranslations(),
      child: ReviewApp(router, dark: arabic)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpMoreTests();
  test('An open group reacts to profile edits without new messages', () async {
    final directory = _Directory();
    final rooms = StreamController<List<GroupsModel>>();
    final group = GroupsModel.fromJson({
      'members': ['member'],
      'member_names': ['Old']
    });
    final seen = <String>[];
    final sub = directory
        .bind(rooms.stream)
        .listen((result) => seen.add(result.single.memberNames.single));
    rooms.add([group]);
    await Future<void>.delayed(Duration.zero);
    directory.events.add({
      'member': {'name': 'Alex'}
    });
    await Future<void>.delayed(Duration.zero);
    directory.events.add({
      'member': {'name': 'Maya'}
    });
    await Future<void>.delayed(Duration.zero);
    expect(seen, ['Alex', 'Maya']);
    rooms.add([group]);
    await Future<void>.delayed(Duration.zero);
    expect(directory.subscriptions, 1);
    await sub.cancel();
    expect(directory.events.hasListener, isFalse);
    await rooms.close();
    await directory.events.close();
  });

  test('Egyptian phone aliases map to one reservation', () {
    for (final input in [
      '01234567890',
      '1234567890',
      '+20 123 456 7890',
      '0020-1234567890',
      '201234567890',
      '٠١٢٣٤٥٦٧٨٩٠',
      '۰۱۲۳۴۵۶۷۸۹۰'
    ]) {
      expect(PhoneNumber.parse(input, '+20')?.key, '201234567890',
          reason: input);
    }
    for (final input in [
      '',
      '10',
      '123-abcdef',
      '+9711234567890',
      '00000000000',
      '01234567890123456'
    ]) {
      expect(PhoneNumber.parse(input, '+20'), isNull);
    }
    expect(PhoneNumber.parse('1234567890', '+1')?.key, '11234567890');
  });
  test(
      'Updates resolve by uid, preserve member order and respect cleared images',
      () {
    final group = GroupsModel.fromJson({
      'members': ['b', 'a', 'c'],
      'member_names': ['Old', 'A', 'C'],
      'image': ['old', 'a', 'c']
    });
    final changed = GroupDirectory.resolve(group, {
      'a': {'name': 'Alice', 'profile_pic_url': null},
      'b': {'name': 'Ben', 'profile_pic_url': 'new'}
    });
    expect(changed.memberNames, ['Ben', 'Alice', 'C']);
    expect(changed.image, ['new', '', 'c']);
    expect(group.image.first, 'old');
  });
  test('Thread order includes legacy, nested and orphan comments once', () {
    final state = CommentsLoaded([
      entry('orphan', parent: 'missing'),
      entry('b', parent: 'a'),
      entry('a', parent: 'root'),
      entry('root')
    ]);
    expect(state.ordered.map((e) => e.id), ['orphan', 'root', 'a', 'b']);
    expect(state.ordered.last.likedBy, isEmpty);
    expect(state.byId['a']?.parentId, 'root');
  });
  test('Double taps send one like. Failed replies retain draft and parent',
      () async {
    final repo = _Comments();
    final cubit = repo.start();
    addTearDown(cubit.close);
    await Future<void>.delayed(Duration.zero);
    final like = cubit.toggleLike(repo.root);
    await cubit.toggleLike(repo.root);
    expect(repo.taps, 1);
    repo.wait.complete();
    await like;
    cubit.replyTo(repo.root);
    cubit.commentController.text = 'Draft';
    repo.failed = true;
    await cubit.addComment('Draft', post, me);
    expect((cubit.state as CommentsLoaded).error, 'Try again');
    expect(cubit.commentController.text, 'Draft');
    repo.failed = false;
    await cubit.addComment(' Draft ', post, me);
    expect(repo.saved?.parentId, 'root');
    expect(repo.saved?.commentText, 'Draft');
    expect(cubit.commentController.text, isEmpty);
  });
  test('Saved gradients survive edits and legacy stories remain solid', () {
    final source = {
      'id': 's',
      'userId': 'a',
      'type': 'text',
      'createdAt': Timestamp.now(),
      'backgroundColor': 0xff123456
    };
    final legacy = StoryModel.fromJson(source);
    expect(legacy.gradientColors, isEmpty);
    for (final stops in StoryConstants.gradients.values) {
      final model = StoryModel.fromJson({...source, 'gradientColors': stops});
      expect(model.copyWith(text: 'New').gradientColors, stops);
      expect(model.toJson()['gradientColors'], stops);
      final ink = StoryConstants.ink(stops.first, stops);
      final luminance = Color(stops[1]).computeLuminance();
      final contrast = ink == Colors.white
          ? 1.05 / (luminance + .05)
          : (luminance + .05) / (ink.computeLuminance() + .05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    }
  });
  testWidgets('Empty profile uses animation even when other people have posts',
      (tester) async {
    await showPage(
        tester,
        BlocProvider<SocialCubit>(
            create: (_) => _Feed(),
            child: const UserPostsSection(userId: 'me')));
    expect(find.byType(LottieBuilder), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Gradient palette scrolls on small screens', (tester) async {
    int? selected;
    await showPage(
        tester,
        ListOfColorStory(
            onSelected: (c) => selected = c,
            selectedClr: StoryConstants.gradients.keys.first));
    await tester.drag(find.byType(ListView), const Offset(-560, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AnimatedContainer).last);
    expect(selected, StoryConstants.gradients.keys.last);
  });
  for (final ar in [false, true]) {
    testWidgets(
        'Reply target can be selected, cancelled and submitted, Arabic = $ar',
        (tester) async {
      final repo = _Comments();
      await showPage(
          tester,
          MultiBlocProvider(providers: [
            BlocProvider<ProfileCubit>(create: (_) => _Profile()),
            BlocProvider<CommentsCubit>(create: (_) => repo.start()),
          ], child: CommentsBottomSheet(post: post)),
          arabic: ar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('comment_reply'.tr()).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('comment_reply'.tr()).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Text');
      await tester.pump();
      await tester.tap(find.text('comment_reply'.tr()).last);
      await tester.pumpAndSettle();
      expect(repo.saved?.parentId, 'root');
      expect(tester.takeException(), isNull);
    });
  }
}
