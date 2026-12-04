# Atelýam

Atelýam is a Flutter community for sharing original clothing and handmade designs. People can show their work, explore designs from others, and connect with fashion makers.

[Get Atelýam on Google Play](https://play.google.com/store/apps/details?id=com.gurbanov.atelyam)

## Features

- Create a profile and share clothing, craft, or fashion designs.
- Browse community posts, save favorites, and interact through likes and comments.
- Discover makers and their products.
- Manage a business profile and products from the app.

## Development

Bu Flutter uygulaması çalışma alanındaki `mobile/app/` klasöründedir. Yerel Django
ve Go servisleri `../../backend/`, yönetim paneli `../../admin/` altındadır;
Docker Compose dosyası iki üst klasörde, çalışma alanının kökündedir.

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and the toolchain for your target platform. Android builds use JDK 17 with this project's Gradle version. Then run:

```sh
flutter pub get
flutter run
```

Firebase is used for messaging and analytics. Android uses `android/app/google-services.json`; iOS uses its own Firebase configuration. The mobile app also depends on its backend services for account and product data.

The included `third_party/iconly` copy retains the original icon font and glyphs while making the icon definitions compatible with current Flutter versions.

The optional Gemini clothing-analysis prototype reads `GEMINI_API_KEY` from a
Dart define. For local development, put it in the ignored
`.local/tryon-defines.json` file and use
`flutter run --dart-define-from-file=.local/tryon-defines.json`. Without a key,
this optional feature reports that configuration is missing. Dart defines are
bundled into the client; a production secret should be kept behind a server API.

## Checks

```sh
flutter analyze --no-fatal-infos
flutter build apk --debug
```

The analyzer currently reports legacy style notices. The check above still fails on warnings and errors. GitHub Actions runs the same checks on pull requests and `main`.

## Android release signing

The Android app ID is `com.gurbanov.atelyam`. Android currently declares version `9.0.8 (20)` in `android/app/build.gradle`; Flutter and iOS use the separate version in `pubspec.yaml`.

An Android release requires an upload keystore and a local `android/key.properties` file containing `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`. Use your own signing paths and credentials. The properties file and keystore are ignored by Git. A release build intentionally fails when signing information is missing.

```sh
flutter build apk --release
```

Verify the resulting APK's package, version, and signing certificate before distributing it. A source-only GitHub Release does not contain an installable APK.

## Screenshots

![Atelýam community feed](https://play-lh.googleusercontent.com/iVcy-lGmKrYFUA0aqKhpBhc5CXPjHopqgwdp3HN75U8HX1XS7we6lArvb5N2_DzLJA=w1052-h592-rw)
