# PlayON • Training diary

The course application uses Flutter, Firebase Authentication and Cloud Firestore. The sports marketplace prototype remains a separate, explicitly labelled local demo. Its mock sign-in, OTP and athlete identities cannot unlock the training diary. See [demo notes](docs/DEMO.md).

## تشغيل المشروع على Windows

تحتاج Flutter وNode.js وJava 21 أو أحدث. استخدم حسابات تجريبية فقط على المحاكيات. افتح نافذتين في مجلد المشروع الذي يحتوي على pubspec.yaml. في النافذة الأولى شغّل المحاكيات وانتظر ظهور رسالة الجاهزية. في النافذة الثانية شغّل التطبيق. يعمل المشروع محليًا دون مفاتيح Firebase. بيانات المحاكيات مؤقتة ما لم تحفظها بخيارات الاستيراد والتصدير.

### 1. Local Firebase

Use Flutter stable (tested SDK 3.47.8), Node 22 or newer and Java 21+ (Android Studio JBR is detected by the script). In PowerShell in this directory run

    flutter pub get
    .\tool\start_emulators.ps1

Alternatively use the command below from a terminal with a recent Java on PATH. The first launch downloads the CLI and Firestore emulator.

    npx.cmd --yes firebase-tools@16.0.1 emulators:start --project demo-playon --only auth,firestore

Keep the terminal open. The emulator suite binds to loopback only. Auth uses 9099 and Firestore uses 8088. To preserve local test accounts and documents between emulator restarts, add --export-on-exit=./.firebase/state and, on subsequent starts, --import=./.firebase/state. Never use real credentials in this mode. Password reset links appear in the emulator output.

### 2. Run the client in a second terminal

    flutter run -d chrome

For an Android virtual device, run flutter devices and flutter run -d DEVICE_ID. FlutterFire maps loopback to the emulator host. For a physical Android device connected via USB, use these commands so the emulator traffic stays on the machine. Use a debug build.

    adb reverse tcp:9099 tcp:9099
    adb reverse tcp:8088 tcp:8088
    flutter run --dart-define=EMULATOR_HOST=localhost -d DEVICE_ID

For a physical device where the SDK remaps localhost, use the live Firebase configuration below. An APK built without project details requires reachable local services. iOS builds require macOS, Xcode and a compatible deployment target.

### 3. Live Firebase project

Create or select your own Firebase project, enable Email/Password in Authentication, create a Firestore database in Native mode and register each target application (Android and iOS ID jo.playon.playon). Copy firebase.example.json to firebase.local.web.json or firebase.local.android.json. Replace its four placeholder values with Firebase client configuration for that platform. Do not add service account credentials, private keys or passwords. With an authorized Firebase CLI login, review existing project rules before deployment. The included rules deny access outside this diary. Use a dedicated project or merge any existing rules first.

    npx.cmd firebase-tools login
    npx.cmd firebase-tools deploy --only firestore:rules --project YOUR_PROJECT_ID
    flutter run -d chrome --dart-define-from-file=firebase.local.web.json
    flutter build apk --debug --dart-define-from-file=firebase.local.android.json
    flutter build web --dart-define-from-file=firebase.local.web.json

Only an empty FIREBASE_PROJECT_ID selects the local emulator suite. The distributed development builds have no hosted project attached. Do not deploy a locally configured web build as a live client.

### Screens and verification

1. Register with a fictional email and matching passwords (at least eight characters). Test the invalid input messages.
2. Sign in. The auth stream selects the correct root and discards private routes when the user changes.
3. The diary lists workouts by descending date. Create a session, choose sport and date, enter minutes, and save.
4. Edit its duration, mark it completed and check the total. Search the list, filter it, then cancel and confirm deletion.
5. Open the account screen and sign out. A second account has its own list. Use two browsers signed into the same account to observe live changes. Switch language and theme using the toolbar.

    dart format --output=none --set-exit-if-changed lib test
    flutter analyze
    flutter test --concurrency=1
    node tool/check_emulators.mjs
    flutter build web --no-web-resources-cdn
    flutter build apk --debug

The Node check expects the running emulators. It creates temporary accounts, verifies authentication, invalid inputs, isolation and data operations, then deletes its own fixtures. Serve build/web via HTTP. The web SDK may download Firebase libraries online. Android output is build/app/outputs/flutter-apk/app-debug.apk.

### Architecture

- lib/main.dart initializes local preferences and the account root. Riverpod stores presentation settings and the isolated mock state.
- lib/features/account.dart provides the initialization, auth stream, registration, login, recovery, validation and error handling.
- lib/features/diary.dart uses Navigator, forms and a StreamBuilder for the live list. The account screen signs out with FirebaseAuth.
- lib/data/training.dart holds client configuration, the Training model, Diary interface and FirestoreDiary implementation.
- users/{uid}/sessions/{id} contains title (2–70 characters), sport (index 0–15), minutes (1–600), date (UTC midnight for the selected calendar day), notes (0–300 characters), done (boolean) and updatedAt (server timestamp). No passwords are stored in documents. A missing parent user document is intentional. Firebase Auth owns the account.
- firestore.rules checks the UID and document fields. The course scope covers the diary. Bookings, teams, player cards, roles and other local demo data are intentionally excluded from Firestore.

### Submission

The Word report needs the students' own details, contribution evidence and review. Confirm idea approval and AI permission with the instructor. Attach the university submission form and prepare the live demonstration and individual questions. Do not submit real credentials or emulator exports.
