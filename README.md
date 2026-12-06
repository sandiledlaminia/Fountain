# Fountain
A calmer place for the Christian community in Eswatini.

Flutter app for iPhone, iPad, Android phones/tablets and web. Features: sign-in, community feed, prayer wall, online meetings (sermons, prayer, Bible study), church finder.

On the home feed, the create button opens actions for posts, event announcements
and live meetings. Event announcements and live meetings are placeholders.

## Firebase setup (one time)

1. Create a project at https://console.firebase.google.com.
2. Enable **Authentication → Email/Password** and create a **Firestore** database.
3. Install the tools and link the app (this overwrites `lib/firebase_options.dart`):
   ```
   npm i -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure
   ```
4. Publish the security rules: `firebase deploy --only firestore:rules`
5. Firestore will ask for an index the first time you load meetings/posts if needed; follow the link in the console message.

Until step 3 is done the app shows a "Firebase is not configured" screen.

## Meetings

Anyone signed in can schedule a meeting. Leaving the link blank creates a free [Jitsi Meet](https://meet.jit.si) room (video, chat and screen sharing); a Zoom or Google Meet link can be pasted instead. "Join" opens the link in the browser/meeting app. Slide/presentation sharing inside the app is planned for tablets and web.

## Develop

The app bundles Plus Jakarta Sans in semi-bold, bold and extra-bold weights.
Its font license is included in `assets/fonts/OFL.txt`.

```
flutter run            # pick a device or Chrome
flutter test
```
