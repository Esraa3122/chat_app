<div align="center">
  <img src="assets/images/Logo.png" width="80" alt="E-Chat speech bubbles">
  <h1>E-Chat</h1>
  <p>Real-time conversations, stories and a community marketplace in one Flutter app.</p>
  <p>محادثات فردية وجماعية وقصص وسوق للمنتجات، بالعربي والإنجليزي.</p>

[![Flutter checks](https://github.com/Esraa3122/chat_app/actions/workflows/e-chat.yml/badge.svg?branch=master)](https://github.com/Esraa3122/chat_app/actions/workflows/e-chat.yml)
[![Flutter 3.41.9](https://img.shields.io/badge/Flutter-3.41.9-1064B6?logo=flutter)](https://flutter.dev/)
[![Releases](https://img.shields.io/github/v/release/Esraa3122/chat_app?label=Release&color=1267ba)](https://github.com/Esraa3122/chat_app/releases)

[Android demo](https://github.com/Esraa3122/chat_app/releases/latest/download/E-Chat-Android.apk) · [Explore the screens](#screen-tour) · [Run locally](#run-locally) · [Download a release](https://github.com/Esraa3122/chat_app/releases)

</div>

| Conversations | Community | Marketplace |
| :---: | :---: | :---: |
| [<img src="screenshots/inbox.png" width="235" alt="Recent chats and unread message counts">](screenshots/inbox.png) | [<img src="screenshots/feed.png" width="235" alt="Stories and posts in dark mode">](screenshots/feed.png) | [<img src="screenshots/marketplace.png" width="235" alt="Browse products and save favorites">](screenshots/marketplace.png) |

From **Chats**, tap the globe for community posts or the shopping cart for products. Open a listing to contact the seller, or tap the heart to save it.

## Screen tour

Compare the same conversation in both themes. The screenshots use Flutter screens and sample data. Select any image for a closer look.

| Light mode | Dark mode |
| :---: | :---: |
| [<img src="screenshots/chat-light.png" width="275" alt="Photo and voice message in a light conversation">](screenshots/chat-light.png) | [<img src="screenshots/chat-dark.png" width="275" alt="The same conversation with dark bubbles and a visible input hint">](screenshots/chat-dark.png) |

<details>
<summary><strong>Welcome and sign-in</strong></summary>

| Launch | Onboarding | Sign in |
| :---: | :---: | :---: |
| [<img src="screenshots/splash.png" width="235" alt="E-Chat launch screen">](screenshots/splash.png) | [<img src="screenshots/onboarding.png" width="235" alt="Introduction to group chats">](screenshots/onboarding.png) | [<img src="screenshots/login.png" width="235" alt="Sign-in form in dark mode">](screenshots/login.png) |

</details>

<details>
<summary><strong>Arabic screens · من اليمين لليسار</strong></summary>

| القصص | إنشاء منشور | مركز المساعدة |
| :---: | :---: | :---: |
| [<img src="screenshots/story.png" width="235" alt="Arabic story editor with gradient backgrounds">](screenshots/story.png) | [<img src="screenshots/composer.png" width="235" alt="Arabic post composer with attachment options">](screenshots/composer.png) | [<img src="screenshots/help.png" width="235" alt="Arabic Help Center with topic filters">](screenshots/help.png) |

</details>

<details>
<summary><strong>Buying and selling</strong></summary>

| Browse | My products | Favorites |
| :---: | :---: | :---: |
| [<img src="screenshots/market-dark.png" width="235" alt="Marketplace search and listings in dark mode">](screenshots/market-dark.png) | [<img src="screenshots/my-products.png" width="235" alt="Seller view with an edit shortcut">](screenshots/my-products.png) | [<img src="screenshots/favorites.png" width="235" alt="Saved listings in dark mode">](screenshots/favorites.png) |

| Add a product | Edit a product |
| :---: | :---: |
| [<img src="screenshots/add-product.png" width="275" alt="New product form in light mode">](screenshots/add-product.png) | [<img src="screenshots/edit-product.png" width="275" alt="Product editor in dark mode">](screenshots/edit-product.png) |

</details>

<details>
<summary><strong>App information</strong></summary>

| About E-Chat |
| :---: |
| [<img src="screenshots/about.png" width="275" alt="App information and version in dark mode">](screenshots/about.png) |

</details>

## What you can do

- **Chat** with a friend or a group, reply to messages and share media, contacts or locations.
- **Send voice notes** in direct and group chats. Tap the mic or choose **Attachments → Record**. Tap pause to preview, the red bin to discard, or the arrow to send. You can also hold the mic and release to preview, or slide toward the bin to cancel. Tap the waveform to seek and the duration to cycle through 1×, 1.5× and 2×.
- **Share a story** with a photo or one of twelve gradients. The text color adapts to the background.
- **Follow conversations** with threaded replies, comment likes and live group names and avatars. The plus button in the feed opens the composer.
- **Manage listings** with a cover photo, a gallery, a price and availability. Search by product name or type and keep favorites in one place. Buyers contact the seller directly.
- **Switch languages and themes** or open **More → Help Center** to search questions by topic.

## This fork

E-Chat began as a team project during my Flutter internship at iGenTech. This fork documents my follow-up work on the animated introduction, Help Center, group navigation, marketplace, post editor, voice messages, Cloudinary uploads and stream lifecycle tests. The original team history is preserved in the [commit log](https://github.com/Esraa3122/chat_app/commits/master/).

### How the code fits together

| Area | Where to start |
| --- | --- |
| Feature modules | [lib/features](lib/features) groups data sources, domain use cases and Cubit-driven presentation by feature. |
| Navigation and dependencies | [GoRouter routes](lib/config/routes) and [GetIt registration](lib/injection_container.dart) connect screens and services. |
| Shared UI | [Reusable widgets](lib/shared_widgets), [themes](lib/config/themes) and [English and Arabic strings](assets/languages) support both reading directions. |
| Live data | Firebase Authentication handles sign-in. Cloud Firestore streams provide chat and community updates. |
| Media | [CloudinaryService](lib/core/services/cloudinary_service.dart) uploads images and audio. [VoiceCubit](lib/features/message/presentation/manager/voice_cubit/voice_cubit.dart) manages recording, preview, upload and retry. |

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

1. Register an Android app with ID `com.esraamosad.echat` in your Firebase project. Replace `android/app/google-services.json` and change the project alias in `.firebaserc` before running your own fork. Android uses the native Google Services configuration. This demo targets Android only.
2. Enable email/password sign-in and create the default Firestore database in production mode. Review [firestore.rules](firestore.rules) and [firestore.indexes.json](firestore.indexes.json). Publish them to your own project with the Firebase CLI. Check the project ID carefully before deploying.
3. Create a dedicated [unsigned Cloudinary preset](https://cloudinary.com/documentation/upload_presets) for development. Restrict formats to JPG, JPEG, PNG, WebP and M4A, cap file size at 10 MiB or less and use unique asset names. Audio uses the video endpoint. The app needs no Firebase Storage bucket.
4. Start an emulator or connect a device and run `flutter run --dart-define=CLOUDINARY_CLOUD_NAME=YOUR_CLOUD --dart-define=CLOUDINARY_UPLOAD_PRESET=YOUR_PRESET` to override both demo settings. Use two separate test accounts and sample phone numbers.

Use synthetic data only. The shared directory contains display names, account IDs and avatar URLs. Signed-in users can search by complete phone number. Phone numbers are self-reported and do not verify identity. Never commit signing keys, service accounts or access tokens.

### Google sign-in on Android

The original Google button is available on both sign-in and registration. A new profile needs a phone number. Returning users keep their existing profile.

1. Enable **Google** in Firebase Authentication and choose a support email. In Project settings, add the SHA-1 of the installed APK to the Android app. Each demo uses a temporary certificate. Use the fingerprint from that release's `Android-certificate.txt` and update it when changing builds.
2. The published APK includes the public **Web client ID** for its Firebase project. The app checks the Firebase project number before using this ID. Google sign-in does not need a separate configuration document in Firestore. Never include an OAuth client secret in app code.
3. For your own Firebase project, download the updated `google-services.json` with OAuth clients or pass `--dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID`. Register your local signing certificate too. Use `--dart-define=GOOGLE_SIGN_IN=false` to hide Google sign-in.

### Upgrading to 1.3

Publish the matching [Firestore rules](firestore.rules) to the intended Firebase project before trying sign-up, changing numbers, liking comments or editing stories. Check for custom rules first. Older clients cannot register or change phone numbers under these rules. GitHub Actions builds the APK and never deploys Firebase rules.

The app normalizes Egyptian mobile numbers, including Arabic digits and the local zero, and uses the selected dial code for other countries. Profile changes and the unique phone reservation are one Firestore transaction. Numbers are self-reported. A reservation does not verify possession by SMS. Firebase Authentication accounts exist separately from Firestore profiles.

**Existing data.** The app checks the legacy lookup during rollout. To protect existing numbers at the database level, backfill the canonical reservations before opening registration. Schedule this during maintenance, back up the database, check the project in `.firebaserc`, and use a trusted workstation with the Google Cloud CLI signed in as an authorized administrator. Run the audit first.

```sh
dart tools/firestore/migrate_phones.dart --project=YOUR_PROJECT_ID
```

After reviewing the counts, append `--apply` to migrate unique valid profiles. Each write checks that the original profile has not changed and the target number is free. The migration removes the former lookup row for that profile, never deletes accounts, and skips ambiguous or invalid numbers. Resolve conflicts with the account owners before reopening registration. Rerun the audit to confirm. Test only against a local Firestore emulator on port 8778 with `--emulator`.

### Media and privacy

Grant microphone access when prompted. Voice notes last up to two minutes and stay in a temporary file until you tap send. If Firestore fails after the upload, retry from the same preview to reuse the URL. Clearing a chat or discarding an already uploaded draft does not remove the asset from Cloudinary.

Use only non-sensitive test media. The app checks Firebase sign-in before uploading. Anyone who knows the unsigned preset and cloud name can upload directly outside the app, and anyone with a media link can open it. Monitor usage and disable the demo preset when finished. For private conversations, use an authenticated backend, signed uploads, restricted delivery and server-side cleanup. Keep the API secret off the device and out of Git.

### Local rules checks

With the Firebase CLI, Java 21 and Node.js installed, run the following from the repository root. The checks use a local emulator and a demo project ID.

```sh
npm ci --prefix tools/firestore
firebase emulators:exec --only firestore --project demo-echat "node tools/firestore/permissions.mjs"
```

## Checks and releases

[GitHub Actions](.github/workflows/e-chat.yml) runs analysis and Flutter tests, validates the gallery and checks the APK signature and application ID. Successful new versions on `master` publish a release. Pull requests only run checks.

- **E-Chat-Android.apk** is a test build with a temporary signing key. Uninstall an older demo first if Android reports a signature conflict. This can remove local data.
- **E-Chat-Preview.html** opens offline without a Firebase account. Explore 17 English and Arabic screenshots in light and dark themes.
- **Android-certificate.txt** and **SHA256SUMS.txt** identify the signing certificate and downloads for that version.
