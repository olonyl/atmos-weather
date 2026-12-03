# Atmos Weather

[![CI](https://github.com/olonyl/atmos-weather/actions/workflows/ci.yml/badge.svg)](https://github.com/olonyl/atmos-weather/actions/workflows/ci.yml)

A Flutter web app (desktop and mobile browsers): sign in with a demo account, then see the current weather for your location.

**Live demo:** https://olonyl.github.io/atmos-weather/

| | |
|---|---|
| Demo account | `demo@atmos.dev` / `Atmos-Demo-2026` (public, not a real credential; also shown on the login screen) |
| Design decisions | [DECISIONS.md](DECISIONS.md) |

## What it does

- **Sign in** with an in-memory demo account. The session lives only in memory and expires after 30 minutes. Reloading the page or signing out ends it.
- **Weather screen**: after you press *Show weather for my location*, the browser asks for permission, your position is rounded to about 1 km, and current conditions come from [Open-Meteo](https://open-meteo.com): temperature, feels like, humidity and wind. The icon follows the WMO weather code and day/night, and the sky of the main panel switches between a day and a night palette. Loading, permission denied, timeout and network or provider errors each have their own message and a retry.
- **Look**: a dark Material 3 theme with its own design tokens, built from native widgets (the sky and mountains are drawn with a CustomPainter, there are no image assets). Desktop and mobile web share the same components and switch layout at 600 px and 840 px.
- **Cache**: results are reused for 10 minutes per rounded location. *Refresh* always fetches again; returning to the tab reloads only if the data is older than 10 minutes.

Location is read once per session, is never stored, and is only sent (rounded) to Open-Meteo.

## Run it

Requires Flutter **3.50.1** (Dart 3.14). Geolocation needs `localhost` or HTTPS.

```sh
flutter pub get
flutter run -d chrome
```

To try session expiry quickly, shorten the lifetime (non-secret setting):

```sh
flutter run -d chrome --dart-define=SESSION_MINUTES=1
```

## Quality checks

The same steps run in [CI](.github/workflows/ci.yml) on every push and pull request.

```sh
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build web --release
```

Only `main` deploys to GitHub Pages, after those checks pass. The Flutter version is pinned in the workflow and `pubspec.lock` is committed. The workflow uses `/<repository>/` as base href, so another static host needs only a different `--base-href`.

## Structure

```text
lib/
  main.dart                 composition root: builds and wires everything
  app/                      MaterialApp, theme and design tokens
  core/                     injected clock; ui/ has shared components (background,
                            card, logo, sky scene, breakpoints)
  features/
    auth/
      data/                 AuthRepository contract, in-memory demo, Session
      ui/                   AuthViewModel, AuthGate, LoginPage
    weather/
      data/                 location + Open-Meteo services, repository (cache)
      ui/                   WeatherViewModel (sealed states), page, conditions card,
                            metric tile, composed weather icon
test/                       mirrors lib/; support/ has the fake clock and fakes
```

- **MVVM, per the [Flutter architecture guide](https://docs.flutter.dev/app-architecture)**: widgets render, `ChangeNotifier` view models hold state, repositories own the data policy, services talk to the outside world. State is `ChangeNotifier` + `ListenableBuilder` with no state-management package; screens with only two features did not need one.
- **Dependencies are passed in through constructors**, including the clock, so time-dependent behavior is tested deterministically.
- **The weather view model and its cache belong to the session**: they are created after sign-in and disposed on logout or expiry.
- Runtime dependencies: `http`, `geolocator`, and `material_ui` (`package:flutter/material.dart` is deprecated since Flutter 3.47).

## Tests

Unit and widget tests with hand-written fakes (no mocking library): session expiry at the exact boundary, parsing and failure mapping of the weather API, cache freshness, keys and shared requests, the screens' states, and the sign-in to logout flow. Run `flutter test`.

## Known limitations

- **Not tested on Safari/iOS or a real phone.** Verified on desktop Chromium (local build and the live site), including mobile-sized viewports and simulated denied/timeout location.
- Login is a **demo**; client-side session expiry is not a security boundary. See [DECISIONS.md](DECISIONS.md) for how it would be done in production.
- A reload signs you out (by design).
- No stale-if-error fallback, no city search or manual location, and only rounded coordinates are shown, not a place name.
- The Material icon set has no partly-cloudy or rain glyph, so weather icons are composed from sun/moon, cloud and drop/flake/bolt layers; some similar conditions (for example clear and mainly clear) share an icon and differ only in the text.
- The place is shown as *Current location* with the rounded coordinates: coordinates are not reverse-geocoded, which would send them to another provider.
- Flutter web builds its accessibility tree only after the user activates the "Enable accessibility" prompt; screen reader support was checked through that tree, not with a real screen reader.
- Open-Meteo's free tier is non-commercial, rate limited and has no uptime guarantee.

### Manual smoke check

1. Sign in with the demo account; a wrong password shows a generic error.
2. *Show weather for my location* and allow it; then deny it in the browser and confirm the message and *Try again*.
3. Press *Refresh*; switch tabs and come back within 10 minutes (no new request in the network tab).
4. With `SESSION_MINUTES=1`, wait: you are returned to the login with an expiry notice.

## AI-assisted development

Most of the code was written with an AI assistant (GitHub Copilot, see the `Co-authored-by` trailers) from requirements and decisions set by the author, in small verified slices. Where the first suggestion was changed:

- **State management:** the initial plan leaned towards Provider; `ChangeNotifier` + `ListenableBuilder` was chosen because two screens did not justify a package.
- **Plugin source read, not assumed:** `geolocator_web` reports "denied forever" for any `requestPermission()` failure and passes its timeout in microseconds, so the location service requests the position directly and applies its own 15 s timeout.
- **Cache design flaw caught:** with "manual refresh bypasses the cache" and one cache per session, the UI would never have used it, so returning to the tab reloads through the cache.
- **Tests fixed by understanding, not loosening:** several first drafts failed (illegal lifecycle transitions, a pending timer, a layout test that did not scroll).

## Attribution

Weather data by [Open-Meteo.com](https://open-meteo.com), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Code is MIT licensed, see [LICENSE](LICENSE).
