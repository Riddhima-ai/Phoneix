# Firebase setup

The app is designed to start without Firebase. Demo mode is selected when Firebase initialization fails; demo listings, transactions and scanner results remain local and are labelled as samples.

## Configure a Firebase project

1. Create a Firebase project and enable Email/Password Authentication.
2. Install FlutterFire CLI and run `flutterfire configure` from this directory.
3. Initialize using the generated `DefaultFirebaseOptions.currentPlatform` in `main.dart` (currently `Firebase.initializeApp()` is attempted for native/default platform configuration). Keep `firebase_options.dart`, service-account files and platform configuration secrets out of source control.
4. Create Firestore and Storage, then deploy `firestore.rules` and `storage.rules`.

The account flow uses Firebase Auth when initialization succeeds. Registration writes a private profile to `users/{uid}`. `FirestoreService` exposes listing, saved-listing and transaction operations; the current screens still use local sample state for these workflows, so enabling Firebase alone does not make the marketplace persistent.

## Security

Rules restrict profiles and impact/analysis records to their owner, listing writes to the listing owner, saved items to the account owner, and transaction access to participating users. Transaction updates are limited to status/timeline fields and documented status transitions. Review rules and test them in the Firebase Emulator before deployment. The client also checks transaction membership; rules remain the security boundary.

Storage accepts JPEG, PNG and WebP images under 10 MB in `waste_images/{uid}/`. Only the authenticated owner can upload. Update the read rule if listing images need public access; avoid making the entire bucket public.

## Gemini / Firebase AI Logic

No API key is embedded in the Flutter app. The scanner currently returns a clearly-labelled demo fallback, not a Gemini response. To enable live analysis, configure Firebase AI Logic for the project and add a service implementation that sends the selected image and prompt to the model, handles safety/errors, and stores provenance. Do not present demo output as AI output or invent confidence values.

## Remaining production work

Connect marketplace and transaction screens to `FirestoreService`, scanner persistence to Firestore/Storage, and add emulator-backed rules tests. Configure documented, material-specific impact factors before showing CO2e or virgin-material estimates. No live maps or logistics routing are included.
