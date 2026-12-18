# duka_letu

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Product image uploads

Product image uploads use a Cloudinary unsigned upload preset. Configure the
Cloudinary cloud name and preset when starting or building the app:

```sh
flutter run \
  --dart-define=CLOUDINARY_CLOUD_NAME=your-cloud-name \
  --dart-define=CLOUDINARY_UPLOAD_PRESET=your-unsigned-preset
```

Pass the same `--dart-define` values to `flutter build` for release builds.
