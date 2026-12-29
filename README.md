<div align="center">
  <img src="assets/images/Logo%20E-Chat_light.png" width="164" alt="E-Chat logo">
  <h1>E-Chat</h1>
  <p>Real-time conversations, stories and a community marketplace in one Flutter app.</p>
  <p>محادثات فردية وجماعية وقصص وسوق للمنتجات، بالعربي والإنجليزي.</p>

[![Flutter checks](https://github.com/Esraa3122/chat_app/actions/workflows/e-chat.yml/badge.svg?branch=master)](https://github.com/Esraa3122/chat_app/actions/workflows/e-chat.yml)
[![Flutter 3.41.9](https://img.shields.io/badge/Flutter-3.41.9-1064B6?logo=flutter)](https://flutter.dev/)
[![Releases](https://img.shields.io/github/v/release/Esraa3122/chat_app?label=Release&color=1267ba)](https://github.com/Esraa3122/chat_app/releases)

[Explore the screens](#screen-tour) · [Run locally](#run-locally) · [Download a release](https://github.com/Esraa3122/chat_app/releases)

</div>

| Conversations | Stories & posts | Marketplace |
| :---: | :---: | :---: |
| <img src="screenshots/inbox.png" width="235" alt="Conversation list with unread message counts"> | <img src="screenshots/feed.png" width="235" alt="Stories above a post in the social feed"> | <img src="screenshots/marketplace.png" width="235" alt="Product search, availability and saved items"> |

From **Chats**, use the globe to open the social feed or the shopping cart to browse listings. Open a product to contact its seller, or tap the heart to come back to it later.

## Screen tour

These screenshots show Flutter widgets rendered with sample data. No real conversations or customer accounts are shown.

| Animated launch | Onboarding | Searchable help in Arabic |
| :---: | :---: | :---: |
| <img src="screenshots/splash.png" width="220" alt="E-Chat launch screen"> | <img src="screenshots/onboarding.png" width="220" alt="Group chat introduction"> | <img src="screenshots/help.png" width="220" alt="Right-to-left help categories in dark mode"> |

| My products | Saved products | New post |
| :---: | :---: | :---: |
| <img src="screenshots/my-products.png" width="220" alt="Seller view with a direct edit button"> | <img src="screenshots/favorites.png" width="220" alt="Saved watch with a link to details"> | <img src="screenshots/composer.png" width="220" alt="Arabic composer with image and location actions"> |

<details>
<summary>Product forms and app information</summary>

| Add a listing | Edit a listing | About E-Chat |
| :---: | :---: | :---: |
| <img src="screenshots/add-product.png" width="220" alt="Cover image, gallery and product fields"> | <img src="screenshots/edit-product.png" width="220" alt="Prefilled product editor with availability switch"> | <img src="screenshots/about.png" width="220" alt="About page with a link to the Help Center"> |

</details>

## What you can do

- **Chat** with a friend or a group, reply to messages and share media, contacts or locations.
- **Stay in touch** through stories, posts, comments and likes. The plus button in the feed opens the composer.
- **Manage listings** with a cover photo, a gallery, a price and availability. Search by product name or type and keep favorites in one place. Buyers contact the seller directly.
- **Switch languages and themes** or open **More → Help Center** to search questions by topic.

## This fork

E-Chat began as a team project during my Flutter internship at iGenTech. This fork documents my follow-up work on the animated introduction, Help Center, group navigation, marketplace, post editor and stream lifecycle tests. The original team history is preserved in the [commit log](https://github.com/Esraa3122/chat_app/commits/master/).

### How the code fits together

| Area | Where to start |
| --- | --- |
| Feature modules | [lib/features](lib/features) groups data sources, domain use cases and Cubit-driven presentation by feature. |
| Navigation and dependencies | [GoRouter routes](lib/config/routes) and [GetIt registration](lib/injection_container.dart) connect screens and services. |
| Shared UI | [Reusable widgets](lib/shared_widgets), [themes](lib/config/themes) and [English and Arabic strings](assets/languages) support both reading directions. |
| Live data | Firebase Authentication handles sign-in. Cloud Firestore streams provide chat and community updates. |

## Run locally

Use Flutter **3.41.9** with Dart **3.11.5**, JDK **17** and Android SDK **36**. The minimum Android API level is **25**.

```sh
git clone https://github.com/Esraa3122/chat_app.git
cd chat_app
flutter pub get --enforce-lockfile
flutter analyze --no-fatal-infos
flutter test
```

The widget tests use fixtures and run without signing in. To run the connected app, configure your own development services first.

1. Create a development Firebase project and register the Android app using the application ID from [android/app/build.gradle](android/app/build.gradle). Follow the [FlutterFire setup guide](https://firebase.google.com/docs/flutter/setup) to generate your own Firebase options and replace the platform configuration files.
2. Enable email/password authentication, Firestore and Storage. For Google sign-in, add the signing certificate fingerprints and refresh your configuration. Review the [rules](firestore.rules) and [indexes](firestore.indexes.json) for your own project before testing.
3. Configure a photo service you control in [end_points.dart](lib/core/api/end_points.dart). The [upload client](lib/config/app/upload_image/data/data_source/upload_image_remote_data_source.dart) sends a multipart field named `photo`. Check the expected [response format](lib/config/app/upload_image/data/model/upload_image_response.dart).
4. Start an emulator or connect a device, then run `flutter run`. Use two test accounts to try real-time messages.

Keep service-account credentials, signing keys and access tokens outside the repository. The inherited configuration belongs to the original project. Only use services you have permission to access.

## Checks and releases

[GitHub Actions](.github/workflows/e-chat.yml) checks the locked dependencies, runs the analyzer and Flutter tests, and validates the screenshots. On this fork, a new version in `pubspec.yaml` on `master` publishes a matching release after the checks pass. Pull requests only run checks.

Each [release](https://github.com/Esraa3122/chat_app/releases) includes the source archives and **E-Chat-Preview.html**. Download the HTML file and open it in a browser to browse the screenshots offline. The gallery contains sample data and requires no Firebase account.
