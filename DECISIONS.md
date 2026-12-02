# Decisions

## 1. Weather API: Open-Meteo

Chosen because it needs **no API key**, allows browser requests (CORS `*`, checked against the live endpoint) and takes plain coordinates, so a static site has no secret to protect. APIs that need a key (OpenWeatherMap, WeatherAPI) would put it in the Flutter bundle, where every visitor can read it (`--dart-define`, `.env` and assets are all public). The US National Weather Service only covers the US.

Implications: values are model-based (updated every 15 min), not station readings. The free tier is non-commercial (10k calls/day) and CC BY 4.0, so the UI shows attribution. There is no uptime guarantee. Units and `timezone=GMT` are requested explicitly, and timestamps are parsed as UTC because the API returns them without an offset. If a key were required, it would live behind a small proxy (e.g. an Azure Function), never in the bundle.

## 2. Security decision: session handling

A session is a random 256-bit opaque token (`Random.secure`) kept **in memory only**, with an **absolute 30-minute expiry** (configurable, no sliding window). Expiry is enforced by comparing UTC timestamps with an injected clock when the app resumes and before protected actions; the timer only updates the UI, because background tabs throttle timers. Nothing goes to `localStorage`/`sessionStorage`: any script on the page can read them, so one XSS would leak a reusable session. Login errors are generic and a rejected password is cleared. The weather state is created and disposed with the session, so logout or expiry also drops cached data and in-flight responses.

Implications: a reload logs the user out (accepted). The demo credentials are public and compared in plain text on purpose: hashing inside a client bundle would only simulate security. Client-side expiry is a demonstration, not a security boundary, since the user controls the client; the server must enforce it.

## 3. Tradeoff: freshness vs. requests and complexity

An in-memory cache per rounded location (about 1 km), **TTL 10 min**. Manual refresh bypasses it, and returning to the tab reloads so the TTL decides whether that costs a request. 10 min is below the provider's 15 min update interval, so waiting rarely costs freshness, and fewer calls help a shared free quota. Without the tab-return rule the cache would never be hit, since refresh bypasses it. Cost: data can be up to 10 min older than what the provider has; nothing is persisted (privacy), so a reload fetches again.

Not built: stale-if-error (showing up to 30-min-old data with a warning when the provider fails), because every new state touches the view model, UI and tests. With more time I would add it, tune the TTL from real usage, and add a city search for users who deny location.

## 4. Authentication in production

Delegate identity: **OIDC Authorization Code + PKCE** with a provider (Auth0, Entra ID, Keycloak) through a **backend-for-frontend** (e.g. ASP.NET Core). Tokens stay on the server; the browser only gets an opaque `__Host-` session cookie (`HttpOnly; Secure; SameSite`). The server authorizes every API call, rotates, expires and revokes sessions, and adds CSRF protection, rate limiting, MFA/passkeys, audit logging and secrets in a vault. It validates `state`, `nonce` and exact redirect URIs. If passwords were self-managed: Argon2id. A browser-only PKCE client is simpler, but leaves tokens readable by scripts.
