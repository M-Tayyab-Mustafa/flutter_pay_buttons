# Flutter Pay Buttons example

The sample shows a single USD 49.99 checkout with the wallet for the current platform. It displays a message when the wallet returns payment data and does not submit a charge.

Run these commands from the repository's `example` directory with Flutter 3.47 or newer.

```sh
flutter pub get
flutter run
```

- **Android** uses Google Pay in test mode with the example gateway. The project uses Android Gradle Plugin 9 and Java 17.
- **iOS** targets iOS 15 or later. Configure signing and the Apple Pay capability for Runner in Xcode. Select your merchant ID and use the same ID when launching the sample.

```sh
flutter run --dart-define=APPLE_MERCHANT_ID=merchant.com.example
```

Replace the placeholder identifier. Verify the native payment sheet on a device with a configured wallet.
