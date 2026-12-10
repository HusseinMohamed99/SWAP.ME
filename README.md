# بدّلها | Baddilha

Baddilha is a product-swapping app: publish an ad for an item you own,
choose its category and product type, say what you want to swap it for,
and browse other users' ads by category.

Original demo video: https://user-images.githubusercontent.com/84459939/219055225-677f69ff-1a62-498c-88c3-73f71c49339c.mp4

## Status

Phase 2 (identity) applied the approved «بدّلها» identity: navy/blue/
violet palette tokens in light and dark, the 3D hands logo (the only
3D artwork, also the app icon/splash), flat custom creative icons
under `assets/icons/` (chunky rounded strokes with a violet swap
dot, never standard library icons), localized display name
(بدّلها), and the preview design across splash,
onboarding, auth, home, ads, ad details, add ad, my ads, profile
and notifications.

This is a 2023 project being revived in phases. Phase 1 (foundation)
modernized the toolchain and fixed crash-level bugs without changing
the app's identity or adding features:

- Dart `>=3.5.0 <4.0.0`, Flutter `>=3.24.0`, updated dependencies
  (Firebase, flutter_bloc, google_fonts, flutter_svg, carousel_slider,
  image_picker, cached_network_image, plus shimmer for image loading).
  The unused `bot_toast` package was removed, and `animated_splash_screen`
  was dropped in favour of a small in-house splash animation (it was
  only used through a transitive `page_transition` import).
- Arabic + English localization (`lib/core/localization/app_ar.arb`,
  `app_en.arb`, 393 keys each at 2.1.0) wired through every screen, with a
  language + theme toggle in the profile tab (Phase 2 identity).
- Removed hardcoded Firestore document IDs that the home screen
  depended on, and null-force-unwraps that crashed when data had not
  loaded yet. Empty states are shown instead.
- Fixed the add-ad form saving category and product swapped, and the
  swap-target choices (category/product wanted in return) are now
  saved on the ad as `swapCategoryName` / `swapProductName`.
- Network images go through `AppNetworkImage`
  (`lib/core/widgets/images/app_network_image.dart`): cached, shimmer
  placeholder, honest error icon instead of a broken image.
- Real unit tests for the models and date helper replace the default
  counter widget test.
- Fastlane lanes (`check`, `build`, `beta`, `release`) with no secrets;
  store upload is intentionally not configured yet.
- Code is organized as `lib/core` plus `lib/features` (auth,
  catalog, ads, shell, profile, notifications, onboarding, splash),
  each feature with `presentation/views` (`*_view`),
  `presentation/controller` (Cubits; state management is unchanged)
  and `data/model` where it owns models. No barrel files.
- The core follows the owner's HayahBook core style, scaled down:
  semantic theme tokens (`AppColors`/`AppTextStyles` theme
  extensions read via `context.colors`/`context.textStyles`, raw
  colors only in `ColorManager`, one `_build` in `ThemingManager`
  for light/dark), `AppButton` enum variants with named
  constructors, `AppTextField`, `AppLoadingIndicator`, `Gaps`
  spacers, single-topic extensions (`context_x`, `string_x`,
  `widget_padding_x`), documented `AppConstants`, sealed
  `ApiResult` + `safeCall` for data calls, `CachingHelper` typed
  facade (plain storage only; no secure-storage package yet),
  `AppLogs` with redaction, central `AppPaths`, and an
  `AppPreferencesCubit` (synchronous state from cache, optimistic
  updates with rollback; toggle UI in the profile tab).
- CI workflow (`.github/workflows/ci.yml`): format check, analyze,
  test on Linux, with concurrency cancellation and docs-only changes
  ignored.

Phase 3 (new Firebase + essentials) moved the app to a fresh
Firebase project, **Baddilha** (`baddilha-4073f`, Spark plan), and
completed the basics:

- Package/bundle id is now `com.hsmsoftware.baddilha` (Android, iOS,
  macOS, Linux, Fastlane). `google-services.json` /
  `GoogleService-Info.plist` are the new project's registered apps,
  and `lib/firebase_options.dart` carries its Android/iOS client
  config. The old 2023 project and its data were abandoned on
  purpose. Web: a Web app is registered but its `apiKey`/`appId` are
  not in the Android/iOS config files, so web throws a clear
  `UnsupportedError` until those two values are copied from the
  Firebase console into `lib/firebase_options.dart` — nothing was
  invented.
- Real profile: name/phone are loaded from and saved to
  `users/{uid}` in Firestore, next to the language/theme settings
  and log out.
- Search + category filter across all ads (search icon in the app
  bar), favorites (`users/{uid}/favorites/{adId}` snapshots, heart
  toggle on ad cards/details, a favorites screen from the profile),
  and real in-app notifications (`users/{uid}/notifications`,
  unread badge, tap/mark-all read). All with shimmer loading and
  honest empty/error states, in Arabic/English and light/dark.
- `firestore.rules` (repo root) is the security model: no public
  reads, categories console-only, ads owner-only writes, profile /
  favorites / notifications owner-only. It must be published in the
  Firebase console (Firestore → Rules) — see
  `tool/firestore_seed/README.md`, which also documents the category
  seed (`tool/firestore_seed/categories.json`, 8 categories / 27
  sub-categories) that the owner enters once from the console.

Phase 4 (the swap core) made barter real:

- Swap requests: from another user's ad, offer one of your own
  available ads plus an optional message. Requests live in
  `swapRequests` (sender/receiver, both ads, message,
  pending/accepted/rejected/cancelled, timestamps) and notify the
  other party in their in-app inbox.
- «طلبات المقايضة» screen (from the profile and My ads): incoming
  requests can be accepted/rejected, outgoing pending ones
  cancelled, with shimmer/empty/error states. Accepting marks both
  ads `swapped`, which disables new requests on them; rejecting or
  cancelling leaves both available. Ad status (`available` /
  `swapped`) shows on cards and details, and the request button is
  disabled on your own and on swapped ads.
- My ads can be edited (texts, category/product, swap target and
  photos) and deleted after a confirmation.
- Ad photos (phase 5): up to 6 per ad, picked from the gallery with
  preview, long-press-drag reorder (first photo is the cover) and
  removal before publishing. Photos upload to Cloudinary's free
  tier with an unsigned preset (`CloudinaryImageService`, hand-built
  multipart over `dart:io` — no HTTP package, no API secret in the
  app), with progress and one retry on transient failures. Uploads
  are all-or-nothing: if any photo fails, the ad is not published
  or updated and the user retries with the photos intact. The ad
  document stores the ordered `images` list plus `image` (first
  photo) for older readers; details show a real carousel/gallery
  and cards show the cover. Profile photo uploads the same way.
  `firebase_storage` was removed: nothing used it any more.
- `firestore.rules` now also covers `swapRequests`: sender-only
  create, parties-only read, status-only transitions
  (receiver accepts/rejects, sender cancels), no client deletes,
  plus the narrow accepted-swap ad-marking update. The updated
  rules were published in the Firebase console.

Phase 6 (release readiness) prepared the first public release,
**2.0.0+2** — a major bump because phases 1-5 replaced the app's
identity, backend, image pipeline and core swap flow, so this is
effectively a new app under the «بدّلها» name, not a patch of the
2023 build:

- Firebase Remote Config (`firebase_remote_config`) version gate:
  `latest_version`, `min_supported_version`, `force_update`,
  `maintenance_message_ar`, `maintenance_message_en`. Safe in-app
  defaults (2.0.0 / 2.0.0 / false / empty / empty) are installed
  first, the startup fetch has a 4-second timeout, and any failure
  fails open — the gate can only block when the console explicitly
  forces an update or raises the minimum above the installed
  version. Blocking shows a non-dismissible identity screen in
  Arabic/English; a maintenance message alone shows a one-time
  dismissible dialog. The owner still has to publish these five
  parameters once in the Firebase console (Remote Config) for the
  gate to be controllable remotely; until then defaults apply.
- Sentry (`sentry_flutter`) crash reporting, wired in `main` but
  **disabled unless a DSN is injected at build time**:
  `flutter build apk --dart-define=SENTRY_DSN=<dsn>`. No DSN lives
  in this repo. The owner creates the Sentry project and stores
  the DSN as the `SENTRY_DSN` GitHub Actions secret.
- Landing page at `docs/index.html` (Arabic/English toggle, real
  logo, honest feature list, no invented ratings/size/screenshots;
  real screenshots are still pending). Publish it by enabling
  GitHub Pages from `master` / `docs` in the repo settings.
- `.github/workflows/release.yml` (prepared locally; the GitHub
  App cannot write workflow files, so the owner uploads it once
  from the web UI): on a `v*` tag it builds the release APK on a
  Linux runner and attaches it to the GitHub Release.
- Real Android release signing is configured: `android/app/build.gradle`
  reads `android/key.properties` locally (git-ignored) or the
  `KEYSTORE_PATH` / `KEYSTORE_PASSWORD` / `KEY_ALIAS` / `KEY_PASSWORD`
  environment variables in CI (from the `KEYSTORE_BASE64`,
  `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD` GitHub Actions
  secrets). No secret lives in this repo. Without them the release
  build falls back to debug signing with a loud warning and must not
  be published. Store publishing is deliberately deferred by the
  owner's decision; the verified signed APK (65.7 MB,
  apksigner-checked) is attached to GitHub Release v2.1.0
  (2026-12-09) and the landing download button links to it.

Phase A (chat, completion, ratings) closes the swap loop:

- In-app chat between the two parties of an **accepted** swap only:
  `chats/{swapRequestId}` (one per request; last-message summary and
  per-user unread counters) with `messages` underneath. Text, photo
  (the existing Cloudinary unsigned upload) and meeting-place
  messages (hand-typed place/time plus optional hand-entered
  coordinates — no maps or location packages). Conversations list
  with unread badges, an in-app notification to the other party on
  every message, and honest shimmer/empty/error states. Messages
  can never be edited or deleted, by anyone.
- Completion: after acceptance each party confirms «تمت المقايضة»;
  the second confirmation moves the request to `completed` and
  writes the public-read `completedSwaps/{swapRequestId}` record.
- Ratings: each party then rates the other once (1-5 stars plus an
  optional comment) at `ratings/{swapRequestId}_{raterId}` — the
  deterministic id and create-only rules reject duplicates and
  non-parties. Average rating, ratings count, successful-swap count
  and history show on the profile, and the ad owner's average/count
  shows on ad details (computed from those public records, since
  profile documents stay owner-only; no invented numbers, honest
  "no ratings yet").
- `firestore.rules` covers all of it (parties-only chat, own-stamp
  confirmations, create-once verified records). **The updated rules
  must be published in the Firebase console** (Firestore Database >
  Rules > paste `firestore.rules` > Publish) before chat/completion/
  ratings work against live data; until then the server still runs
  the phase 4 rules and will deny the new writes.

Phase B (ad location, condition/cash terms, ad stats):

- Every ad carries a city from a fixed list of 30 Egyptian
  cities/governorates (`cityId`, bilingual labels in
  `lib/features/ads/data/ad_options.dart`), an optional free-text
  district/area, and optional hand-entered coordinates (no location
  package). Location shows on cards, product lists, my ads and
  details; search filters by city (and the product ads list too),
  and text search also matches area and city names in Arabic and
  English. Legacy ads without a city say «المدينة غير محددة»
  honestly. An approximate distance is shown only when both this ad
  and one of my ads have hand-entered coordinates — never guessed.
- Item condition (`new`, `used_excellent`, `used_good`, `used_fair`)
  and cash-difference terms (`pure_swap`, or `cash_allowed` with an
  optional approximate EGP amount) are set on publish/edit, shown as
  chips on cards/details, and filterable in search. Legacy ads say
  unspecified instead of inventing values; editing a legacy ad asks
  for city and condition.
- My-ad stats are real: `viewsCount` grows by one per detail-page
  open by another user (my own opens never count), `favoritesCount`
  follows other users adding/removing the ad from favorites, and
  incoming swap requests are counted from the loaded requests. They
  show in «إعلاناتي» and on my ad's details, replacing the old
  placeholder numbers. Counting starts at zero when phase B ships —
  nothing is backfilled, and removing a pre-phase-B favorite cannot
  decrement below zero. Rules let a non-owner move exactly one
  counter by exactly one and forbid the owner from rewriting their
  own counters; metadata values are validated server-side too.
  **The updated `firestore.rules` must be published in the Firebase
  console** before counters/metadata validation apply live; until
  then view/favorite counter writes fail silently (favorites and
  browsing keep working) and shown counts stay as stored.

Phase C (reports, blocking, spam limits, admin panel):

- Any ad or user can be reported from the ad page (reason from a
  fixed list + optional details). Reports land in `reports` under a
  deterministic id, so one user reports the same target at most
  once; only the admin account can read or review them (rules, by
  exact auth email), and a repeat attempt says so honestly.
- Blocking a user hides their ads and swap requests from my lists,
  search, favorites and requests, and the rules refuse new swap
  requests (and stranger notifications) between us in either
  direction. Manage blocks from the profile. Honest limit: blocking
  is primarily client-side — a blocked user can still see my public
  ads; they just cannot reach me with requests.
- Anti-spam publish caps in the client: at most 20 active ads and
  5 new ads per day, checked against a fresh read before any photo
  uploads, with a clear message. Firestore rules cannot count
  documents, so the numeric caps cannot live in rules alone; rules
  validate ad field shapes/lengths and pin new ads to `available`.
- Admin panel inside the app, visible only to
  `hussein.mohamed.software@gmail.com` (client email check + the
  same email required by the rules): review reports (mark reviewed
  / dismiss), hide a violating ad (status `hidden` — gone from
  every public list/search, still visible to its owner with a
  banner and to the admin, unhide anytime), and basic category
  management (add/rename/delete categories and sub-categories in
  `categoryMain`/`product`; existing ads keep their stored names).
  Honest limit: a hidden ad stays signed-in-readable by direct id
  (Firestore list queries fail wholesale if any result is
  unreadable), so hiding is enforced in every list/search surface
  of the app rather than by read denial. **The updated
  `firestore.rules` must be published in the Firebase console**
  before reports/blocking/admin writes work live.

Phase D (push receiving, smart matching, saved searches):

- Push notifications, **receiving side only** (`firebase_messaging`
  + `flutter_local_notifications`, added with the owner's approval):
  the app requests the notification permission after sign-in,
  stores this device's FCM token on `users/{uid}.fcmTokens`
  (capped at 10 devices, refreshed on token rotation, removed on
  sign-out), creates the Android `baddilha_alerts` channel with a
  custom status-bar icon, shows a local notification for foreground
  messages, and routes taps to the right screen (swap requests,
  the chat conversation, matches, saved searches). iOS declares
  the `remote-notification` background mode; the Push Notifications
  capability + APNs key in Xcode/Firebase console are owner steps
  (no entitlements file is added, so signing cannot break before
  that capability exists).
- **Honest limit: nothing sends pushes yet, and push is not
  end-to-end.** Sending requires the FCM server credential, which
  must never ship inside an app — anyone could extract it and push
  to every user — and this project uses no paid server or Cloud
  Functions. Client-to-client sending was therefore deliberately
  not implemented. A future trusted sender (server/Functions with
  admin credentials) reads `fcmTokens` +
  `notificationPreferences` from the user document, respects the
  per-type settings, and sends an FCM message whose `data` payload
  is `{type, adId, swapRequestId, chatId}` (types:
  `swap_request`, `swap_request_accepted`/`_rejected`/`_cancelled`,
  `chat_message`, `smart_match`, `saved_search`) with title/body in
  the `notification` block. Until that sender exists, the in-app
  notifications tab is the delivered alert channel.
- Notification settings in the profile (swap requests / chat
  messages / matches + saved searches), stored as
  `users/{uid}.notificationPreferences`. The foreground push
  display and the in-app match/saved-search alert generation
  respect them immediately; a future server sender must too.
- Smart matching («مطابقات لك», from the profile and a home
  banner): reciprocal matches computed in the app — my available
  ad wants what theirs offers **and** theirs wants what mine
  offers (exact product beats category; same city and pure-swap
  both sides add strength), strongest first, hidden/swapped/own/
  blocked ads excluded. A newly seen match creates one in-app
  notification under the deterministic id
  `match_{myAdId}_{theirAdId}`, so the same pair never alerts
  twice.
- Saved searches: save the current search criteria (text /
  category / city / condition) from the search screen, manage them
  from the profile (tap to re-run, delete anytime). When ads
  refresh, a new matching ad creates one in-app notification
  (`savedsearch_{searchId}_{adId}` plus a `notifiedAdIds` ledger
  on the search, seeded with ads that already matched at save
  time), so no ad ever alerts twice for the same search and saving
  never alerts about old ads.
- `firestore.rules` validates the new user-document fields
  (capped `fcmTokens`, boolean-only `notificationPreferences`)
  and the owner-only `savedSearches` subcollection. **The updated
  rules must be published in the Firebase console** before token
  storage, settings and saved searches work live.

Phase E (triple swaps, sharing and deep links):

- Triple swaps («مقايضات ثلاثية مقترحة», inside «مطابقات لك»):
  chains A (me) -> B -> C -> A computed in the app from the loaded
  ads — my ad wants B's item, B wants C's, C wants mine (exact
  product beats category per leg; all-same-city and all-pure-swap
  add strength), strongest first. Hidden/swapped/own/blocked ads
  never chain, and an ad already in an active chain cannot join
  another. Starting a chain writes two linked swap requests in one
  batch (deterministic ids `{chainId}_1`/`{chainId}_2`, shared
  `chainId`, all three participants/ads named in chain order) and
  notifies B and C in-app with what they give and receive. Each
  party's accept/reject shows in the chain card and on the request
  itself. **Honest limits:** acceptance is not atomic (no server):
  ads are marked `swapped` only once BOTH legs are accepted (the
  rules refuse the marking, and the chain chats, before that); if
  a party rejects/cancels, the chain is cancelled as a whole, the
  still-pending leg is cancelled by whichever participant's client
  notices first (reconciliation on load), and an already-accepted
  leg is shown as part of a cancelled chain — nothing is marked
  swapped for it. Chain legs do not use the pairwise
  confirm/complete/rate flow, and there is no direct B-C chat:
  after both accept, A-B and A-C chats open to arrange handovers.
- Sharing: the share button on ad details opens a sheet to share
  localized text + link through the system share sheet
  (`share_plus`, added by name for this phase) or copy the link.
  The share link is
  `https://husseinmohamed99.github.io/Baddilha/?ad=<adId>`: it
  opens the landing page, whose shared-ad banner bridges into the
  app. A verified https App Link is not possible on github.io (no
  `/.well-known/assetlinks.json` at the domain root), and the
  landing page cannot preview the ad (ads are signed-in-readable
  only), so it says both things honestly.
- Deep links: `baddilha://ad/<adId>` (Android intent filter + iOS
  URL scheme) opens the ad through Flutter's built-in deep linking
  — no extra package. A cold start parks the id until the
  signed-in shell is on screen (splash/auth are never bypassed); a
  warm start pushes the ad route directly. The landing URL and
  `#ad=<id>` shapes parse to the same ad. A missing, hidden,
  blocked-owner or malformed id shows the honest not-available
  state with the shimmer loading state before it.
- `firestore.rules` now validates chain legs on create
  (deterministic ids, participant/ad order and ownership, blocked
  pairs including the third party, no hidden ads), lets every
  participant read both legs, refuses accepting a leg whose
  sibling was rejected/cancelled, lets any participant cancel a
  pending leg of a broken chain, and gates swapped-marking and
  chain chats on both legs being accepted. **The updated rules
  must be published in the Firebase console**; until then the app
  degrades honestly (chain state from the party legs only, sibling
  cleanup/marking may wait for the publish).



Phase F (account deletion + 2.1.0) completes the feature bundle
(phases A-F) and bumps the app to **2.1.0+3**:

- Delete account, from the profile (danger zone under the
  settings, above log out; visible whenever a session exists, so
  a retry after a partial deletion is always reachable). The
  confirmation names exactly what is deleted and what may
  honestly remain before anything happens. Deletion then runs in
  a safe order — data before Auth, every stage re-queried so a
  retry resumes where it stopped:
  1. Pending swap requests: mine are cancelled, incoming ones
     rejected, and a pending triple-swap leg I only participate
     in is cancelled once its sibling leg is broken (the rules
     allow exactly that), so nobody can accept a request while
     the account is disappearing.
  2. All my ads.
  3. Everything under `users/{uid}`: favorites, saved searches,
     blocked list and notifications (Firestore does not cascade).
  4. The profile document itself (name/phone/photo, FCM tokens,
     notification preferences).
  5. The Firebase Auth account, last, because every step above
     needs the signed-in session; then the local session/cache
     is cleared and the app returns to onboarding.
- Re-authentication: when the sign-in is older than about five
  minutes the app asks for the password up front and verifies it
  before deleting anything (a wrong password deletes nothing).
  A surprise `requires-recent-login` from Firebase Auth is also
  handled: the data stages are already done, only the login
  remains, and entering the password retries idempotently. A
  failure partway is reported honestly ("some of your data may
  already be deleted") with a retry that resumes.
- Honest limits of deletion, stated in the confirmation dialog:
  Cloudinary photos cannot be deleted by an unsigned client and
  stay unreferenced; accepted/completed swap requests, chats and
  their messages, completed-swap records and ratings are shared
  records and stay as the other party's history (the rules make
  them undeletable by design); favorite snapshots of my ads stay
  in other users' favorites; reports I filed stay for the admin.
- `firestore.rules` needed no new write paths for this: the
  owner could already delete their ads, user document and
  subcollections and cancel/reject pending requests, and nobody
  can delete anyone else's data. Phase F only documents that
  model in the rules file — but the bundled rules from phases
  A-E still must be published in the Firebase console (one
  paste, Firestore Database > Rules > Publish) for those phases
  to work live.
- Version 2.1.0+3 everywhere it lives: `pubspec.yaml`,
  `AppConstants.appVersion`/`appBuildNumber`, and the Remote
  Config in-app defaults (`latest_version` 2.1.0,
  `min_supported_version` 2.0.0, `force_update` false), so the
  defaults never force an update on 2.1.0 or on the previous
  2.0.0. The console should publish the same latest/minimum/force
  values when 2.1.0 is released. The landing page
  (`docs/index.html`) now describes the whole A-F bundle in
  "What's new" / "About" / "In all honesty" with version 2.1.0;
  its download button links to the verified signed APK on
  GitHub Release v2.1.0 (65.7 MB, 2026-12-09; not on any store
  yet), and there
  are still no drawn/generated screenshots.

Version 2.2.0+4 (discovery, lifecycle, trust, resilience):

- Arabic-normalized search: tashkeel/tatweel are ignored and
  أ/إ/آ, ة/ه, ي/ى, ؤ/ئ and Arabic-Indic digits fold together, so
  «ايفون 15» finds «آيفون ١٥». Search results sort by newest,
  oldest, most viewed or most favorited; the last 10 searches are
  kept locally as chips (clearable), and the home screen shows a
  local "Recently viewed" row (last 20 ad opens).
- Ad expiry: ads live 30 days from publication or renewal, then
  disappear from browsing, search and matching (never from My
  Ads, where they carry an "Expired" badge and a Renew button
  that extends them another 30 days). Legacy ads without
  `expiresAt` age from their `dateTime`. Renewal is an owner
  update of `expiresAt` only and already fits the published
  Firestore rules; the bundled `firestore.rules` additionally
  bounds the field — publishing that file in the Firebase
  console remains an owner step, and the app works either way.
- Meeting safety tips on every other user's ad (meet in a
  public place, inspect before swapping, never send money in
  advance), ar/en.
- Firestore offline persistence is enabled explicitly with a
  40 MB cache on mobile/desktop (web keeps its default, so
  startup there is unchanged).
- Add-ad draft: text fields and category/meta selections
  autosave locally, restore with a notice when the form is
  reopened, and clear on successful publish. Photos are not
  drafted.
- Semantics labels on ad cards and the main icon buttons
  (favorite, add ad, back, more actions, share).
- Version 2.2.0+4 in `pubspec.yaml` and `AppConstants`; Remote
  Config in-app defaults now say `latest_version` 2.2.0
  (`min_supported_version` stays 2.0.0, `force_update` false).
  Publishing `latest_version` 2.2.0 in the Firebase console is
  an owner step after the release APK exists. The landing page
  describes 2.2.0 in "What's new"; its download button and APK
  size are updated only once the signed 2.2.0 APK is actually
  built and attached to the GitHub Release.

Known limitations, honestly:

- Firebase Cloud Storage is **not** enabled (it requires the paid
  Blaze plan; nothing paid is used) — images live on Cloudinary's
  free tier instead. Honest limits of unsigned uploads: anyone who
  extracts the cloud name + preset from the app could upload to the
  account (the preset pins the folder and jpg/png/webp formats,
  and the app caps photos at 6 per ad / 10 MB each, but quota
  abuse is possible on a free account); photos removed from an ad
  or uploaded before a later failure stay in Cloudinary
  unreferenced, because unsigned clients cannot delete. Signed
  uploads would need a backend and are out of scope.
- Release builds still sign with the debug key (disclosed on the
  landing page and in `release.yml`); real signing, real device
  screenshots and store submission are owner steps on his machine.
- Remote Config parameters and the Sentry project/DSN secret are
  not created yet (owner steps above); the app runs safely on
  defaults with Sentry off until they are. For 2.1.0 the console
  values to publish are `latest_version` 2.1.0,
  `min_supported_version` 2.0.0, `force_update` false (the in-app
  defaults already match, so nothing is forced either way).
- Push sending does not exist yet (phase D above): the app is
  receive-ready, and end-to-end push needs a trusted server /
  Cloud Functions sender plus, on iOS, the Push Notifications
  capability and an APNs key. No server key is in the app, ever.
- Firestore rules and the category seed are files in this repo;
  publishing/entering them in the console is a one-time owner step
  (documented above), after which the app works against live data.
- Triple-swap acceptance is not atomic and there is no B-C chat
  (phase E above); a verified https App Link for shared ads needs
  a domain we control for `assetlinks.json`, so shared https links
  bridge through the landing page into `baddilha://ad/<id>`.
- Account deletion (phase F above) cannot remove Cloudinary
  photos (unsigned), shared swap/chat/rating records on the other
  party's side, favorite snapshots of my ads in other users'
  lists, or reports filed with the admin; the confirmation dialog
  says so before deleting.

## Build

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

Firebase options are in `lib/firebase_options.dart` for the
Baddilha project (`baddilha-4073f`); see the header of that file for
the pending web values.
