# PHOENIX — Turning Waste Into Wealth

PHOENIX is a Flutter circular-economy demo that helps waste generators explore potential material pathways and discover compatible buyers. Sample data is visibly labelled. Transformation pathways are ideas to validate, and environmental totals avoid unsupported emission assumptions.

## Included

- Responsive landing page and role-based account form
- Demo mode with sample listings, buyer requirements and exchange records
- Deterministic buyer matching with material (40%), quantity (25%), location (20%) and condition (15%) components
- Image selection and explicitly labelled fallback analysis (no claim of a live Gemini call)
- Marketplace, listing management, transaction workflow, logistics estimate, impact view and rural opportunity hub
- Optional Firebase Authentication and profile creation when Firebase is initialized

## Run

```powershell
flutter pub get
flutter run -d chrome
```

The app falls back to demo mode if Firebase initialization is unavailable. Use the demo registration form or sign in with any valid-looking email and a password of at least six characters. Demo data is local to the session and is not persistent.

## Structure

- `lib/main.dart`: current screens and navigation
- `lib/models`: listing, buyer and transaction records
- `lib/services`: demo data, matching and optional authentication
- `lib/utils`: theme

## Firebase setup

See [FIREBASE_SETUP.md](FIREBASE_SETUP.md). Configure Firebase with FlutterFire and keep generated platform configuration out of source control. Authentication and profile writes use Firebase when initialized; the rest of the current demo workflows use local sample state.

## AI setup

No Gemini API key is hardcoded. The current scanner shows a clearly identified demo fallback. Configure Firebase AI Logic and implement the server-authorized model call before presenting results as live AI output. Never infer confidence unless the model returns a defensible calibrated estimate.

## Limits and next steps

Listings and transaction edits are currently demo-local; they are not yet backed by Firestore. Complete Firebase CRUD, Storage uploads, persistent saved listings, real AI analysis, validated impact factors and production transaction authorization before operating on real exchanges. The route estimator is illustrative and has no live mapping integration.
