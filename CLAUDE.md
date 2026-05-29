# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repo layout

This is not a single project — it's a workspace with three top-level concerns:

- `app/` — React Native + Expo app (the product). Has its own `CLAUDE.md` with stack/architecture details specific to the app code. **Read it before editing anything under `app/`.**
- `supabase/migrations/` — Postgres schema for the backend (Supabase). Schema lives here; the hosted DB is the source of truth at runtime.
- `main.html`, `category-details.html`, `budget-app-design.jpg` — Google Stitch design exports (Tailwind / Material Design 3, warm orange, Manrope). These are the **UI source of truth** for the Dashboard and Category Detail screens. When implementing UI, match these, not your own taste.

Other root files: `REQUIREMENTS.md` (functional spec), `stack-table.md` (layer-by-layer stack rationale with Java/Clojure analogues), `TODO.md` (currently: Supabase Magic Link template needs `{{ .Token }}`).

## Running the app

`start-app.ps1` (Windows) and `start-app.sh` (bash) both `cd app/` and run `npx expo start`, teeing output to `logs/expo-<timestamp>.log`. Use these instead of running expo manually so logs are captured. Pass `--tunnel` (sh script forwards args) if the phone can't reach the dev server on LAN.

Type check: `cd app && npx tsc --noEmit`. No test suite.

## Architecture — the parts that aren't obvious from the file tree

**Two users, one shared budget.** The data model is `households` ← `household_members` ← `auth.users`. Every domain table (`categories`, `expenses`) has `household_id` and is gated by an RLS policy `using (household_id = my_household_id())`. `my_household_id()` is a SQL helper that looks up the calling user's household from `household_members`. **Any new table must follow this pattern** — add `household_id`, enable RLS, add the `members only` policy.

**Budget period is payday-to-payday, not calendar month.** `households.payday_day` (1–31) defines the cycle. `app/src/lib/period.ts:getCurrentPeriodStart()` derives the active period's start date. Expenses store `period_start` at insert time so queries for "current period" filter on equality, not range math. Any new "this period" query must go through `getCurrentPeriodStart()`.

**First-login bootstrap.** `app/src/lib/household.ts:ensureHousehold()` runs on every auth state change. If the user has no `household_members` row, it creates a household, links the user, and calls the `seed_default_categories(p_household_id)` Postgres function (defined in `001_initial_schema.sql`) which inserts Codzienne / Mąż / Żona / Extra plus Codzienne's four subcategories. Don't seed defaults from the client — extend the SQL function instead.

**Categories and subcategories share one table.** `categories.parent_id` self-references — null = top-level, non-null = subcategory. `expenses` has both `category_id` (required, restrict) and `subcategory_id` (nullable, set null). The Add Expense dialog only shows the subcategory dropdown when the picked category has children. Any category can have subcategories; it's not special-cased to Codzienne in the schema.

**Expo Router with auth gating.** `app/app/_layout.tsx` watches the Supabase session and redirects between `(auth)/` (sign-in only) and `(app)/` (everything post-auth) route groups. `add-expense.tsx` is a modal screen (`presentation: 'modal'`). The `@/*` path alias in `tsconfig.json` maps to `app/src/*`.

**i18n is a hand-rolled hook, not a library.** All user-facing strings live in `app/src/i18n/pl.ts` (flat key-value, Polish baseline). Components read via `useTranslation()`. Never hardcode UI strings — add a key to `pl.ts` first.

**Currency is Polish złoty,** formatted inline as `230 / 1000 zł` (not via `Intl.NumberFormat` with a currency code).

## Auth quirk to know

Sign-in uses `signInWithOtp` + 6-digit code verification. Supabase's default Magic Link email template only sends `{{ .ConfirmationURL }}`, so the email arrives but contains no code. The template must include `{{ .Token }}` (see `TODO.md`). This is a dashboard-only config — no code fixes it.
