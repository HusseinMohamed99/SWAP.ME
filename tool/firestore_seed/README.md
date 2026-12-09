# Firestore seed — categories

`categories.json` is the starting category tree for the Baddilha
Firebase project (`baddilha-4073f`): 8 main categories, 27
sub-categories (products). It mirrors the app's models exactly:

- `categoryMain/{id}` — `{ name, nameEn, cId: id, image: "" }`
- `categoryMain/{id}/product/{subId}` — `{ name, nameEn, pId: subId, image: "" }`

`image` is empty on purpose: no invented image URLs. The app shows
its placeholder icon until real category artwork is uploaded and the
URLs are filled in. `nameEn` is stored for a future bilingual
category display; the app currently reads `name`.

## How to enter it (one time, from the Firebase console)

Only the admin account can write categories from the app (phase C
panel; `firestore.rules` require its exact auth email) — this seed
is still entered once by the project owner:

1. Firebase console → project **Baddilha** → Firestore Database →
   Data → Start collection → Collection ID: `categoryMain`.
2. For each entry in `categories.json`, add a document with the
   given `id` and fields `name`, `nameEn`, `cId` (same as the id),
   `image` (empty string).
3. Inside each category document, start the `product` subcollection
   and add its sub-categories the same way (`pId` = the sub-id).

Alternatively, with the Firebase CLI and a service-account key the
owner generates themselves, a small Admin SDK script can write this
JSON in one run — that key must never be committed to this repo.

## Rules

`firestore.rules` at the repo root is the source of truth. Publish
it in the console (Firestore Database → Rules → paste → Publish) or
with `firebase deploy --only firestore:rules`.
