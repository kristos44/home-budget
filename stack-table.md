# Stack — what's used and why

Mobile-first React Native app, built with Expo, talks to Supabase for data + auth.

## Quick map

```
Phone (iOS/Android)              Expo Go app
        ↓                             ↓
React Native components  ←  bundled by Metro  ←  TypeScript source
        ↓                                                ↓
NativeWind v4 (Tailwind classes)              Expo Router (file-based)
        ↓
Supabase JS client  →  REST/Realtime  →  Supabase (Postgres + Auth)
```

## Layer-by-layer

| Layer | Tech | Java/Clojure analogue | Why |
|---|---|---|---|
| **Language** | TypeScript (strict) | Java | Static types, interfaces ≈ Java interfaces, generics work similarly |
| **Mobile runtime** | React Native 0.81 | — | One JS codebase → native iOS + Android views |
| **Build/dev harness** | Expo SDK 54 | Spring Boot starter | Wraps RN with sane defaults; hides Xcode/Android Studio plumbing |
| **Dev app on phone** | Expo Go | hot-reload Tomcat | Loads JS bundle from dev server over the network; no native rebuild per change |
| **Routing** | Expo Router 6 | — (file-based, no JVM analogue) | Each file in `app/` is a route; `(auth)/` + `(app)/` are route groups |
| **Styling** | NativeWind v4 | — (think CSS-in-JS, but Tailwind) | Tailwind classes compiled to RN styles on native + real CSS on web |
| **CSS pipeline** | Tailwind 3.4 + PostCSS | — | Tailwind utility classes; NativeWind compiles them |
| **Bundler** | Metro (Expo default) | Maven build | Bundles JS, processes imports, hot-reloads |
| **Transpiler** | Babel (`babel-preset-expo`) | javac | TS → JS, JSX → JS function calls |
| **Backend** | Supabase | Postgres + Spring Security + WebSocket | Managed Postgres + Auth + Realtime; free tier; no self-hosting |
| **DB client** | `@supabase/supabase-js` v2 | JDBC + HikariCP | REST + Realtime WS client; types generated from the schema |
| **Auth** | Supabase Magic Link (email OTP) | Spring Security OAuth/OIDC | 6-digit code by email, no password to manage. Google OAuth deferred (see `TODO.md`) |
| **Session storage** | `@react-native-async-storage/async-storage` | preferences/keystore | Persists JWT on device so user stays signed in |
| **Web target** | `react-native-web` | — | RN components render to DOM. Only useful for dev; product is mobile |
| **Icons** | `@expo/vector-icons` (Material Symbols) | — | Icon font matching the design mockups |
| **SVG** | `react-native-svg` | — | Circular progress ring on Category Detail |
| **Safe-area handling** | `react-native-safe-area-context` | — | Insets for notches / home indicator on iPhone X+ |
| **Package manager** | npm | Maven/Gradle | `package.json` ≈ `pom.xml`; `package-lock.json` ≈ resolved tree frozen to disk |

## What's deferred / not yet picked

| Concern | Status |
|---|---|
| State management | Not picked — Zustand or React Query when needed. Currently using local component state + direct Supabase calls in screens |
| Form library | Not picked — plain `useState` for now |
| Test runner | None — no tests written yet |
| Native build | Expo Go (dev) only. EAS Build → TestFlight when stable |
| Push notifications | Skipped per requirements |
| Analytics | Skipped per requirements |

## Conventions

- All UI strings live in `src/i18n/pl.ts` (Polish baseline). Use `useTranslation()` to read them. No hardcoded strings in components.
- DB schema in `supabase/migrations/`. RLS enabled on every table; `my_household_id()` helper scopes everything.
- Routes split into `(auth)/` (sign-in) and `(app)/` (everything post-auth). Root `_layout.tsx` redirects based on session.
- Currency is Polish złoty (`zł`), formatted inline (`230 / 1000 zł`).
- Budget period is payday-to-payday, not calendar month. `getCurrentPeriodStart()` in `src/lib/period.ts` computes the active period start date from `households.payday_day`.

## How to run

```bash
cd D:/projects/budget/app

# Dev server — use --tunnel if phone can't reach LAN
npx expo start --tunnel

# Scan QR with Expo Go on your iPhone, or press 'w' for web in browser

# Type check
npx tsc --noEmit
```