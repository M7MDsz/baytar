# Baytar · بيطار

Virtual veterinary consultations for animal owners in Saudi Arabia. Owners create animal profiles, describe a case
(text, voice, photos, video), book a licensed veterinarian and meet them by video. Veterinarians publish their times,
review assigned cases, run the consultation and document the outcome. Administrators verify licenses.

SWE 444 team project, King Saud University.

- **Languages:** Arabic (the default, right to left) and English (left to right). Switch on the sign-in page or under
  Account > Language; the choice is saved on the device. On the web, `?lang=en` or `?lang=ar` in the address picks it.
  The consultation record PDF, the AI summary and voice transcripts stay in Arabic.
- **Live demo:** https://baytar.vercel.app/ (one tap to try it as an owner, a vet or an admin; the Android APK is on the same page)

## Stack

| Part | Choice |
|---|---|
| Mobile app | Flutter (Dart), Arabic-first, right to left |
| Backend | Supabase: PostgreSQL 17 with row level security, Auth, Storage, Realtime, Edge Functions (Deno), pg_cron |
| Video | LiveKit Cloud (token issued by the `consultation-token` function) |
| Push | Firebase Cloud Messaging (sent by the `push-dispatch` function) |
| AI | Google Gemini: the Arabic transcript of a voice description (`transcribe-voice`) and the case summary for the veterinarian (`summarize-case`), with a fallback to other models when one is out of quota |
| Email | Emails with a 6-digit code, in Arabic and then English in the same email (sign-up, password reset), sent through the team's email relay (an Apps Script web app in the team's bot Gmail) by the Auth Send Email hook (`send-email`) and the `password-reset` function. Demo accounts (`@example.com`) cannot receive mail: their codes go to the `mail_outbox` table, which the class-demo inbox shows |

## Run it

1. Install Flutter 3.47.8 (Dart 3.13). Older Flutter versions cannot resolve the packages.
2. Team members: copy `env.json` from the team's private secrets folder (the handover pack's
   `3 - Secrets (keep private)`) to the repo root. It points the app at the hosted Baytar project, where the demo
   accounts and data live; their sign-in details are in the same folder. Never commit `env.json`.
3. `flutter pub get`
4. `flutter run -d chrome --dart-define-from-file=env.json`

To just show the app without building it, use the demo in the handover pack (`START-BAYTAR-DEMO.cmd`).

**Demo accounts.** The hosted project has ready-made accounts: an owner with animals and past consultations, three
verified veterinarians, one veterinarian waiting for licence review, and an administrator. Their sign-in details are
in the team's private secrets folder, never in this repository; the live demo page shows the owner, vet and admin
accounts it signs in with, so every visitor shares them. They use `@example.com` addresses, which cannot receive
mail, so their codes (sign-up, password reset) go to the `mail_outbox` table, which the class-demo inbox in the
handover pack shows. A new account with a real address gets its code by email.

**Before a live demo** (Showcase Day), run `PREPARE-CLASS-DEMO.cmd` from the handover pack, not during the demo: it
removes rehearsal cases and bookings, clears notifications and sign-in locks, puts the pending veterinarian back for
review, publishes fresh slots (the first one a few minutes away) and stages the Sprint 4 examples.

### Your own local backend (optional)

`supabase start`, then `supabase db reset` (applies every file in `supabase/migrations`), then copy
`env.example.json` to `env.json` with the URL and publishable key printed by `supabase start`. A local database
starts empty: the demo accounts do not exist there, so create an account in the app first.

Edge Function secrets (never commit them): `supabase secrets set LIVEKIT_URL=... LIVEKIT_API_KEY=... LIVEKIT_API_SECRET=... PUSH_WEBHOOK_SECRET=... FIREBASE_SERVICE_ACCOUNT='{...}'`.
AI: `GEMINI_API_KEY=... GEMINI_MODEL=... AI_WEBHOOK_SECRET=...`, plus two rows in `app_config`: `ai_url` (the
summarize-case function URL) and `ai_secret` (same value as `AI_WEBHOOK_SECRET`).
Email: `EMAIL_RELAY_URL=... EMAIL_RELAY_SECRET=... SEND_EMAIL_HOOK_SECRET='v1,whsec_...'`, and in the Auth settings the
Send Email hook pointing at `<project URL>/functions/v1/send-email` with the same hook secret (see `supabase/config.toml`).
Push also needs `android/app/google-services.json` from the Firebase console, and two rows in `app_config`:
`push_url` (the push-dispatch function URL) and `push_secret` (same value as `PUSH_WEBHOOK_SECRET`).

Signed Android release: keep a `key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) and its
keystore outside the repository, set `BAYTAR_KEY_PROPERTIES` to its path (or put it at `android/key.properties`, which
is git-ignored), then `flutter build apk --release --dart-define-from-file=env.json`. Without it, release builds are
signed with the debug key.

Administrators are not created from the app. Promote an account in SQL:
`update profiles set role = 'admin' where email = '...';`

## Checks

```
flutter analyze
flutter test
deno test supabase/functions/
```

GitHub Actions runs all three on every push and pull request, with Flutter pinned to 3.47.8.

## Keeping the hosted project awake

Free Supabase projects pause after 7 days without activity. The `Keep the backend awake` workflow
(`.github/workflows/keep-alive.yml`) asks the database one read-only question every third day, using only the
publishable key. It needs two repository secrets, `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` (Settings → Secrets
and variables → Actions). Run it by hand from the Actions tab to check it. GitHub stops scheduled workflows in a public
repository after 60 days without a commit; one commit, or "Enable workflow" in the Actions tab, starts it again.

## Where each story lives

| Story | App code (`lib/features/`) | Database (`supabase/migrations/`) |
|---|---|---|
| US-01, US-02 Animal profile | `animals/` | `*_us01_us02_animal_profiles.sql` |
| US-03, US-05, US-06 Case, media, drafts | `cases/` | `*_us03_us05_us06_cases.sql` |
| US-04 Voice description | `voice/` | `*_us04_voice_storage.sql` |
| US-07 Submit a case | `cases/case_form_screen.dart`, `case_review/` | `*_us07_submit_case.sql` |
| US-08, US-09, US-10 Find a veterinarian | `vets/` | `*_us08_us09_us10_browse_veterinarians.sql` |
| US-11 Book | `booking/` | `*_us11_book_appointment.sql` |
| US-12, US-13 Reschedule, cancel | `reschedule/`, `booking/appointment_detail_screen.dart` | `*_us12_us13_reschedule_cancel.sql` |
| US-14 Join (owner) | `consultation/` | `*_us14_join_consultation.sql`, `functions/consultation-token` |
| US-15 Video, voice or text, messages | `consultation/`, `vet_consultation/` | `*_us15_consultation_mode.sql` |
| US-16 View outcome | `outcomes/` | `*_us16_view_outcome.sql` |
| US-17, US-18, US-21 Case review, info request, referral | `vet_cases/`, `case_review/` | `*_us17_*.sql`, `*_us18_*.sql`, `*_us21_*.sql` |
| US-19 Conduct consultation (vet) | `vet_consultation/` | `*_us19_conduct_consultation.sql` |
| US-20 Document outcome | `outcome_editor/` | `*_us20_document_outcome.sql` |
| US-22, US-23 Consultation history | `history/` | `*_us22_us23_consultation_history.sql` |
| US-24 AI case summary | `case_summary/` | `*_us24_case_summary.sql`, `functions/summarize-case` |
| US-25, US-27, US-28 Review the summary | `case_summary/` | `*_us25_us27_us28_review_summary.sql` |
| US-26 Edit the summary | `case_summary/` | `*_us26_edit_summary.sql` |
| US-29, US-30 Account, sign in | `auth/` | `*_us29_owner_accounts.sql`, `functions/sign-in`, `functions/send-email` |
| US-31, US-32 Vet registration, license check | `vet_registration/`, `admin/` | `*_us31_*.sql`, `*_us32_*.sql` |
| US-33 Time slots | `slots/` | `*_us33_time_slots.sql` |
| US-34 Vet appointments | `vet_appointments/` | `*_us34_vet_upcoming_appointments.sql` |
| US-35 Notifications | `notifications/` | `*_us35_notifications.sql`, `functions/push-dispatch` |
| US-36 Voice transcript | `voice/` | `*_us36_voice_transcript.sql`, `functions/transcribe-voice` |
| US-37 Treatment note | `treatment_notes/` | `*_us37_treatment_note.sql` |
| US-38 Rate a consultation | `ratings/` | `*_us38_rate_consultation.sql` |
| US-39 Admin dashboard | `admin_dashboard/` | `*_us39_admin_dashboard.sql` |
| US-40 Reset a forgotten password | `auth/forgot_password_screen.dart` | `*_us40_*.sql`, `functions/password-reset` |
| US-41 Follow-up | `follow_ups/` | `*_us41_follow_up.sql` |
| US-42 Medication reminders | `medication_reminders/` | `*_us42_medication_reminders.sql` |
| US-43 No-show | `no_show/` | `*_us43_no_show.sql` |
| US-44 Consultation record PDF | `record_pdf/` | `*_us44_consultation_record_pdf.sql` |

Each feature folder has a `*_feature.dart` file with its routes and tabs; `lib/app/features.dart` lists them all.

## Security model

Every table has row level security on, with no access by default. Each story's migration opens only what that story
needs (for example, a veterinarian can read a case only while holding an appointment for it). Multi-step actions
(booking, reschedule, cancel, submit, approve) run as database functions that check the caller and the rules in one
transaction.
