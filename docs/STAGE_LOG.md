# Stage log

Older stages (0 to 9): docs/archive/STAGE_LOG_ARCHIVE.md

If a session ends early, continue from the last entry here.

## Privacy operator: IKAFE Undip (30 Nov 2026)
- kOperatorName is IKAFE Undip (Farrel's choice, data controller). Section 4 of both policy texts names Bigma as the party that builds and runs the app for Ikafe.
- kOperatorAddress is a [FILL IN] marker until IKAFE confirms its postal address, so the release gate (build-apk) fails on purpose until then.

## Hide member emails from other members (30 Nov 2026)
- Migration 20261130120000 revokes select on alumni_profiles.email from anon and authenticated (no other column changes). Rollback: supabase/rollback_hide_member_email.sql.
- kProfileColumns has no email; your own email comes from the sign-in (withSessionEmail). Profile setup fallback looks up by user_id, not email.
- Privacy text no longer admits the email gap; policy version 2026-11-30 (everyone accepts again). Test: test/security_fixes/hide_member_email_test.dart.

## Sponsor grid on Welcome and PIN lock (28 Nov 2026)
- SponsorSlot shows all sponsors at once as a still grid (SponsorGrid, white tiles, 4 per row, tiles at most 110 px for 1 to 3). Home keeps the carousel. Flag kStartScreensUseGrid.
- Views: every sponsor counted once when half the grid is on screen; taps still ask first. On 360x640 the "Ganti akun" link needs a scroll.
- Home uses the same grid (max 480 px wide). Black-background demo logos made white (web/sponsors/*-white.jpg).
- TEMPORARY migration 20261128100000 allows exactly those 5 addresses as sponsors.image_url and points the 5 demo rows at them; rollback supabase/rollback_sponsor_logo_temp_allow.sql restores the strict rule once real logos are uploaded in Admin.

## Phone Back button map and first-run fix (26 Nov 2026)
- docs/BACK_MAP.md lists what Back does on every screen; test/back_map_test.dart fails when a screen is missing from it.
- Bug fixed: Consent, PIN offer and first profile left a stale Welcome under them, so Back walked to Welcome. They are now the first screen (Back asks to exit). Tests: test/back_first_run_test.dart.
- test/back_android_test.dart checks the app tells Android "I handle Back" on every first screen (Android closed the app before asking otherwise). No migration.

## Fewer email codes at login (24 Nov 2026)
- Live logs: a correct code made the sign in (session kept) but the app was not entered (Back, reload), then the email box asked for a second code.
- VerificationScreen now resumes a stored sign in (claim_alumni_profile again, no code). Network slips keep the sign in; no stored sign in changes nothing.
- No change to the PIN lockout or to "Keluar dari browser ini". No Supabase setting needed: sessions live for days, none time-boxed.

## CV button "url tidak valid" (24 Nov 2026)
- Cause: signed CV link (long token) was refused by the 500 letter limit meant for typed links.
- App-made links now allow 4000 letters (kMaxSignedUrlLength); LinkedIn and portfolio keep 500.
- No migration: cvs bucket already limits reading to the job's poster.

## Phone web: zoom and half-height screen (24 Nov 2026)
- viewport_guard.js: no stuck zoom on any phone; desktop Ctrl+wheel zoom works.
- App drawn in the top half after the keyboard closed (Android): guard sends Flutter a resize when the app is shorter than the screen and nobody types.
- English leftovers (product posted snackbar, "All" in Kategori, business limit note, product dialogs) now Indonesian.

## Five admin and business fixes (24 Nov 2026)
- One PIN per account: migration 20261124100000_account_pin (member_pins bcrypt hash, pin_status/pin_set/pin_check/pin_remove for the signed in person, 5 tries per account, replacing needs old PIN or fresh email sign in). App checks on the server, caches a hash for offline, moves old device PINs. Tests: 33_account_pin_test.sql, test/lock/account_pin_test.dart.
- Admin Bisnis and Marketplace: Detail button and read-only detail screens (test/admin_details_test.dart).
- Business size Mikro/Kecil/Menengah/Besar on the card and as a filter, from approved_band, no migration (test/business_size_test.dart).
- Kontak Ikafe: visible open button per contact, WhatsApp 08xx and group links, bare Instagram handles (test/kontak_ikafe_links_test.dart). NIB blue tick unchanged (already admin-verified).

## Admin Riwayat search and filters (16 Nov 2026)
- Admin > Riwayat: search (action, reason, admin name), Jenis and Waktu filters, Hapus filter. The database filters, so older rows are found (300 per search).
- Migration 20261116210000_admin_log_search: admin_actions_search (admin only, LIKE wildcards literal) and an index. Tests: 30_admin_log_search_test.sql, test/admin_log_test.dart.

## Admin permanent delete of jobs and listings (16 Nov 2026)
- Admin > Jobs: "Hapus" next to Tangguhkan. Marketplace review > Reports: "Hapus" next to Sembunyikan produk. Both need a reason and typing HAPUS.
- Migration 20261116200000_admin_delete_posts: admin_job_delete (with applications, notifications, email log) and admin_listing_delete; admin only, login required, Riwayat row. Files go through the storage cleanup triggers. Tests: 29_admin_delete_posts_test.sql, test/admin_delete_posts_test.dart.

## Admin remove member and their data (16 Nov 2026)
- Admin > Anggota > member: "Hapus anggota dan datanya" (reason + type HAPUS). Hidden for admins and yourself.
- Migration 20261116190000_admin_remove_member: account_delete body moved to account_delete_core (not callable by the app); account_delete keeps assert_caller then core; admin_member_remove (admin only, login required, Riwayat row with reason only). Tests: 28_admin_remove_member_test.sql, test/admin_member_remove_test.dart.

## NIM removed from app and database (16 Nov 2026)
- Farrel: erase NIM entirely, no backup. App: NIM row, profile_nim call, NIM in privacy text and delete list removed. Seed keyed on email.
- Migration 20261116180000_remove_nim: clears passwords equal to the NIM, drops provision_alumni_accounts, profile_nim, the nim column and key; restrict_update and account_delete without nim. Rollback restores empty schema only.
- SQL runners now apply each migration twice in a row (the chain no longer replays on top of the drop). Tests: 28_remove_nim_test.sql, test/security_fixes/remove_nim_test.dart.

## Admin management in the app (16 Nov 2026)
- Admin > Kelola admin: list admins, Tambah admin (pick an active verified member, confirm), Hapus akses (confirm). Cannot remove yourself, the last admin or an owner admin.
- Migration 20261116140000_admin_manage_admins: app_admins.is_owner (Farrel's profile), admin_admins_list / admin_admin_add / admin_admin_remove, refused while require_login is off, Riwayat row each. Tests: 27_admin_manage_admins_test.sql, test/admin_admins_test.dart.

## Admin member suspend and jurusan fix (16 Nov 2026)
- Admin > Anggota (was Ubah profil anggota): Admin and Ditangguhkan tags, Status filter, Tangguhkan / Aktifkan lagi with reason and confirm, Perbaiki jurusan. No NIM (being removed).
- Migration 20261116131000_admin_member_status: admin_members_list, admin_member_set_suspended, admin_member_set_major (admin only, Riwayat row each). Tests: 26_admin_member_status_test.sql, test/admin_member_status_test.dart.

## Sponsor card shape (16 Nov 2026)
- Sponsor picture 16:9 instead of 2:1 (card 1.6 with the bar), admin crop and hint "1600 x 900". At most 480 px wide and centred on wide screens. No migration (old images are shown cropped to 16:9).

## Web stage 4: lists in columns on wide screens (16 Nov 2026)
- New `ResponsiveListView` and `ResponsiveColumns` (`lib/widgets/responsive_list.dart`): one column on phones (the plain list, unchanged), 2 to 3 columns when there is room. Used by Admin home (2 max), Admin Businesses, Members, Marketplace, Businesses, Jobs.
- From 1440 px the desktop column is 1200 wide (`shellContentWidth`). Checked in a browser at 390, 768, 1024, 1280, 1920.
- Tests: `test/web_stage4_wide_lists_test.dart`. Full suite passes.

## Web stage 3: screens open inside the column on desktop (16 Nov 2026)
- From 1024 px, screens opened from a tab (News, Requests, Notifications, Admin) open in a navigator inside the content column, so the side nav stays. Browser back and a side nav tap close them first. Phones and tablets unchanged (full screen).
- Sign out, Keluar and Delete account use the root navigator so they still replace the whole app. Home hides its logo on desktop (shown once, in the side nav).
- Tests: `test/web_stage3_popups_test.dart`. Full suite passes.

## Web stage 2: app shell and web addresses (16 Nov 2026)
- From 1024 px a left side nav (logo, Home, Members, Explore, Profile) replaces the bottom bar. Tabs sit in a centred column (720 tablet, 960 desktop). Phone layout unchanged.
- Web addresses: `/`, `/members`, `/explore`, `/explore/businesses`, `/explore/jobs`, `/profile` (`lib/platform/app_location.dart`). Refresh opens the same tab after the PIN; back from a tab goes Home. Clean paths (`usePathUrlStrategy`), `vercel.json` rewrites every path to index.html.
- Tests: `test/web_stage2_shell_test.dart` (390, 768, 1280). Full suite passes. Pushed screens (News, Requests, Admin) still cover the whole window: later stages.

## Hack test fixes (13 Nov 2026)
- Migration `20261113100000_hack_test_fixes.sql` (+ rollback, `24_hack_test_fixes_test.sql`): anon cannot read `alumni_profiles`; job application status cannot be edited and applying needs you to be the applicant (when login is required); `cvs` bucket private (poster reads by signed link, `job_applicants_screen.dart`); uploads need sign in; `claim_alumni_profile` needs a confirmed email.
- Also `20261113120000_real_login_cutover.sql` (+ `rollback_real_login_cutover.sql`): the login switch as a migration, because the connector prompt could not be answered. Left out of the beta test chain, applied twice at the end of `run_fresh_chain.sh`. Production build has REAL_LOGIN=true (Vercel env). Still open: signed in members can read each other's email/user_id (directory needs an RPC).

## Sponsor carousel (10 Nov 2026)
- New: Home carousel under the four tiles (`SponsorBanner`, reuses `BannerCarousel`: auto slide, dots, swipe). White 16:5 card, fixed "Disponsori" label, asks before opening the link, hidden when empty, on load error, or while the profile is incomplete.
- Admin > Sponsor: many sponsors, each with image (cropped 16:5), https link, optional dates, order, show/hide, delete. Views (once per sponsor per Home open) and taps (after Buka) are counted per sponsor per day, numbers only, shown in the admin list (`sponsor_events`, `sponsor_event()`).
- Migration `20261110130000_sponsors.sql` (+ `rollback_sponsors.sql`, `23_sponsors_test.sql`): table, `home_sponsors()`, admin list/save/delete, bucket `sponsor-images`. Applied on merge by the deploy workflow. Privacy text (ID and EN) has a Sponsor bullet; policy version bumped to 2026-11-10, so everyone accepts again.

## Sponsor form fixes (10 Nov 2026)
- A link typed as `mandiri.com` passed the form check but was sent without `https://`, so the database refused it and the form showed the announcement text "Judul dan isi wajib diisi". The link is now saved as `https://mandiri.com`, and a refused sponsor save says "Data sponsor belum benar...".
- Sponsor card is 2:1 instead of 16:5 (about 175 px high on a phone), upload hint 1600 x 800. No migration.

## PIN kept when the sign in expires (3 Nov 2026)
- App start with REAL_LOGIN and no stored session wiped the PIN (`clear()`), so the next login asked to create a new PIN. Now it signs out only; the PIN stays with its owner.
- Test: `test/real_login_test.dart` (PIN still there after session expiry). Analyze clean, full suite passes.

## Review fixes after the redesign merge (30 Oct 2026)
- Web loads without a service worker (old builds stayed cached). Bio counts code points like the database; Bio and LinkedIn treat "no row saved" as an error. Explore segments stay on one line on phones.
- Migration `20261030210000_review_security_fixes.sql` (+ rollback, `22_review_security_fixes_test.sql`): hidden categories really blocked, no avatars list policy, avatar link tied to own folder. NOT applied.
- Checks: analyze clean, full suite, `run_beta_local.sh` and `run_fresh_chain.sh` pass. Browser walk on a stand-in backend at 360, 390, 768, 1440 px.

## Stage 8b: mandatory PIN, PIN on web (30 Oct 2026)
- PIN setup has no "Skip" on first sign in (Settings can still leave). PIN lock is on for web too (screen lock only, no biometrics). `WEB_LOCK_TEST` flag removed from Dart. Setup copy in Indonesian.
- Forgot PIN stays "Lupa PIN? Verifikasi ulang" (wipes the device, then the email code). Not built: "Masuk lagi" returning screen on web, idle lock on web, "Hapus PIN" removal rule.
- Checks: analyze clean, full suite passes. No migration.

## Kontak Ikafe replaces Nearby (30 Oct 2026)
- Home tile `tile-kontak-ikafe` opens `KontakIkafeScreen`: Hubungi (WhatsApp, Email) and Media sosial (Instagram, LinkedIn, Website). Admin > Kontak Ikafe adds, edits, hides and deletes rows. Nearby screens, city WhatsApp group screens and their tests are removed.
- Migration `20261030100000_ikafe_contacts.sql` (+ `rollback_ikafe_contacts.sql`, `20_ikafe_contacts_test.sql`). NOT applied; Farrel applies it. Seeds 5 EXAMPLE rows. Until it is applied the app shows built-in example contacts, labelled "Contoh data".
- Checks: analyze clean, full suite passes, `run_beta_local.sh` passes.

## Stage 8: login redesign (30 Oct 2026)
- Welcome copy, inline "Email tidak terdaftar" (no code sent), contact link on the email step, outlined "Hubungi tim admin" on the code step (`login-help`), stop icon, Indonesian suspended and error screens, `ContactAdminScreen` in Indonesian with `fromLogin` intro and mailto subject and body, Indonesian lock screen text.
- Not in this PR: forgot PIN code flow, mandatory PIN, web PIN and "Masuk lagi" (next PR). No migration: `login_email_known` already exists in `20261013120000_real_login.sql`.
- Checks: analyze clean, full suite and release gate pass.

## Intro seen flag in Supabase (19 Oct 2026)
- Migration `20261019120000_intro_seen.sql` (+ `rollback_intro_seen.sql`): `alumni_profiles.intro_seen_at`, `account_mark_intro_seen()`, `account_intro_seen()`. NOT applied to the live project; Farrel applies it.
- `IntroGate` asks the server; a device with the old local flag skips the intro and saves it. If Supabase cannot answer (offline, migration not applied) the local flag decides. Nobody is backfilled.
- Checks: analyze clean, full suite passes, `run_beta_local.sh` and `run_fresh_chain.sh` pass (new `19_intro_seen_test.sql`).


## Nearby city dropdown (19 Oct 2026)
- City chips on Nearby replaced by a searchable dropdown (`DropdownMenu`, key `nearby-city-field`). Entries keep counts: "Semua (N)", "Semarang (8)". Typing narrows the list.
- Filter behavior and the WhatsApp group card are unchanged. Client only, no migration.
- Tests updated (`city_whatsapp_group_test`, `chat_switch_test`, `layout_stress_test`). Analyze clean, full suite passes.

## UX pass (19 Oct 2026)
- A: Indonesian copy on Welcome, login, Home and the shared error button. B: Home has one "Cari alumni" button, tiles with a line of text, a requests card; no Businesses tile. C: profile shows "Permintaan terkirim" after a request. D: Directory count, City filter, empty-state clear button.
- E: other profiles show work before study, contact action pinned at the bottom. F: Jobs is a Market segment (Products, Businesses, Jobs). G: no change (lists already clear the button by 88 dp). H: Home card until city and role are set. I: no exit dialog on web.
- Still English: Directory/profile labels, Market lists, Settings, Help and the other screens. Needs a screen-by-screen pass and a look at real phone width.
## Nearby list and city WhatsApp group (19 Oct 2026)
- Nearby is now a list only: map removed (widgets, outline data, `flutter_map`/`latlong2`, `REAL_MAP` flag, tile hosts in the CSP). City chips filter the list.
- Picking a city shows "Gabung grup WhatsApp" (opens the invite link) or "Tambah link grup WhatsApp". Any verified member can add or change it.
- SQL `20261019110000_city_whatsapp_groups.sql`: closed table, two functions, link must be `https://chat.whatsapp.com/...`. Not applied to any project.
- Checks: analyze clean, full suite passes, `run_beta_local.sh` passes (new `18_city_whatsapp_groups_test.sql`).

## Feature intro (19 Oct 2026)
- New `FeatureIntroScreen`: 2 skippable pages explaining Marketplace (Market > Products) and Business (Market > Businesses). Copy in Indonesian, feature names in English.
- `IntroGate` wraps the app in `defaultHomeBuilder`; shows the intro once per person per device (flag in the lock store, `LockService.introSeen/markIntroSeen`). Web build shows it once per page load.
- Settings > "Pengenalan fitur" reopens it. Independent of the profile-setup PR. No SQL change.
- Checks: analyze clean, full suite passes (`test/feature_intro_test.dart` new).

## Stage 9: docs and PR
- Updated `PROJECT_NOTES.md` (new entry), `README.md`, `DEMO_SCRIPT.md`, `MARKETPLACE_CHECKLIST.md`, `docs/hub/CLICK_TEST_CHECKLIST.md`. Added section 11 "Known gaps for the closed beta" to `SECURITY_AUDIT.md`. The master plan was not touched.
- PR description written (migration order, secrets, admin SQL, "I must fill in", decisions, gaps, warning). PR marked ready for review. Not merged. Vercel not touched.
- Final checks: analyze clean, all tests pass, beta SQL checks pass (run at Stage 7).

## Stage 8B: layout stress tests
- New `test/layout_stress_test.dart`: about 25 screens (normal, empty, error states) at 320x568 text 1.0 and 360x640 text 1.6, Nearby map in dark mode, tap targets of at least 48 dp and tooltips on icon buttons. Uses Roboto from the Flutter SDK (the default test font is far too wide and gives false overflows).
- Result: no failures at those sizes. A stricter check at 320 wide with text 2.0 found two real problems, both fixed: the consent screen's bottom panel (Continue could be cut off) now scrolls, and the policy banner and language switch now scroll with the text; the status chip on My businesses can shrink.
- Not covered: InkWell tap areas, popup menus, SegmentedButton; real IBM Plex Sans (slightly wider than Roboto); real phones.
- Checks: analyze clean, 535 tests pass. No SQL change.

## Beta hardening (6 Oct 2026), after the build review
Everything test first. Dart: analyze clean, all tests pass (2 skipped, the release gate). SQL: `run_beta_local.sh` and the new `run_fresh_chain.sh` pass.
- Main Android manifest now has INTERNET (release builds could not reach the network).
- `verification_status` is set only by `verify_alumni_email()`; the app cannot write it (migration `20261005090000`).
- `email_log`, the chat tables and `notifications` are closed to the public key; notifications are read through three functions that return no `recipient_id`, `actor_id` or `event_key` (migration `20261005100000`). The simulated email screen is gone.
- The "Send feedback" action on error snackbars threw "context does not include a Navigator" and opened nothing. Fixed; the test now taps it.
- Release gate: the CI APK job fails while `lib/config/policy_config.dart` still says `[FILL IN]`.
- `supabase/checks/live_db_checks.sql`: read-only checks to run against the live project.
- A fresh database now builds from all 41 migrations (two old revokes were conditional-ised; the local stub got the realtime publication). CI has a `sql-checks` job and runs on pushes to main; Vercel uses the same Flutter version as CI.
- Seeds, tests and docs carry no real names or personal addresses. Git history still does.
- Directory and Market refetch when you enter the tab; blocking someone refreshes every tab.
- PIN lock: Profile > PIN lock sets, changes or removes the PIN (needs the current PIN).
- Apply "Done" no longer promises a status. Account deletion: database first, files after; `not_found` on retry counts as deleted.
- Web: `lang="en"`, semantics on at start-up.
- Closed test notice on Welcome and the consent screen.
- New docs: `BETA_RULES.md`, `AUTH_MIGRATION_PLAN.md`, `BETA_MESSAGE.md`, `OPEN_ITEMS.md`.
- Not done, on purpose: see `docs/OPEN_ITEMS.md`.

## Four fixes (16 Oct 2026)
- Business form: Instagram required (`@username` becomes an instagram.com link), website optional. Migration `20261016090000` makes `business_register` / `business_update` refuse a missing Instagram; not applied to any project. Old website-only rows are untouched.
- Admin: Businesses (search name, owner, link + category) and Feedback (search + status). Directory Industry: type to narrow or open the list. Web: viewport meta stops the focus zoom.
- Checks: analyze clean, 681 tests pass, `run_beta_local.sh` passes.

## Profile card redesign (16 Oct 2026)
- Academic and Employment are now two soft panels with an icon and title. Label sits above its value. Edit sits in the Employment header, at the panel edge. Larger avatar. Analyze clean, 681 tests pass.

## iPhone zoom guard (16 Oct 2026)
- The viewport meta alone did not stop an iPhone zooming into the business form and staying zoomed (Farrel's video). Added `web/viewport_guard.js` (blocks pinch, snaps back to 100% after a field loses focus or the page is zoomed) and `touch-action: manipulation`.
- Not reproduced here (no iPhone): the editing field is already 16px in a desktop Chromium run. Needs a real-iPhone check on the preview.

## Ikafe palette and logo (19 Oct 2026)
- Colors only: yellow `#FFC400`, black `#141414`, blue `#0073B1` (links) replace indigo and brass in `lib/theme.dart`. Filled buttons are yellow with black text; text links are blue; the lock screen is black.
- The Ikafe UNDIP logo (`assets/brand/`) sits on a white chip in the Home app bar, Welcome and lock screens. App title is "Lingkaran by Ikafe UNDIP". Layout unchanged.
- Tests: `test/brand_palette_test.dart` (AA contrast, theme mapping, logo placement). Analyze clean, 694 tests pass.
## Terms scroll gate (18 Oct 2026)
- Consent screen: the checkbox stays off until the policy is scrolled to the bottom, with a hint line. Short text that fits on screen unlocks at once. Stays unlocked after switching language. Policy text unchanged.
- Tests: `consent_scroll_test.dart`; `account_test.dart` scrolls first. Analyze clean, 686 tests pass.
## Reports search and filters (18 Oct 2026)
- Admin Reports: search (title, owner, note, reason) plus Type and Reason filters, on both Open and Hidden. Runs on the loaded list, no new load. Reason filter is hidden on the Hidden tab (those rows carry no reasons).
- Period filter (All time, Today, 7, 30 days) on Reports and Feedback. Removed the "new" tags: count badges on Admin Reports/Feedback and the Profile Admin row, the "N new of M" line, the highlighted border and status chip on new feedback. Reports no longer marks itself seen on open (data and SQL untouched). 690 tests pass.
- Admin Businesses: the status chips are now a Status dropdown next to the search; Category is type-to-filter (like Industry); new Posted filter (All time, Today, 7, 30, 90 days) by post date.
- Business form: photo helper now states the real limits (JPG/PNG/WebP, 2 MB, any size, cropped to a wide banner). Nothing in code or storage limits dimensions.

## Suspend user (18 Oct 2026)
- Reports: "Suspend user" on profile and contact-request reports (reason required), "Lift suspension" from the Hidden list. A suspended person cannot sign in (email match or email code), is gone from the Directory, and an already signed-in session is refused. Admins and yourself cannot be suspended. Their posts and businesses stay; hide those separately.
- Migration `20261018090000_suspend_user.sql` (rollback `rollback_suspend_user.sql`) is not applied to any project; it leaves the anon update policy alone if the real-login cutover dropped it. 704 tests pass, both SQL runners pass.
## Profile save fix (18 Oct 2026)
- Cause: DB trigger `alumni_profiles_restrict_update` still locked `city`; the editor sends city, so any city change failed. Not the Instagram migration (it only touches business functions).
- Migration `20261018100000_profile_city_editable.sql` (not applied to any project) + rollback + SQL test 16. App sends city only when changed and names the locked-field error.
- Checks: `run_beta_local.sh` and `run_fresh_chain.sh` pass. Flutter not installed in this session, so analyze and Dart tests run in CI only.
## Admin announcements (18 Oct 2026)
- Admin > Announcements: past posts with search and a Period filter (same `period_filter.dart` and components as Reports), plus a "New announcement" form (title 120, message 2000).
- Admin-only in the database: no write policy on `announcements`; posting goes through `admin_announcement_create`, which checks `app_admins`. Migration `20261018110000_admin_announcements.sql` is not applied anywhere. No Status filter: announcements have no status. No audience targeting.
## First-login profile step (18 Oct 2026)
- After the first consent only (policy_version was null), an optional screen offers the existing employment editor and Default contact; Lewati skips. No migration, no new fields, NIM not shown.
- Flutter not installed here: analyze and tests not run; CI must confirm.
## Contact request limits (19 Oct 2026)
- Already there: 5 per day, one open per person, 30 day wait after a rejection. Added: max 10 open requests at a time (`too_many_open`) and no new request to someone who already accepted you (`already_shared`), with plain messages.
- Migration `20261019100000` only replaces the insert guard; not applied to any project. Rollback script and SQL test `16` included.
## Photo ratio helper (19 Oct 2026)
- Business form photo helper now says best size is 2:1 (1200 x 600 px), edges cropped, keep the main part in the middle. Text only; the app still accepts any size up to 2 MB. Stacked on the admin filters branch. Analyze clean, 693 tests pass.
## Members default year (19 Oct 2026)
- Members screen now opens with the Year filter set to the user's own graduation year, every time it opens. User can pick "All" or another year. No year in profile, or nobody else shares it: shows all years.
- Client only (`directory_screen.dart`), no migration. Test `test/directory_default_year_test.dart`. Full suite passes, analyze clean.
## Hide NIM (18 Oct 2026)
- Other members no longer get NIM. Migration `20261018120000_hide_nim.sql` revokes the `nim` column from anon/authenticated; `profile_nim(viewer, profile)` returns it to the owner and admins only. Rollback: `supabase/rollback_hide_nim.sql`. Not applied to any project.
- App: every `alumni_profiles` read names its columns (`lib/data/profile_columns.dart`); a new column needs a grant and a line there. Profile card shows NIM only when `profile_nim` answers. Stale-id retry uses email, not NIM.
- Deploy migration and app together. Local SQL checks pass; Flutter tests not run here (no Flutter in this container), CI runs them.

- Stage: Home greeting pinned above the scroll area (widget test added; Flutter not available in cloud, CI runs it).
## Neutral surfaces, Market and Reports layout (19 Oct 2026)
- Theme: cream `paper` is now neutral grey `F7F7F8`, cards white with a hairline, no blue-tinted containers. Yellow/black/blue unchanged.
- Market Products: Sort is one icon beside search; notice is a quiet line; more spacing. Admin Reports: Hidden tab removed, list moved behind an app bar icon; every card has the main action on top, full width.
- Tests updated. Analyze clean, 747 tests pass.
## Stage 0: web and phone base (30 Oct 2026)
- New `lib/platform/` (`breakpoints.dart`: phone <600, tablet 600-1023, desktop 1024+, max content 720/960; `platform_caps.dart`: camera, biometrics, push, file picker) and `lib/widgets/responsive_page.dart`. No screen uses them yet.
- Tests in `test/platform/` at widths 390, 768, 1280. CI gets a `build-web` job. No colors, no migration. `kIsWeb` in the lock code is left for the web PIN stage.
- Full suite passes, analyze clean.
## Redesign stage 1: theme foundation (30 Oct 2026)
- Font is Plus Jakarta Sans (5 weights bundled, hashes from `google_fonts`); Fraunces and IBM Plex removed. Headlines w700.
- Nav bar (yellow pill indicator, 12 sp labels, hairline top), pill buttons, black pill style `AppTheme.blackPillButton`, cards, `danger` badge, sharper logo PNG decoded at drawn size.
- No migration. Tests in `fonts_bundled_test` and `brand_palette_test`. Analyze clean, 775 tests pass.
## Redesign Stage 3: Home bottom half (30 Oct 2026)
- Home: yellow business card with black pill button; Marketplace row first (up to 10 horizontal product cards, 3:2 photo, category and city on separate lines), then Jobs (3 rows with initials square). Header "Lihat semua" links only; no arrow card (Edit 8).
- New `ImageSizeHint` (3:2, 1200 x 800, 2 MB) used in the product form. Photo placeholder is soft yellow. `kHomeListingLimit = 10`.
- No migration, no new queries. Tests: `test/home_stage3_test.dart`. Other listing photos (Market grid, detail, My listings, admin) already use 3:2.
## Redesign Stage 7: profile photo (30 Oct 2026)
- Migration `20261030170000_profile_avatar.sql` (not applied): `avatar_url`, `avatars` bucket, `profile_set_avatar`, column grant, avatar listed in `account_files`, trigger clears the link on deletion. Rollback `supabase/rollback_profile_avatar.sql`; SQL test `20_profile_avatar_test.sql`.
- App: `Avatar` widget (Members, Nearby, profile card), `ProfilePhotoScreen`, `ImageSizeHint(profile)`, photo row in first login. Links come from a separate query, so the app works before the migration.
- Not done: Home header, Requests, Notifications, messages list and marketplace seller row still show initials. Tests: `test/profile_photo_test.dart`. Full suite and analyze pass.
## Stage 2: Home top half (30 Oct 2026)
- White header with the IKAFE logo only (28 px, no chip), greeting second line (jurusan + angkatan), black hero card with yellow corner shape and "Lihat detail", dots + "Lihat semua pengumuman" on one row, 2 x 2 tiles (titles only, hints in semantics), white hairline cards. Welcome screen uses the Lingkaran mark.
- Built on the PR 49 branch (Kontak Ikafe tile); rebase after PRs 48 and 49 merge. No migration. Full suite passes, analyze clean.

## Stage 5: Home order (30 Oct 2026)
- Admin > Home order: pin products and jobs, move up/down, Lepas; Pin greys out when Home is full (10 produk, 3 lowongan). Home shows pinned first (by rank), then newest; hidden, rejected, sold or blocked pins are skipped.
- Migration `20261030150000_home_order.sql` (rollback `supabase/rollback_home_order.sql`, SQL test 20): `home_rank` on both tables, member write guard, `admin_set_home_order` (one atomic call), `admin_home_order_list`. Not applied to any project.
- Not in this stage: review-list filters (H5) and the Urutan field on edit screens.

## Stage 6: Explore tab (30 Oct 2026)
- Tab is Explore, segment Marketplace. Categories load from a `categories` table (fallback: built-in 5) and use the searchable picker in filters and forms. One 3:2 `AppPhoto`, `ImageSizeHint` under every Choose photo, optional job photo, 3-page tour.
- Migrations not applied: `20261030160000_categories.sql`, `20261030160100_job_photo.sql` (rollbacks in `supabase/`). Old 2:1 business photos now crop a little top and bottom.
- Analyze clean, 783 tests pass, release gate and both SQL scripts pass.
## Stage 4: other tabs and Bio/LinkedIn (30 Oct 2026)
- Theme: white hairline cards (radius 16, no shadow) and black/white filter chips from `theme.dart`; Upcoming cards use yellow-soft icon squares. Requests, report sheet and block dialog now Indonesian; contact field is "Kontak atau nama Online Shop yang akan dibagikan".
- New Bio (200) and LinkedIn screens, shown on profile and a LinkedIn button on Members rows. Migration `20261030140000_profile_bio_linkedin.sql` (rollback and SQL test 20 included), not applied.
- Not done: Stage 3 shared Market card and Job row (do not exist yet), Bio/LinkedIn on the first-login form, admin hide-bio.
## Stage 10: Profil, Pengaturan, Akun (30 Oct 2026)
- Profile: one "Akun" group (Pengaturan, Bantuan, Kebijakan Privasi dan Ketentuan). Settings, PIN, blocked users, delete account and default contact in Indonesian. "Pengenalan fitur" stays in Pengaturan.
- Admin "Hapus bio" on a reported profile clears only the bio. Migration `20261030200000_admin_clear_bio.sql` (rollback `rollback_admin_clear_bio.sql`) is not applied anywhere; apply it after Stage 4's `20261030140000_profile_bio_linkedin.sql`.
- Bio and LinkedIn themselves come from Stage 4; nothing duplicated here.
- Left for others: Bantuan/feedback rewrite and Tentang aplikasi (G6, G7); points and own-email change are decisions for Farrel.

## Text wrap fixes (web, 360px)
- "Lihat semua pengumuman" no longer wraps (banner trailing slot is Flexible, text one line).
- Explore segments: icons removed, labels one line (shrink if needed). Tests in stage7_test.
## Indonesian wording gaps (1 Nov 2026)
- Consent screen: "Syarat dan Ketentuan Aplikasi", "Saya Setuju". Home: "Dukung Usaha Alumni", "Memiliki usaha?". Marketplace notice now the plan's responsibility text (3 lines, tap for full); "Tambah produk", "Ubah produk", "Produk saya".
- No migration. Still English: Jobs/Apply, Bantuan, most admin screens. Notice wording needs a legal check against the Terms.
## Four UI fixes (2 Nov 2026)
- Marketplace notice: Tutup closes the dialog and hides the card until app restart. Members: LinkedIn logo button. Directory opens on own year only the first time on a device (flag in secure storage).
- Home: "Cari alumni" tile now yellow with blue icon, so all four tiles differ. No migration.
## LinkedIn confirmation (2 Nov 2026)
- Member LinkedIn button asks "Buka LinkedIn member ini?" (Batal / Buka) before opening the link. No migration.
## City edit (3 Nov 2026)
- Own profile has a "Kota" panel with its own Ubah (same pattern as Bio/LinkedIn); city removed from Edit Employment Info. Saves only `city`.
- DB: 20261018100000 already lets members edit city; no new migration. Live DB must have it applied (check with Farrel).
## Marketplace notice stays closed (3 Nov 2026)
- Tutup is now saved on the device (secure storage key `marketplace_notice_dismissed`), read at app start. Survives restart, login, logout and Switch account. Not per user and not synced, so a second device shows it once. No migration.
## OTP request limits (3 Nov 2026)
- Code login screen: email service rate limit shows "Terlalu banyak permintaan kode" (60 s resend wait); 5 wrong codes in a row need a new code. Tests in real_login_test.
- Migration `20261103120000_apply_real_login` re-applies the never-run real login SQL (dormant, require_login stays off). It skips current_profile_id and claim_alumni_profile so the suspend versions stay. Fresh chain OK.
- Still needed: REAL_LOGIN=true on the build, then cutover_real_login.sql by hand.
## Image cache (3 Nov 2026)
- Avatars, AppPhoto and ListingImage use `cached_network_image`: photos stay on the device, so less mobile data and Supabase egress. Same sizes, initials/placeholder on error, labels kept. No data caching, no service worker, no migration.
- Tests: `image_cache_test.dart`; label checks in stage6_test and profile_photo_test updated.
## Delete own content (5 Nov 2026)
- Owner can delete own business (with its products), own job post (with applications), admin can delete announcements. Confirm dialog first (`confirmDelete`).
- Migration `20261105100000_delete_own_content` adds `business_delete`, `job_post_delete`, `admin_announcement_delete` (assert_caller + owner/admin check). Rollback: `supabase/rollback_delete_own_content.sql`.
- Tests: `delete_own_content_test.dart`. Fresh chain OK. Photos in storage are not removed yet (later stage).
## Contact request fix and cancel (5 Nov 2026)
- "Cannot send a request right now" came from two cases, a rejection in the last 30 days or a block. Cooldown now says so in plain words; block stays vague. Contact errors are Indonesian.
- Sender can cancel a pending request (new status `cancelled`, still counts for 5 per day). Applicant can withdraw a job application. Migration `20261105110000_contact_request_cancel`, rollback file included.
## Admin: no band, red tags, undo (5 Nov 2026)
- Approve business is one tap (owner's band is used). Red tags on Admin and on Businesses, Reports, Feedback, Marketplace review (`admin_pending_counts`).
- Every admin action shows "Urungkan" inside the bottom notification for 8 seconds. Migration `20261105120000_admin_undo_and_counts`, rollback file included. Beta runner now also applies 202611* migrations.
## Product price/city and photo adjuster (5 Nov 2026)
- Product price can be empty with "Harga bisa nego"; city is optional ("Kota (opsional)"). Migration `20261105130000_product_optional_price_city` (new 11-arg create/update), rollback file included.
- Photo adjuster (move and zoom, saved as square-ready PNG) after picking a photo for products, businesses, jobs and profile. Tests: `product_price_city_test.dart`, `photo_adjust_test.dart`.
## Admin approval summary, reassurance, job take-down (5 Nov 2026)
- Admin home shows one red banner ("Menunggu kamu: N bisnis perlu disetujui, ...") plus the existing red counts. New Admin "Jobs" list: find any job, take it down with a reason (poster is notified by the existing trigger) or show it again, with Urungkan. Migration `20261105140000_admin_jobs_list`, rollback included.
- Owners see "Menunggu persetujuan" and a "request received, being processed" note on pending businesses and products; the submit message says the same. Jobs stay instant. Notification texts still English (stage 8).
## Reports tab, Kontak tab, announcements order (5 Nov 2026)
- Marketplace review > Reports: per product shows seller, each reporter with reason and note; Abaikan laporan (kept, can reopen), Sembunyikan produk with reason (owner notified), all with Urungkan. Migration `20261105150000_marketplace_reports_tab`.
- Requests has a third tab "Kontak" listing every contact I was given. Home order can pin announcements (Home shows pinned first). Migration `20261105160000_home_order_announcements`. Both with rollback files.
## Private applications, close/edit job, clear notifications (5 Nov 2026)
- Job applications (name, email, phone) were readable by anyone; now only the poster reads them (functions `job_applicants_list`, `job_applicant_counts`, `job_application_exists`; direct table read closed). Migration `20261105170000_job_applications_private`.
- Own job: edit text and close/reopen (closed hidden from Jobs and Home). Migration `20261105180000_job_close_edit`. Notifications: delete one (swipe) or all. Migration `20261105190000_notifications_clear`. Rollback files for all.
- Not done yet from the audit list: storage cleanup, posting limits for jobs/listings/feedback, admin action log, pull-to-refresh sweep, delete-account end-to-end check.
## Language setting (5 Nov 2026)
- Settings > Bahasa: Bahasa Indonesia (default) or English, saved on the device, applies at once. `tr(text)` swaps a text using `strings_id.dart` (English to Indonesian) and `strings_en.dart` (Indonesian to English); a text with no entry stays as written. Tests show text as written (`passthrough`).
- Done so far: Settings, Requests, all error messages (contact, business, marketplace, report, admin, generic). Most screen labels still need `tr()` (next batches). Notification texts come from the database and are still English.
## Storage cleanup, job limit, admin log (5 Nov 2026)
- Deleting a business, product, job or application queues its photo/CV in `storage_cleanup_queue` (trigger, any delete path). Files are still removed by hand from the dashboard. Migration `20261105200000_storage_cleanup_triggers`.
- Jobs: max 5 posts per day and 20 open ones per person (`20261105210000_job_posting_limit`). Feedback already had a 10 per day limit; product posting is limited per business.
- Admin "Riwayat" screen lists the last 200 admin actions (`20261105220000_admin_action_log`). Rollback files for all three.
## Translation batch 1 and database notification texts (5 Nov 2026)
- Admin, Marketplace, business, jobs and profile screens now go through `tr()`. Notification times ("Baru saja", "menit lalu") follow the language.
- Database notification texts are Indonesian (`20261105230000_notifications_indonesian`, rollback file restores English). Owners now get "Permintaan diterima" when a business is sent for review (type `business_received`). Old notifications keep their old text.
## Code review fixes on PR 77 (5 Nov 2026)
- Real-login guard (`assert_caller`) kept in the contact lists and product create/update functions; owner checks use `is distinct from`; a closed job takes no applications (`job_closed`). Edited inside the unmerged migrations, rollback updated.
- Left as is, on purpose: URL-encoded photo paths in the cleanup queue, undo to pending sends an admin notice, daily job limit counts only live rows, owner can delete a suspended business.
## Leftovers: refresh, delete-account, posting limit (5 Nov 2026)
- Pull-to-refresh on Jobs, Alumni, Marketplace, Business, Notifications, My jobs/businesses/products and admin Jobs.
- Daily job limit now counts a post log (`job_post_log`), so delete and repost no longer bypasses it. Edited in the unmerged migration `20261105210000`. Delete-account SQL test covers closed jobs, cancelled requests and admin log.
## Test cleanup (5 Nov 2026)
- Removed 21 tests (one whole file) that only checked static copy, constants, file existence, or removed features. 874 became 853; the suite passes, analyze is clean.
- Kept all security, SQL, login/PIN/OTP, contact request, approval and delete-account tests.
## Language sweep and announcement edit (5 Nov 2026)
- Settings, Help and about 300 more texts (about 250 plain, 50 with values via `trf`) now follow the language. Enum labels (bands, statuses, report reasons) and filter options translate too. Guard test `language_sweep_test` fails when a screen text skips `tr()` or has no map entry.
- Admins can edit an announcement (title and message, with undo). Migration `20261105240000_announcement_edit` + rollback file. Not translated on purpose: business categories and other text that comes from the database, legal documents, feature names.
## Photo adjuster, admin wording, safe area (5 Nov 2026)
- Photo adjuster zooms out to 0.2x with free move; the empty part is white and is saved white.
- Admin Jobs action reads "Tangguhkan" / "Suspend" (dialog, notice, undo). Poster notice for a suspended job says "ditangguhkan" (migration `20261105250000_job_suspended_notice` + rollback).
- 21 list screens wrapped in `SafeArea(top: false)` so the last item and buttons clear the phone's home and back bar. Admin home cards have more spacing.
## Photo editor rewrite (6 Nov 2026)
- Fixed frame with the photo moving under it: drag, pinch, scroll wheel, double tap to zoom or reset. Photo always covers the frame (no white edges, no pre-crop that cut photos off). Old 0.2x zoom-out removed.
- Output is a resized JPEG (1200 px wide, 800 px for profile pictures), shrunk until under 2 MB. Gallery photos up to 25 MB are now accepted (before, anything over 2 MB was rejected before the editor opened).
- Batal and Simpan are buttons at the bottom, above the phone bar. New dependency `image`. No migration.
## Business list like Marketplace (6 Nov 2026)
- Business list cards copy the Marketplace card: 104 px square photo on the left, name, category and owner, description. Business detail photo is the profile size (radius 32 circle). Business form, my businesses and admin cards are unchanged. Tests: `business_directory_test`, `evaluasi_fixes_test`.
## Optional NIB with blue tick (10 Nov 2026)
- Business form has an optional NIB (13 digits). Owners of approved businesses can add or change it from My businesses. Admin sees the NIB on the business card and taps "Tandai NIB terverifikasi"; only then the blue tick shows in the list, detail and My businesses. Changing the number removes the tick. Other alumni never see the number.
- Migration `20261110140000_business_nib` + rollback file + SQL test `23_business_nib_test`. Tests: `business_nib_test`.
## Ikafe meeting changes (16 Nov 2026)
- Sponsor carousel capped at 10 slides (app + `home_sponsors()` limit, migration `20261116100000_sponsor_cap_10` + rollback). New "Creative Industry" in the industry list. Business form asks "Apakah usaha anda memiliki NIB?" (Ya/Belum), field only after Ya; blue tick also on the Home owner card.
- "Belum punya akun? Hubungi IKAFE" has a button to the form in `kAlumniFormUrl` (placeholder: no button, release gate fails until filled) with the new text. Web remembers the person in browser storage so email code is only asked on first use (PIN after).
## Web stage 1: login and start screens (16 Nov 2026)
- Welcome, PIN lock, PIN setup and the new returning screen sit in one centred card from 600 px up (`AuthFrame`). Phone layout unchanged.
- Web only (`AppEntry.web`): signed in with no PIN opens the app without a new email code; an expired sign in shows "Selamat datang kembali" (`ReturningScreen`, first name only in browser storage) instead of the first-time Welcome. Phones keep their flow.
- Web page: HTML start screen until Flutter draws (`splash.js`), `main.dart.js` preload, start-up reads run side by side, zoom guard limited to iPhone and iPad, portrait lock removed from the manifest. No migration. Tests: `web_stage1_login_test`.
## Web login journey: email code once per browser (16 Nov 2026)
- Web: "Keluar" in Profile locks instead of signing out when a PIN and a sign in exist (`leaveApp`), so coming back needs the PIN, not a new email code. Full sign out is "Bukan kamu? Ganti akun" on the PIN screen, which now also ends the Supabase sign in.
- Web: a signed in person with no PIN must make one before entering. Phones unchanged. No migration. Tests: `web_stage1_login_test`.
## Admin edit member profile (16 Nov 2026)
- Admin > "Ubah profil anggota": search (name, company, email) and filters (major, year, industry, city) like the Directory, then edit jabatan, perusahaan, industri, kota, bio, LinkedIn. NIM, email, name, status are not shown and the database refuses them (`protected_field`).
- Migration `20261116120000_admin_edit_profile` (`admin_update_profile`, `admin_members_search`, edits go to the admin log as field names) + rollback + SQL test `25_admin_edit_profile_test`. Tests: `admin_members_test`. Photo not covered.
## UI/UX review fixes, all 20 (17 Nov 2026)
- Login: PIN screen asks before "Lupa PIN" and "Ganti akun"; web Profile has "Kunci" and a real "Keluar dari browser ini" (`leaveBrowser`); PIN pad takes keyboard digits; notices and PIN texts are Indonesian through `tr`; forced PIN setup has "Ganti akun"; suspended member gets own contact text.
- Admin: Riwayat shows "Oleh" and "Anggota" with saved name and email (migration `20261117100000_admin_log_target` + rollback + SQL test 31); member edit stays open after jurusan or suspend, warns on leave, shows email and jurusan; filters scroll away; Hapus moved into "..." menus; product delete in the review queue.
- Business form confirms before removing a NIB. Web Back walks through visited tabs. Wording sweep (Ikafe, Members, "Ganti akun", Welcome beta lines). Tests: `ui_review_fixes_test`.
## Admin: delete any product, full form link (17 Nov 2026)
- Marketplace admin has a third tab "Products": every live product with search (title, seller, category, city) and a "..." menu to delete for good (reason + HAPUS). Uses `admin_listing_delete`, no migration. Tests: `admin_delete_posts_test`.
- `kAlumniFormUrl` is now the full Google Form address (was the tinyurl).
## Admin: edit name and email, Back flow, grouped admin home (17 Nov 2026)
- Admin can change a member's name and email (migration `20261117110000_admin_edit_name_email` + rollback + SQL test 32). A real email change detaches the old sign in, so the member signs in once with the new email. An admin cannot change their own email. Riwayat keeps "old -> new".
- Back: after sign in, Home is the only screen (Welcome was left underneath, so "Exit" landed on Welcome); Android back callback enabled in the manifest. Admin home grouped: "Perlu ditinjau", "Anggota dan admin", "Konten dan tampilan". Tests: `admin_members_test`, `ui_review_fixes_test`.
## Central Back rule (17 Nov 2026)
- One rule for Back: every screen uses `AppRoute` (`lib/nav/back_guard.dart`), which tells Android the app handles Back when the screen is the first route, so no screen exits on the first press. Back pops sheet, screen, previous tab, Home; only the first screen exits, on a second press within 2 seconds after "Tekan sekali lagi untuk keluar". Browser Back never leaves the app. Lock overlay blocks Back to the hidden screens. The old "Exit the app?" dialog is gone.
- Tests: `back_guard_test` (source rules, first Back on 8 first screens, web, pushed screens, lock overlay), `home_shell_test`. No migration.
## Migration Action for the new database (25 Nov 2026)
- `supabase-deploy.yml` now has two jobs: `deploy` (old project, secret `SUPABASE_DB_URL`) and `deploy-new` (new project `hotbjigrocdofykrlsef`, secret `SUPABASE_DB_URL_NEW`). They run apart, so one failing does not stop the other.
- `supabase/deploy/repair_history_new.sh` swaps the 8 `demo_m*` history rows for the 95 file versions up to 20261125100000; later files are pushed normally. Check: `supabase/tests/check_new_db_baseline.sh`.
- Do NOT merge before the secret `SUPABASE_DB_URL_NEW` exists (the job would fail on every main push).


## 2026-11-25 Test sheet fixes
A02 carousel drag with mouse, C25 sponsor cap dialog at 10 active, B18 edit required documents, A19 zoom slider in photo adjuster, A09 sender sees Dibatalkan. Migration 20261125100000 (rollback file added). A12 waits for wording.

## 2026-11-25 Explore note (A12)
Closable note under the Explore segments (Marketplace and Businesses): deals are direct between alumni, Lingkaran handles no payment or delivery. Closed for the app session only. No migration.

## 2026-11-25 Sheet leftovers
U14: PIN pad takes the keyboard back on click. C16: Home refetches after 20 s away (was 2 min). C06 is by design (products of an approved business are approved at creation). C29 and C30 not reproduced. No migration.

## 2026-11-26 UI test fixes (C30, member list)
C30 reproduced: admin delete of a member failed with 403 not_signed_in because account_files() checks the caller. Delete core now uses internal account_files_core(); migration 20261126100000 (rollback file, SQL test 34). Members list reads all pages (was cut at 500 of 1.9k).

## 2026-11-26 UI text fixes
Profile field labels and Admin Reports texts now go through tr() (Indonesian copy added). "Lihat semua pengumuman" shrinks to fit instead of ending in "...". Marketplace note keeps its 3-line cap (a longer note overflows at 320 px). No migration.

## 2026-11-26 Typing lag in member search
Member list (1.9k) and Admin Anggota followed every key press, so typing lagged. The list now follows the search box 250 ms after the last key (kSearchDelay); the box itself, the filters and their option lists no longer redraw per key. Browser test, 15 keys: slow frames 14 down to 1. No migration.
## 2026-11-26 Edit business with admin approval
Owner of an approved business sends a change request (name, description, category, links, personal, NIB, photo). Old version stays live until an admin approves in Admin > Perubahan bisnis (old vs new, reject needs a reason); owner can cancel, gets notices. Changed NIB loses its blue tick. Migration 20261126130000 (rollback file, SQL test 35).
## 2026-11-26 Lamaran saya + job status
Profile menu "Lamaran saya": my applied jobs with date and Masih dibuka / Ditutup / Tidak tersedia (admin hidden); deleted jobs drop out with their applications. Jobs list: Dibuka/Ditutup mark on cards and detail, Status filter (default Dibuka), no Apply on closed jobs. Closed = closed_at only (no expiry date). Migration 20261126120000 (rollback file).

## 2026-11-26 Job info save + link fields
- Home card "Lengkapi profil" now asks for city after job info (card stayed, looked unsaved); saved row merged so photo is kept.
- Link fields (LinkedIn, business website, product, admin, sponsor, Ikafe) use text keyboard on web; LinkedIn lost maxLength: Android web repeated characters.

## 2026-11-26 Kontak Ikafe YouTube + admin demo data
New "youtube" contact kind (app, admin picker, migration 20261126110000, rollback file). Demo DB: Kontak Ikafe = alumni@ikafeundip.com, @ikafeundip, YouTube @IkafeTV (examples removed). [DUMMY] reports, masukan, pending/rejected businesses and products, contact requests added; SQL + rollback in project demo-data folder.

## 2026-11-26 Sponsor view counting
DB side checked on the demo project: counts and the 10 cap work (home_sponsors only sees live rows). App over-counted: a slide counted when it auto-slid off screen, below the fold or on another tab. Now a view counts only when the carousel is in view and on top. No migration.

## 2026-11-26 Wrong remembered profile
- Browser remembered "[DUMMY] Admin Demo" while signed in as Farrel: every profile save hit a row the sign in cannot edit (200, no rows, "Tautan belum tersimpan"). AppEntry now checks the sign in's own profile on unlock and switches to it.

## 2026-11-26 Bug hunt: length limits and English wording
Found on the live site with a test login. Text boxes had no limit, so a 260 character job title only said "Gagal memasang"; now plain text boxes stop at the database limit (link and email boxes check on save, because limits there made Android repeat characters). English left on Indonesian screens fixed (Laporan buttons, business form and cards, Pasang lowongan, Lamar, sort, status). Admin count badge no longer covers the arrow; business status chip shows in full. No migration.

## 2026-11-26 Admin member list reads all members
Bug hunt: admin_members_list stopped at 1000 rows, so with 1885 members the ones after about M could not be found, edited or suspended in the app. Migration 20261126140000 adds p_offset (500 per call); the app asks again until a page is short. Rollback file included.

## 2026-11-26 Faster tab switching
- Measured on the live site (signed in, phone width, CPU slowed 4x): each tab tap spent about 350 ms rebuilding the tabs that stayed hidden. HomeShell now keeps each tab's widget until its refresh, so hidden tabs are not rebuilt.
- A tab that refreshes after 20 s showed a blank spinner for 2 to 4 s. Members, Marketplace, Businesses and Jobs now show the last list at once and refetch behind it (in-memory StaleCache, emptied on sign out and on block). Explore builds a segment only when opened. Members pages and photo list, the business list calls and the admin red-tag counts are asked together. No migration.

## 2026-11-26 Smoother typing in search boxes
- Measured (CPU slowed 4x): Explore, Jobs, Businesses and 7 admin lists redrew the whole screen (filters, list, photos) on every key and every caret move. They now follow the box through SearchDebounce (250 ms pause, instant on clear), the same way Members already did. Explore typing main-thread work dropped from 2.66 s to 1.89 s for 12 keys. No migration.

## 2026-11-26 Instant press feedback
- New PressFeedback widget (lib/widgets/press_feedback.dart): shrinks 3% in 80 ms the moment a finger or mouse goes down, returns in 140 ms, lets go when the finger starts to scroll, and does nothing when reduce motion is on. Flutter only shows the ink ripple after about 100 ms inside lists (it waits to see if it is a scroll), so taps felt late.
- Used on the bottom tabs (icon shrinks, pop-up name tooltip removed), the desktop side nav, Home tiles and cards, and the Explore, Jobs and Businesses cards. No tab fade: it adds delay and an extra paint layer. No migration.

## 2026-11-26 Screen-reader tree off by default (temporary)
- Farrel: "Disable it for now". Measured with the CPU slowed 4x, the always-on accessibility tree used 44% of main-thread time while scrolling Members, 43% on Home idle, 35% on the first Explore visit. Now `kAlwaysOnSemantics` (lib/config/feature_flags.dart) is false. Flutter's hidden "Enable accessibility" button still turns the tree on for a screen reader (or Tab to it, then Enter).
- Back on with `--dart-define=ALWAYS_ON_SEMANTICS=true` or the Vercel variable ALWAYS_ON_SEMANTICS=true. TEMPORARY: legal accessibility risk, re-check with the audit (docs/LEGAL_AUDIT.md) before launch. No migration.


## 2026-11-27 Sponsors on landing, lock screen and Home top (PREVIEW, not merged)
- New `SponsorSlot` (lib/widgets/sponsor_slot.dart): the sponsor carousel for signed-out screens. Welcome and PIN lock pin it to the bottom on phones and put it at the bottom of the centred card on tablet and desktop. Home keeps its old place under the tiles (Farrel, 27 Nov). On the start screens the sponsor is seamless (no border, bar or background, picture shown whole, small and low). Lock screen uses the normal page colour. Welcome lost the "uji coba" box.
- No migration: `home_sponsors()` and `sponsor_event()` were already open to signed-out visitors. Same rules: view counted once while visible, tap only after "Buka", cap 10, anonymous counts. Nothing shows when there is no sponsor or the load fails. Welcome spacing tightened so "Mulai" stays on screen above the card. Screenshots: /mnt/project-files/previews/sponsors-2026-11-27/.

## 2026-11-27 Sponsor carousel slides again after a touch
- Farrel: the carousel must move again 5 s after being selected or touched. It only restarted on the finger-up event, so a lost up event (dialog, new tab) stopped it for good. Now every touch event restarts a 5 s wait, then it slides again. Counting logic untouched. No migration.

## 2026-11-27 Photo crop dimming and lock screen PIN position
- Farrel: crop screen was dark only above, bright under the hint, slider and buttons. The dim layer stopped at the edge of the photo area; it now reaches past the whole screen, so only the circle is bright. Test reads real pixels.
- Lock screen on phones: header floats in the free space, PIN pad and both links sit right above the sponsor card. Under 760 px tall: no avatar, smaller keys, so it fits without scrolling from 700 px. No migration.

## 2026-11-28 Beta release prep (prod only)
- Removed "closed test / use test data / no real CV" notes (consent screen, About, policy banner, docs). Added a light beta note ("masih versi beta, kirim masukan").
- Privacy text (ID and EN) fixed: CVs are private, real email-code login, honest remaining limit. Policy version 2026-11-28 (users accept again).
- Welcome line now "Beta. Bukan layanan resmi Universitas Diponegoro." No data or migration changes. `old-database` untouched.

## 2026-11-30 Job type with Magang
- Jobs had no type. Added optional job type (Penuh waktu, Paruh waktu, Kontrak, Magang) on post form, edit form, Job Board filter "Tipe", and labels on card, detail and Home. Migration 20261130100000_job_type (rollback: supabase/rollback_job_type.sql). Old posts stay empty.
- 2026-11-30: Gemilang logo white background (web/sponsors/gemilang-umroh-white.jpg, migration 20261130110000, on dev first).
- Job type now also shows as a chip on job cards and detail (my postings and applications list it in the subtitle).
