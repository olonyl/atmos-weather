# How AI was used

Most of the code in this repository was written by an AI assistant (GitHub Copilot) working from requirements and decisions set by the author. The commits carry a `Co-authored-by: Copilot` trailer. The author made the decisions and did the account-level steps (pushing, enabling GitHub Pages).

## How it was directed

- **Review before code.** A pre-existing planning document was re-validated against current sources instead of being followed. This found that the local Flutter (3.24.4) was two years behind the current stable (3.50.1), which changes which package versions are usable, and that Open-Meteo's CORS and terms matched what the plan assumed (checked with a live request).
- **Decisions written as requirements.** The session expiry rules, the cache policy and the CI/CD rules were specified up front (what to do, and what not to do), and the assistant was asked to challenge them and keep the scope proportional.
- **Small slices, each verified**: auth, weather, cache, CI, docs. Every slice ended with format, analysis, tests, a release build, and a run in a real browser.

## Where the first output was not accepted

- **State management.** The planning document leaned towards Provider; the decision was `ChangeNotifier` + `ListenableBuilder` with no package, because two screens did not justify one.
- **Plugin behavior was read, not assumed.** The source of `geolocator_web` showed that `requestPermission()` reports "denied forever" for any failure and that its `timeLimit` is passed in microseconds where the browser expects milliseconds. The location service therefore requests the position directly and applies its own 15 s timeout.
- **A design flaw caught in review:** with "manual refresh bypasses the cache" and one cache per session, the UI would never have hit the cache. The tab-return reload was added so the cache does something.
- **Tests that were wrong, not the code.** Several first-draft tests failed (illegal app-lifecycle transitions, a pending timer at the end of a test, a 320 px layout test that did not scroll) and were fixed by understanding why, not by loosening assertions.
- **Environment problems were diagnosed.** The SDK could not be upgraded in place, and a stale `android-studio-dir` setting made the new SDK loop; both were traced to their cause.
- **The real browser disagreed with the tooling once:** filling Flutter web text fields programmatically does not update their state, so the browser checks type with the keyboard.

## What was not verified

Safari/iOS and real phones were not tested; see the limitations in the [README](../README.md).
