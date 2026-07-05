# User Directory App

A Flutter application that fetches and displays user information from
[JSONPlaceholder](https://jsonplaceholder.typicode.com/users), styled as a
library card catalog — with search, a detail record view, pull-to-refresh,
and full loading/error/empty/success state handling.

## Flutter Version Used

- Flutter 3.32.7 (Dart 3.8.1)

## Setup Instructions

1. Clone the repository.
2. Run `flutter pub get` to install dependencies (requires internet on first
   run to fetch the Google Fonts used by the app).
3. Run `flutter run -d chrome` to launch in the browser, or `flutter run` to
   launch on a connected Android device/emulator.
4. Run `flutter test` to execute unit tests for the sort/filter logic.

## Packages Used

| Package | Purpose |
|---|---|
| `provider` | State management (loading/error/empty/success states, search) |
| `http` | API calls to JSONPlaceholder |
| `google_fonts` | Fraunces (serif/display), IBM Plex Sans (body), IBM Plex Mono (data fields) |
| `mockito` + `build_runner` | (dev) Mocking for future service-layer tests |
| `flutter_lints` | (dev) Standard lint rules |

## Design

The app is styled as a library card catalog, since a "user directory" is
literally a set of records to look up. Each user is an index card (punched
hole, colored alphabet tab), the list groups into alphabetical sections like
catalog drawers, and factual data (email/phone/website) is set in a
monospace face to read like a typed record. An animated masthead banner and
a subtle ambient backdrop behind the list carry the same motif. Design
tokens live in `lib/theme/app_theme.dart`.

## Project Structure
I DONt think anything chnged behinf the cardsDiagnosed subtle backdrop visibility and contemplated enhancement optionsDiagnosed subtle backdrop visibility and contemplated enhancement optionsThat's actually expected, to some degree — I made it deliberately subtle (very low opacity: 0.035 for the dot grid, 0.05 for the gold band), plus it's animated, so a single screenshot only catches one moment of a slow-moving band that might currently be off to the side. On a static image it can be nearly invisible.
Let's just bump the intensity so it's clearly visible rather than guessing. In lib/widgets/ambient_catalog_backdrop.dart, find these two lines:
dartfinal paint = Paint()..color = const Color(0xFF1C3829).withOpacity(0.035);
→ change 0.035 to 0.08
dartAppColors.brass.withOpacity(0.05),
→ change 0.05 to 0.14
That should make both the dot texture and the gold sweep noticeably more visible without overwhelming the cards. Save, hot restart (capital R), and watch for a few seconds since the gold band moves slowly (~9 second loop) — you may need to wait a moment to see it pass through.
Want me to bump it even further, or is doubling it a good starting point to test?https://jsonplaceholder.typicode.com/users we are using this api only right?Thought for 1sThought for 1sYes, exactly — that's the one hardcoded in lib/services/api_service.dart:
dartstatic const String _baseUrl = 'https://jsonplaceholder.typicode.com';
And it calls $_baseUrl/users, which resolves to exactly https://jsonplaceholder.typicode.com/users — the endpoint specified in the task PDF. Nothing else is being used for data.ok final check before we covert it to an apkGood, let's do one clean final pass before building.
1. Confirm the app runs with zero red errors — do a full stop/restart:
flutter run -d chrome
Click around: search, both toggle modes, tap into a few user detail pages, try pull-to-refresh (drag down, works on web too via mouse-drag in newer Flutter web).
2. Run the tests one more time (stop the running app with q first, or open a new terminal tab):
flutter test
Should show all 6 passing.
3. Run static analysis to catch anything beyond the deprecation warnings we already know about:
flutter analyze
This will list every warning/error across the whole project in one place — paste the output here if anything besides the withOpacity/useMaterial3 deprecation notices shows up.
4. Requirements gut-check — quick mental walkthrough:

 List shows name, email, phone, company ✓
 Search filters live by name/email ✓
 Detail screen shows all 7 fields ✓
 Catalog toggle correctly filters out empty-website users and sorts by company ✓
 Loading/error/empty/success all trigger correctly (try disconnecting wifi briefly to test the error state if you haven't yet)
 Pull-to-refresh works ✓

5. README check — Flutter version line matches your actual version, packages list is accurate (google_fonts should be listed).
Once all that's clean, we go straight to:
flutter build apk --release
Go ahead and run steps 1–3, paste me the flutter analyze output, and confirm the app behaves correctly when you click through it. Then we'll build the APK.# User Directory App

A Flutter application that fetches and displays user information from
[JSONPlaceholder](https://jsonplaceholder.typicode.com/users), with search,
detail view, pull-to-refresh, and full loading/error/empty/success state handling.

## Flutter Version Used

- Flutter 3.22.x (Dart 3.4.x) — update this line to match `flutter --version` on your machine before submitting.

## Setup Instructions

1. Clone the repository.
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run` to launch on a connected device/emulator.
4. Run `flutter test` to execute unit tests for the sort/filter logic.

## Packages Used

| Package | Purpose |
|---|---|
| `provider` | State management (loading/error/empty/success states, search) |
| `http` | API calls to JSONPlaceholder |
| `google_fonts` | Fraunces (serif/display), IBM Plex Sans (body), IBM Plex Mono (data fields) |
| `mockito` + `build_runner` | (dev) Mocking for future service-layer tests |
| `flutter_lints` | (dev) Standard lint rules |

## Design

The app is styled as a library card catalog, since a "user directory" is
literally a set of records to look up. Each user is an index card (punched
hole, colored alphabet tab), the list is grouped into alphabetical sections
like catalog drawers, and factual data (email/phone/website) is set in a
monospace face to read like a typed record. Design tokens live in
`lib/theme/app_theme.dart`.

## Project Structure

```
lib/
├── models/        # User, Address, Company, Geo data models
├── services/       # ApiService — isolated network layer
├── providers/       # UserProvider — state management & search logic
├── screens/        # UserListScreen, UserDetailScreen
├── widgets/        # UserCard, SearchBarWidget, StatePlaceholder (reusable UI)
├── utils/         # sortAndFilterUsers logic, ViewState enum, custom exceptions
└── main.dart## Architecture Notes**Separation of concerns**: the API layer, state layer, and UI layer don't know
about each other's internals. ApiService returns models or throws typed
exceptions; UserProvider translates that into a ViewState; screens just
render whatever state they're given.**sortAndFilterUsers** (in utils/user_sort_filter.dart) is a pure function
with no dependencies on Flutter widgets, so it's fully unit-testable in isolation.
Tests are in test/user_sort_filter_test.dart.**Custom exceptions** (NetworkException, ServerException, ParsingException)
let the UI show meaningful, distinct error messages instead of a generic "Error".## Assumptions Made During DevelopmentThe sortAndFilterUsers function (in utils/user_sort_filter.dart) is used
live in the app: a toggle above the list switches from the default A–Z
view to a "Catalog" view built directly from this function's output
(websites-only, sorted by company name). It's also covered independently
by 6 unit tests in test/user_sort_filter_test.dart.Search matches substrings (case-insensitive) against both name and email,
not just prefixes.Since JSONPlaceholder only returns 10 static users, true pagination isn't
meaningful for this dataset — pull-to-refresh was prioritized instead as the
bonus feature with real user value here."Empty state" is shown both when the API returns zero users and when a search
query matches nothing, with different copy for each case.Company catchPhrase and bs fields are parsed but only catchPhrase is
surfaced in the UI, since bs isn't meaningful to an end user.## Bonus Features Implemented[x] Pull-to-refresh[x] State management (Provider)[x] Unit tests (sort/filter logic)[ ] Pagination (intentionally omitted — see assumptions above)[ ] Full clean architecture (repository interfaces/DI container) — kept to a
    pragmatic layered structure appropriate for a 24-hour scope
this is the read me file make changes if required'
```Show moreSynthesized Flutter version updates and catalogued UI component additions comprehensivelySynthesized Flutter version updates and catalogued UI component additions comprehensivelyGood catch bringing this back — a few things need updating since we've added a lot since this was written (theme folder, hero banner, animations, max-width layout). Here's the corrected version:
markdown# User Directory App

A Flutter application that fetches and displays user information from
[JSONPlaceholder](https://jsonplaceholder.typicode.com/users), styled as a
library card catalog — with search, a detail record view, pull-to-refresh,
and full loading/error/empty/success state handling.

## Flutter Version Used

- Flutter 3.32.7 (Dart 3.8.1)

## Setup Instructions

1. Clone the repository.
2. Run `flutter pub get` to install dependencies (requires internet on first
   run to fetch the Google Fonts used by the app).
3. Run `flutter run -d chrome` to launch in the browser, or `flutter run` to
   launch on a connected Android device/emulator.
4. Run `flutter test` to execute unit tests for the sort/filter logic.

## Packages Used

| Package | Purpose |
|---|---|
| `provider` | State management (loading/error/empty/success states, search) |
| `http` | API calls to JSONPlaceholder |
| `google_fonts` | Fraunces (serif/display), IBM Plex Sans (body), IBM Plex Mono (data fields) |
| `mockito` + `build_runner` | (dev) Mocking for future service-layer tests |
| `flutter_lints` | (dev) Standard lint rules |

## Design

The app is styled as a library card catalog, since a "user directory" is
literally a set of records to look up. Each user is an index card (punched
hole, colored alphabet tab), the list groups into alphabetical sections like
catalog drawers, and factual data (email/phone/website) is set in a
monospace face to read like a typed record. An animated masthead banner and
a subtle ambient backdrop behind the list carry the same motif. Design
tokens live in `lib/theme/app_theme.dart`.

## Project Structure
lib/
├── models/        # User, Address, Company, Geo data models
├── services/       # ApiService — isolated network layer
├── providers/       # UserProvider — state management & search logic
├── screens/        # UserListScreen, UserDetailScreen
├── widgets/        # UserCard, SearchBarWidget, StatePlaceholder, CatalogHeroBanner,
│                    #   AmbientCatalogBackdrop, StaggeredEntrance (reusable UI)
├── theme/         # App-wide design tokens and ThemeData (app_theme.dart)
├── utils/         # sortAndFilterUsers logic, ViewState enum, custom exceptions,
│                    #   page transition helper
└── main.dart
## Architecture Notes

- **Separation of concerns**: the API layer, state layer, and UI layer don't know
  about each other's internals. `ApiService` returns models or throws typed
  exceptions; `UserProvider` translates that into a `ViewState`; screens just
  render whatever state they're given.
- **`sortAndFilterUsers`** (in `utils/user_sort_filter.dart`) is a pure function
  with no dependencies on Flutter widgets, so it's fully unit-testable in isolation.
  Tests are in `test/user_sort_filter_test.dart`.
- **Custom exceptions** (`NetworkException`, `ServerException`, `ParsingException`)
  let the UI show meaningful, distinct error messages instead of a generic "Error".

## Assumptions Made During Development

- The `sortAndFilterUsers` function is used live in the app: a toggle above
  the list switches from the default A–Z view to a "Catalog" view built
  directly from this function's output (websites-only, sorted by company
  name). It's also covered independently by 6 unit tests.
- Search matches substrings (case-insensitive) against both `name` and `email`,
  not just prefixes.
- Since JSONPlaceholder only returns 10 static users, true pagination isn't
  meaningful for this dataset — pull-to-refresh was prioritized instead as the
  bonus feature with real user value here.
- "Empty state" is shown both when the API returns zero users and when a search
  query matches nothing, with different copy for each case.
- Company `catchPhrase` and `bs` fields are parsed but only `catchPhrase` is
  surfaced in the UI, since `bs` isn't meaningful to an end user.
- On wide viewports (web/desktop), list content is centered with a max width
  rather than stretching edge-to-edge, since the list is only ever 10 items.

## Bonus Features Implemented

- [x] Pull-to-refresh
- [x] State management (Provider)
- [x] Unit tests (sort/filter logic — 6 tests)
- [ ] Pagination (intentionally omitted — see assumptions above)
- [ ] Full clean architecture (repository interfaces/DI container) — kept to a
      pragmatic layered structure appropriate for a 24-hour scopeflutter doctor