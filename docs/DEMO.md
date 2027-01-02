# PlayON

Play. Prove. Get Discovered.

Flutter prototype for a fictional Jordan sports network. All names, performance records, activity, commercial metrics, credentials and transactions are demonstration data. Use fictional information. The bundled photography is AI-generated.

## Windows quick start

Install Flutter stable (developed with 3.47.8 and Dart 3.13.7), Git and Chrome. Add the Flutter bin directory to PATH. For Android, install Android Studio, its bundled JDK, SDK platform 36, platform tools and command line tools. In PowerShell, open the project directory containing pubspec.yaml.

    flutter doctor -v
    flutter doctor --android-licenses
    flutter pub get
    flutter run -d chrome
    flutter analyze
    flutter test
    flutter build web
    flutter build apk --debug

Serve build/web from an HTTP server at the site root. For example, with Python installed, run python -m http.server 8080 --directory build/web and open http://localhost:8080. Opening index.html as a file will not work. Flutter tooling, build dependencies and web engine assets may require network access. Android output goes to build/app/outputs/flutter-apk/app-debug.apk. For iOS use macOS with Xcode, a simulator or signed device, then flutter run -d DEVICE_ID. Debug builds are for development only.

## Investor walkthrough

On the sign-in screen choose Explore the local sports demo to open Issa's demo dashboard. Tap the opposing arrows in the header to open Demo mode. Explore also leads to Settings, where you can switch Arabic, change theme, sign out or reset all demo data. Sign out to visit onboarding. Mock OTP is 123456.

Use the numbered demo shortcuts in order. Return via Home and the arrows after each step. Checks indicate opened shortcuts. The demo athlete (ID 4150) starts with four simulated observations. Accept the demo terms, reveal the card, select a free position in the first verified match and join. Simulate QR check-in, start, record points and finish. The evaluator shortcut opens the correct assessment. Confirm its submission to unlock a rating. Open the card and leaderboard. Use the scout shortcuts to find the same athlete and send a trial. Return to the athlete inbox via the last shortcut and accept. To try a fresh profile select Noor for a separate placement example. Use a reset between demonstrations.

## Architecture

- lib/main.dart starts ProviderScope and MaterialApp.router. GoRouter routes use /feature or /feature-ID. Hub watches one Riverpod session, with transient inputs kept in each screen. Features are Dart library parts with extensions on Screen.
- lib/data/local.dart defines the Repository boundary and SharedPreferences JSON implementation, roster generators, disciplines, equipment, team sizes, and scoring. Session.put merges changes and persists the demo snapshot. Sport and athlete IDs scope performance. The provisional calculation takes the rounded average of the latest six observed skill values after five observations. It has no scientific validation. Payment does not affect scores.
- lib/design.dart provides shared responsive navigation, sheets, cards, form controls, charts and photography. English and Arabic strings are paired inline, with Flutter localization delegates setting direction and platform text.
- test/widget_test.dart covers the scoring threshold and an integrated set of routes with mock preferences.

## Inventory and implementation checklist

- [x] Home, Explore, action sheet, competitions, demo switcher and role dashboards.
- [x] Welcome slides, sign-in, registration, OTP, profile form, settings and reset simulations.
- [x] Athlete passport tabs, reversible cards, per-sport skills, progress, radar, evaluation history, dispute submission, talent filters, watchlists and trial responses.
- [x] Match discovery, simple map and date views, creation, position selection, join and leave, check-in, event log, score and finish, tournament registration.
- [x] Venue browsing, booking with conflict check and QR, cancellations, refund requests, owner controls. Team creation, invitations and basic squad controls.
- [x] Posts, comments, saves, chat, notifications, applications, role-based work lists, simple review actions, guardian toggles, subscription simulation.
- [ ] Full business rules, advanced filters and bespoke workflows for each role and sport. See limitations.

## Limits and roadmap

This document describes only the separate local sports demo. It has no live auth, payments, messaging, external sharing service, maps, camera, machine learning or server. The media viewer uses stills. QR is display-only, PDF export produces a mock confirmation and profile sharing copies text. Future camera and AI concepts are previews.

Fixtures, performance, social counts, earnings and geographic views use illustrative values. Sample entities are reused between sports. Some choices are retained only in the form or saved without downstream logic. Match clocks advance by button. A match result and a verified evaluation are separate simulations. The field uses selectable slots. Full substitutions, drag-and-drop, tournament progression, multi-stage Draft, scholarships, institutions, advanced administration and scheduling remain partial. The shared demo workspace does not isolate accounts. Conversations and notices are local, and some actions only update the sender view. Minor restrictions and guardian controls are illustrative. Do not rely on them for safeguarding. Translations cover the main navigation and flows. Some demo content, role labels and sport terms remain English. The device matrix, accessibility and platform-specific behavior need further testing.

## Integration path

Move each feature to typed repositories behind Riverpod providers. Replace snapshot writes with authenticated APIs and transactions for capacity, booking overlaps, participant eligibility and evaluation provenance. Model invitations as recipient-scoped events. Enforce guardian consent, account separation and verified professional permissions on the server before collecting any personal information. Add moderation and audit history, retention controls, abuse testing, professional safeguarding review and an independently validated rating system. Keep cosmetic purchases separate from rating and recruitment. Replace inline localization with generated translation catalogs as content grows.

