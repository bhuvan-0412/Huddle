# Huddle

Share one auto or cab from a metro stop with people going the same way. One
pickup, one drop, an equal split. Built with Flutter and Serverpod.

| Folder | What it is |
| --- | --- |
| `huddle_flutter` | The app |
| `huddle_server` | API, database and live updates |
| `huddle_client` | Generated. Never edit it by hand |

## Run it

In `huddle_server`:

```
serverpod run flutter_build
serverpod start
```

Open http://localhost:8082. The demo sign-in code is **1234** for any number.

The database is created on the first start, with the pickup points and
landmarks already in it.

### Show it with two riders

1. Open http://localhost:8082 in one browser and http://127.0.0.1:8082 in
   another. They sign in separately.
2. Sign in with a different number in each.
3. Tap **From** and choose **Demo mode** in both.
4. Create a party in one, and find and join it in the other.
5. For a whole class, tap **Group**, name it and show the code. Phones on the same
   Wi-Fi scan it, pick a destination and distance, and tap **Enter**. Browsers
   share location only over HTTPS or on this computer, so on those phones people
   pick their place on the map.

Opening `http://localhost:8082/?board=1` shows the live board for a big screen.
Add `&at=1` to choose a stop by its number.

## Live translation (optional)

Quick phrases work without a key: the phone reads them aloud if it has a voice
for the language. Press-to-talk and typed translation need a Gnani key. Keep it
out of the code and Git.

- On your computer: add `GNANI_API_KEY` under `development:` in
  `huddle_server/config/passwords.yaml`, which Git ignores.
- On Serverpod Cloud: `serverpod cloud password set GNANI_API_KEY`

## Test

```
cd huddle_server
dart test

cd ../huddle_flutter
flutter test
```

Stop the server before `dart test` on Windows, because both use the same files.

## Deploy to Serverpod Cloud

From `huddle_server`:

1. `serverpod cloud launch` signs you in and creates the project.
2. `serverpod cloud deploy`
3. Set `apiUrl` in `huddle_flutter/assets/config.json` to the project's API link.
4. `serverpod run flutter_build`, then deploy again to publish the web app.

## Before real people use it

- The demo code lets anyone sign in as any number. Replace it with SMS codes in
  `lib/src/endpoints/phone_auth_endpoint.dart`.
- Reports are saved in the `report` table, but nobody is alerted and there is no
  screen to review them.
- Gender is self-declared, so women-only parties are not verified.
- Ask native speakers to check the Hindi and Telugu in
  `lib/src/business/phrasebook.dart`.
- The map uses OpenStreetMap's public tiles, which are not meant for heavy use.
