# Movie App

A Flutter movie app built for the Route Academy course. Users can register and log in, browse and search movies from the YTS API, view movie details, manage a Watch List, and see their viewing history.

## Features

- **Authentication:** Register, Login, Reset Password and Logout, with the token stored securely on the device.
- **Splash:** Checks the stored token and routes to Home (logged in) or Onboarding (logged out).
- **Onboarding:** Six intro screens built from one data-driven widget.
- **Home:** "Available Now" carousel and "Watch Now" list.
- **Browse:** Movies grouped by genre in a responsive grid (columns adapt to the screen width).
- **Search:** Real search by movie name, with debounce.
- **Details:** Backdrop, rating, genres, summary, cast, screenshots, similar movies and a Watch List (heart) button.
- **Profile:** User data, Update Profile, Reset Password, Watch List and History.
- **History:** Stored locally with SharedPreferences, newest first.

## Tech stack

| Area             | Package                                                  |
|------------------|----------------------------------------------------------|
| State management | `flutter_bloc` (Bloc and Cubit), `equatable`             |
| Networking       | `dio` (token interceptor, 401 handling)                  |
| Local storage    | `shared_preferences`, `flutter_secure_storage` (token)   |
| UI               | `carousel_slider`, `flutter_svg`, `cached_network_image` |

## Project structure

```
lib/
├── core/            # Dio client, API constants, exceptions, token storage, shared widgets
├── features/
│   ├── auth/        # data (repository), presentation (bloc, screens) and splash
│   ├── favorites/   # Watch List (repository, cubits, heart button)
│   ├── history/     # local history (repository, cubit, list widget)
│   └── profile/     # profile data, bloc, update screen
├── bloc/            # Home, Browse, Details and Search blocs
├── repository/      # MovieRepository (YTS API)
├── model/           # Movie and MovieDetails models
├── screens/         # tabs and onboarding
├── widget/          # reusable movie cards
└── common/          # colors and assets
```

## APIs

- **Movies:** YTS API (`list_movies`, `movie_details`, `movie_suggestions`).
- **Auth, Profile and Watch List:** Route Movies API (`https://route-movie-apis.vercel.app`).

## Mock mode

The Route API server is no longer available, so the app runs against a **mock interceptor** that simulates the same endpoints (register, login, reset password, profile, favorites). Each mock request waits 3 seconds so the loading states are visible.

The Dio, Repository and Bloc code is the real one and does not change. To switch to the live server, set `useMockApi` to `false` in `lib/core/constants/api_constants.dart`.

Demo account in mock mode: `test@test.com` / `Test123@`

## Getting started

```bash
git clone https://github.com/karimasaad2005-source/movie_application.git
cd movie_app
flutter pub get
flutter run
```

Requirements: Flutter SDK 3.x, Android Studio or VS Code, and an emulator or device with internet access.

## Author

karima saad