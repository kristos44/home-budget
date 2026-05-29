# TODO

## Supabase: add OTP token to Magic Link email template (blocking sign-in)

The app uses `signInWithOtp` and verifies a 6-digit code, but the default Supabase email template only sends the magic link (`{{ .ConfirmationURL }}`), not the token. Result: emails arrive but contain no code to type in.

**Fix:** Supabase Dashboard → Authentication → Email Templates → **Magic Link** → replace body with something like:

```html
<h2>Twój kod logowania</h2>
<p>Twój 6-cyfrowy kod: <strong>{{ .Token }}</strong></p>
<p>Kod wygaśnie za godzinę.</p>
```

After this, sign-in works end-to-end on both mobile and web. No code change required.

## Google OAuth (future)

Switch from Magic Link to Google OAuth when ready.

**Why deferred:** Google Cloud Console UI was painful to set up during initial build session.

**Good news:** Supabase automatically links Google sign-in to an existing Magic Link account if the email matches — no migration needed. Just enable the provider and add a "Sign in with Google" button alongside the existing flow.

**Steps when ready:**
1. Google Cloud Console → Create OAuth 2.0 client ID (Web application)
   - Redirect URI: `https://dsmmzofoljiafxyrqqda.supabase.co/auth/v1/callback`
2. Supabase → Authentication → Providers → Google → paste client ID + secret
3. Supabase → Authentication → URL Configuration → add `budget://**` and `exp://**`
4. Install `expo-auth-session` and `expo-web-browser`
5. Add `signInWithGoogle()` to `src/lib/auth.ts` (see git history for previous implementation)
6. Add Google button to `app/(auth)/sign-in.tsx`
