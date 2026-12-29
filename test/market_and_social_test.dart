import 'package:chat_app/features/products/presentation/screens/add_product_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/saved_product_card.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/circle_button_app_bar_products_screen.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/add&edit_post/edit_post_bottom_sheet_content.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/add&edit_post/post_editor.dart';
import 'dart:async';
import 'package:chat_app/core/error/failures.dart';
import 'package:chat_app/features/social/presentation/manager/social_cubit/social_cubit.dart';
import 'package:chat_app/features/social/presentation/manager/story_cubit/story_cubit.dart';
import 'package:chat_app/features/social/presentation/screens/social_screen.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/posts/floating_action_button_social_screen.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:chat_app/features/products/presentation/screens/widgets/product_details/product_details_screen_description_section.dart';
import 'package:chat_app/config/app/upload_image/domain/use_cases/upload_image_use_case.dart';
import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/features/groups/domain/entities/groups_entity.dart';
import 'package:chat_app/features/message/presentation/screens/widgets/app_bar_message2.dart';
import 'package:chat_app/features/message_groups/presentation/screens/widgets/app_bar_groups_messages.dart';
import 'package:chat_app/features/products/domain/entities/product_entity.dart';
import 'package:chat_app/features/products/domain/repositories/product_repositories.dart';
import 'package:chat_app/features/products/domain/use_cases/add_product_use_case.dart';
import 'package:chat_app/features/products/domain/use_cases/delete_product_use_case.dart';
import 'package:chat_app/features/products/domain/use_cases/fav_product_use_case.dart';
import 'package:chat_app/features/products/domain/use_cases/get_product_use_case.dart';
import 'package:chat_app/features/products/domain/use_cases/update_product_use_case.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/product_grid_products_screen.dart';
import 'package:chat_app/features/products/presentation/screens/widgets/products/search_bar_products_screen.dart';
import 'package:chat_app/features/profile/presentation/manager/cubit/profile_cubit.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:chat_app/features/sign_up/domain/entities/user_entity.dart';
import 'package:chat_app/features/social/domain/entities/social_entity.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/app_bar_social_screen.dart';
import 'package:chat_app/features/social/presentation/screens/widgets/posts/post_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'more_screens_test.dart'
    show ReviewApp, TestTranslations, setUpMoreTests;

class _Repository extends Fake implements ProductRepositories {
  final streams = <StreamController<Either<Failure, List<ProductEntity>>>>[];

  @override
  Stream<Either<Failure, List<ProductEntity>>> getProduct() {
    final controller = StreamController<Either<Failure, List<ProductEntity>>>();
    streams.add(controller);
    return controller.stream;
  }
}

class _Feed extends Cubit<SocialState> implements SocialCubit {
  _Feed() : super(SocialLoaded(const []));
  @override
  final textController = TextEditingController();
  @override
  String currentLocation = '';
  @override
  String? uploadedImageUrl;
  @override
  void resetPostData() => textController.clear();
  @override
  void initEditData(SocialEntity post) => textController.text = post.postText;
  @override
  Future<void> fetchLocation() async {}
  @override
  Future<void> close() {
    textController.dispose();
    return super.close();
  }

  @override
  List<SocialEntity> allPosts = [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Stories extends Cubit<StoryState> implements StoryCubit {
  _Stories() : super(StoryLoaded(groupedStories: const []));
  @override
  String get currentUserId => 'me';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Upload extends Fake implements UploadImageUseCase {}

class _Profile extends Cubit<ProfileState> implements ProfileCubit {
  _Profile() : super(ProfileInitial());
  @override
  UserEntity? currentUser;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _show(WidgetTester tester, Widget body, {bool ar = false}) async {
  tester.view.physicalSize = const Size(320, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, state) => Scaffold(body: body)),
    GoRoute(
        path: AppRoutes.productDetails,
        builder: (_, state) {
          final extra = state.extra as Map;
          return Scaffold(
              body: Text('details ${(extra['product'] as ProductEntity).id}'));
        }),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(EasyLocalization(
      path: 'assets/languages',
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: Locale(ar ? 'ar' : 'en'),
      saveLocale: false,
      assetLoader: TestTranslations(),
      child: ReviewApp(router, dark: ar)));
  await tester.pumpAndSettle();
}

ProductCubit _catalog([_Repository? source]) {
  final repo = source ?? _Repository();
  return ProductCubit(
    addProductUseCase: AddProductUseCase(productRepositories: repo),
    getProductUseCase: GetProductUseCase(productRepositories: repo),
    updateProductUseCase: UpdateProductUseCase(productRepositories: repo),
    deleteProductUseCase: DeleteProductUseCase(productRepositories: repo),
    favProductUseCase: FavProductUseCase(productRepositories: repo),
    uploadImageUseCase: _Upload(),
  )..allProducts = [
      for (final id in ['A', 'B'])
        ProductEntity(
            id: id,
            userId: id == 'B' ? 'me' : 'seller',
            productImage: '',
            productTitle: 'Product $id',
            type: id == 'A' ? 'Audio' : 'Digital',
            price: '1234567890.00',
            discription: null,
            productGallaryImage: [],
            favBy: id == 'A' ? ['me'] : [],
            isAvailable: id != 'B'),
    ];
}

void main() {
  setUpMoreTests();

  test('Overlapping product refreshes cannot leave a stream after close',
      () async {
    final source = _Repository();
    final cubit = _catalog(source);
    await Future.wait([cubit.fetchProduct(), cubit.fetchProduct()]);
    final listeners = source.streams.where((s) => s.hasListener).length;
    await cubit.close();
    final afterClose = source.streams.where((s) => s.hasListener).length;
    for (final stream in source.streams) {
      await stream.close();
    }
    expect([listeners, afterClose], [1, 0]);
  });

  testWidgets(
      'The original feed has a single add button in the top bar and opens the composer',
      (tester) async {
    await _show(
        tester,
        MultiBlocProvider(providers: [
          BlocProvider<ProfileCubit>(
              create: (_) => _Profile()
                ..currentUser = UserEntity(
                    uid: 'me',
                    name: 'Sam',
                    email: '',
                    phone: '',
                    countryCode: '',
                    gender: '',
                    birthday: '')),
          BlocProvider<SocialCubit>(create: (_) => _Feed()),
          BlocProvider<StoryCubit>(create: (_) => _Stories()),
        ], child: const SocialScreen()));
    expect(find.text('Trending'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsNothing);
    expect(
        find.descendant(
            of: find.byType(FloatingActionButtonSocialScreen),
            matching: find.byIcon(Icons.add)),
        findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(
        find.descendant(
            of: find.byType(AppBarSocialScreen),
            matching: find.byType(FloatingActionButtonSocialScreen)),
        findsOneWidget);
    await tester.tap(find.byType(FloatingActionButtonSocialScreen));
    await tester.pumpAndSettle();
    expect(find.byType(PostEditor), findsOneWidget);
    expect(find.text('Sam'), findsOneWidget);
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Write something before posting.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PostEditor), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Editing a post preloads its text and name', (tester) async {
    await _show(
        tester,
        BlocProvider<SocialCubit>(
            create: (_) => _Feed(),
            child: EditPostBottomSheetContent(
                post: SocialEntity(
                    id: 'post',
                    userId: 'me',
                    userName: 'Esraa',
                    postText: 'Draft text'))),
        ar: true);
    expect(find.text('Esraa'), findsOneWidget);
    expect(find.text('Draft text'), findsOneWidget);
    expect(find.text('حفظ التغييرات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final ar in [false, true]) {
    testWidgets(
        'Add product fields validate with a compact back button (ar = $ar)',
        (tester) async {
      await _show(
          tester,
          BlocProvider(
              create: (_) => _catalog(), child: const AddProductScreen()),
          ar: ar);
      expect(find.byType(TextFormField), findsNWidgets(4));
      final back = find.descendant(
          of: find.byType(CircleButtonAppBarProductsScreen),
          matching: find.byType(IconButton));
      expect(tester.getSize(back).width, greaterThanOrEqualTo(48));
      expect(tester.widget<IconButton>(back).style!.fixedSize!.resolve({}),
          const Size.square(34));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(
          find.text(ar ? 'النوع مطلوب' : 'Type is required'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Editing product restores fields, availability and price',
      (tester) async {
    final cubit = _catalog();
    final item = cubit.allProducts.last;
    await _show(
        tester,
        BlocProvider(
            create: (_) => cubit,
            child: AddProductScreen(productToEdit: item)));
    expect(find.text(item.productTitle), findsOneWidget);
    expect(find.text(item.price), findsOneWidget);
    expect(find.text(item.type!), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(cubit.isAvailable, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Direct and group headers only show conversation details',
      (tester) async {
    await _show(
        tester,
        Column(children: [
          AppBarMessage2(
              userModel: UserModel(
                  uid: '1',
                  name: 'Sara',
                  email: '',
                  phone: '',
                  countryCode: '',
                  gender: '',
                  birthday: '')),
          AppBarGroupsMessages(
              group: GroupsEntity(
                  id: 'g',
                  name: 'Friends',
                  members: ['1'],
                  adminsId: [],
                  image: [],
                  createdAt: '',
                  lastMessage: '',
                  lastMessageTime: '',
                  memberNames: ['Sara'])),
        ]));
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.byIcon(Icons.call_outlined), findsNothing);
    expect(find.byIcon(Icons.videocam_outlined), findsNothing);
  });

  testWidgets('Social shows counts and no bell without a profile or location',
      (tester) async {
    await _show(
        tester,
        BlocProvider<ProfileCubit>(
            create: (_) => _Profile(),
            child: CustomScrollView(slivers: [
              const AppBarSocialScreen(),
              SliverToBoxAdapter(
                  child: PostCard(
                      post: SocialEntity(
                          id: 'p',
                          userId: 'u',
                          userName: 'منى',
                          postText: 'منشور تجريبي',
                          likesCount: null))),
            ])),
        ar: true);
    expect(find.byIcon(Icons.notifications_none), findsNothing);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('منى'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final ar in [false, true]) {
    testWidgets('Search by type and clear restores sold items, Arabic $ar',
        (tester) async {
      await _show(
          tester,
          BlocProvider(
              create: (_) => _catalog(),
              child: const CustomScrollView(slivers: [
                SliverToBoxAdapter(child: SearchBarProductsScreen()),
                ProductGridProductsScreen(currentUserId: 'me'),
              ])),
          ar: ar);
      expect(find.text(ar ? 'تم البيع' : 'Sold out'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'audio');
      await tester.pumpAndSettle();
      expect(find.text('Product B'), findsNothing);
      expect(find.text('Product A'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Product B'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('A long description expands and collapses without losing text',
      (tester) async {
    final cubit = _catalog()..searchProducts('');
    final product = ProductEntity(
        id: 'demo',
        userId: 'user',
        productImage: '',
        productGallaryImage: [],
        productTitle: 'Title',
        type: null,
        price: '1',
        discription: '${'Long description ' * 8}end');
    await _show(
        tester,
        BlocProvider(
            create: (_) => cubit,
            child: ProductDescriptionSection(productEntity: product)));
    expect(find.textContaining('end'), findsNothing);
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('end'), findsOneWidget);
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    expect(find.textContaining('end'), findsNothing);
  });

  for (final section in [ProductSection.favorites, ProductSection.mine]) {
    testWidgets('$section shows only matching items and opens details',
        (tester) async {
      await _show(
          tester,
          BlocProvider(
              create: (_) => _catalog(),
              child: CustomScrollView(slivers: [
                ProductGridProductsScreen(
                    currentUserId: 'me', section: section),
              ])));
      final id = section == ProductSection.favorites ? 'A' : 'B';
      expect(find.textContaining('Product '), findsOneWidget);
      final mine = section == ProductSection.mine;
      expect(tester.getSize(find.byType(SavedProductCard)).width,
          greaterThan(260));
      expect(find.text(mine ? 'Edit product' : 'View details'), findsOneWidget);
      expect(find.text(mine ? 'View details' : 'Edit product'), findsNothing);
      await tester.tap(find.text(mine ? 'Product $id' : 'View details'));
      await tester.pumpAndSettle();
      expect(find.text('details $id'), findsOneWidget);
    });
  }
}
