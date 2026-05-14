# Budget App — Requirements & Proposed Stack

> Based on design files: `main.html` (Dashboard), `category-details.html` (Category Detail)
> Currency: Polish Złoty (zł)

---

## Screens

### 1. Dashboard (main screen)
- Top bar: user avatar, "Budget" title
- Scrollable 2×2 grid of category cards
- Each card:
  - Color-coded top accent bar (unique per category)
  - % spent (headline)
  - "SPENT" label — turns red when at 100%
  - Amount spent / total budget (e.g. `230 / 1000 zł`)
  - Inline quick-add: number input + "Add" button
  - Category icon + name at bottom
- Odd number of categories: last card sits top-left of final row
- Bottom nav: TBD (depends on final screen count)

### 2. Category Detail
- Top bar: back, category name, overflow menu
- Circular progress ring with % in center
- Summary card: spent, budget, remaining, linear progress bar
- "Recent Spending" list — transactions for current period
  - Optional label, timestamp, amount

### 3. Add Expense (dialog)
- Triggered from dashboard quick-add button
- Fields: amount (required), label/description (optional)
- If the category has subcategories → optional dropdown to pick one
- Saves to the tapped category (and subcategory if selected)

### 4. Settings (planned)
- Payday date (1–31) — defines budget period start
- Per-category: name, icon, monthly budget amount
- Add / remove categories (soft cap TBD)

---

## Functional Requirements

### Categories
- User-configurable: add, remove, rename, set icon, set budget
- Displayed in scrollable 2×2 grid
- No fixed set — defaults on first launch:
  - **Codzienne** (subcategories: Życie, Transport, Atrakcje, Inne)
  - **Mąż**
  - **Żona**
  - **Extra**

### Subcategories
- Only categories that have subcategories defined show the subcategory dropdown in Add Expense
- Subcategory selection is optional — expense saves fine without one
- In the DB, subcategories are categories with a `parent_id` — the system is generic, any category can get subcategories
- Category Detail screen for a category with subcategories breaks spending down by subcat

### Budget Period
- Payday-to-payday (not calendar month)
- User sets payday day of month (e.g. day 10)
- Period = from payday this month to day before payday next month
- Resets automatically each period

### Adding Expenses
- Quick-add inline on dashboard card → opens dialog
- Dialog: amount (required), label (optional), subcategory dropdown if applicable (optional)
- Saved with timestamp, linked to category (+ subcategory if selected) and current period

### Sharing
- Shared budget between users (husband + wife initially)
- Real-time sync via Supabase
- Auth required (each user has an account)

### Localisation
- UI language: Polish (pl) as the baseline
- All user-facing strings live in `src/i18n/pl.ts` (flat key-value)
- A `useTranslation()` hook provides strings to components
- Adding another language = add a new file + a toggle; no library dependency needed

### Skipped for now
- Analytics tab
- Push notifications

---

## Decided Stack

**React Native + Expo + Supabase**

| Layer | Choice | Notes |
|-------|--------|-------|
| Language | TypeScript | Typed JS; interfaces ≈ Java interfaces |
| UI | React Native + NativeWind | Tailwind classes, ports directly from design |
| Navigation | Expo Router | File-based routing |
| Backend / DB | Supabase | Postgres, auth, realtime, free tier |
| Build & distribution | Expo (EAS) | Expo Go for dev; EAS Build for TestFlight/App Store |
| State | Zustand or React Query | TBD when we start building |

### Distribution plan
1. **Now:** Expo Go — install on both phones, share instantly, no cost
2. **When stable:** EAS Build → TestFlight ($99/yr Apple Developer account)
3. **Optional:** App Store submission

### Android path
Same codebase, add EAS Build target for Android. No rewrite needed.
