# Metal Prices – Flutter 102 assignment

Live gold and silver prices, built from the **Flutter 102 (API)** playlist:
[تطبيق سعر الذهب مباشر](https://youtube.com/playlist?list=PL60rTvwmJG012V7-goJNXlTv-uyoCsTyH)

![Screenshot](preview/1.png)

The screenshot above is the app running against the live API on 11 Dec 2026: gold **3,723.01 USD**, silver **43.57 USD** per troy ounce, plus the per-gram table.

## What is implemented

| Requirement | Where |
| --- | --- |
| UI: "TODAY PRICE" header, a card per metal with artwork and price, per-gram table | `lib/screens/main_screen.dart`, `lib/widgets/metal_card.dart` |
| API integration with DIO (`XAU/USD`, `XAG/USD`) | `lib/network/price_api.dart` |
| Model of the API answer | `lib/models/metal_price.dart` |
| State management with Bloc/Cubit (the bonus lesson) | `lib/cubit/metal_cubit.dart`, `lib/cubit/metal_states.dart` |
| Assets | `assets/gold.png`, `assets/silver.png` |

Beyond the videos:

- prices with thousands separators and their unit (USD per troy ounce), and the day's change when the source reports it;
- a per-gram table for gold 24K/21K/18K and silver, which is what people actually buy by;
- loading spinner while the two requests are in flight, error message with **Try again**, pull to refresh, and an "Updated HH:mm" line.

## API

[GoldAPI.io](https://www.goldapi.io/), the same service used in the course:

```
GET https://www.goldapi.io/api/XAU/USD/   gold
GET https://www.goldapi.io/api/XAG/USD/   silver
header: x-access-token: <token>
```

The response's `price` field is the USD price of one troy ounce; the app shows it rounded, like the course does.

No token is stored in this project, because a shared key does not belong in a public repository. Without a token the app skips GoldAPI and reads the key-less <https://api.gold-api.com/price/XAU> source, so it still shows live prices out of the box. To use GoldAPI, the service the course uses, make a free token at <https://www.goldapi.io/dashboard> and pass it at build time:

```
flutter run --dart-define=GOLDAPI_TOKEN=goldapi-xxxxxxxxxxxx
```

If a token is set and GoldAPI is unavailable or out of quota, `PriceApi` falls back to the key-less source so the screen still shows a price; if both fail, the error message is shown with the retry button. Nothing is logged to the console and no key is written anywhere in the project.

## Run it

```bash
flutter pub get
flutter run              # phone or emulator
flutter run -d chrome    # quick look in a browser
flutter test             # 2 widget tests: prices render, error + retry renders
```

Requires Flutter 3.5 or newer (Dart 3.5+). `INTERNET` permission is already set in
`android/app/src/main/AndroidManifest.xml`; iOS needs nothing extra.

### On Windows

1. Install the Flutter SDK: download the Windows zip from
   <https://docs.flutter.dev/get-started/install/windows>, unzip it to a short path
   such as `C:\src\flutter` (not Program Files), and add `C:\src\flutter\bin` to PATH.
2. Open a new terminal and run `flutter doctor`. Install Android Studio if it asks,
   and accept the Android licences with `flutter doctor --android-licenses`.
3. In the project folder run `flutter pub get`, then `flutter devices` to see what
   Flutter can run on.
4. `flutter run -d chrome` opens it in the browser straight away. With an Android
   phone plugged in and USB debugging enabled, `flutter run` installs it on the phone.

No environment variables, no API keys and no extra setup: the app reads prices from
the key-less source as soon as it starts.

## Structure

```
lib/
  constants/api_constants.dart   base URL, token, symbols, timeout
  models/metal_price.dart        parses the API answer
  network/price_api.dart         DIO calls + error messages + fallback
  cubit/metal_cubit.dart         loads gold and silver together
  cubit/metal_states.dart        initial / loading / success / error
  screens/main_screen.dart       the screen: header, cards, per-gram table
  widgets/metal_card.dart        one metal: name, artwork, price, change
```

## Notes

- The gold and silver artwork in `assets/` was drawn for this project (simple isometric ingots), so there is no third-party image to licence. The course's own pictures are not redistributed here.
- Prices are USD per ounce, as in the course. Showing EGP per gram is a small change: GoldAPI already returns `price_gram_24k` in the same answer, and `XAU/EGP/` is a valid endpoint.
- Android and iOS project folders are the standard Flutter ones and were not built here (no Android SDK on the machine that wrote this); the UI and the API calls were verified by building the web target and running the widget tests.
