# Huddle

**Same pickup. Same drop. Shared ride.**

Huddle helps people leaving from the same place share one auto or cab and split
the fare equally. Find a party going your way, or start one, meet at the stop
and ride together.

Built for the hackathon track *Here, Together*, with Flutter and Serverpod.

| Find a party | Meet up | Ride | Arrive |
| --- | --- | --- | --- |
| <img src="docs/screenshots/1-home.jpg" width="200" alt="Home screen: pickup, destination and nearby parties drawn as discs on rings, sooner ones nearer the middle"> | <img src="docs/screenshots/2-meet.jpg" width="200" alt="Meeting screen in bright yellow: look for the cab ending 0917, with everyone shown as here"> | <img src="docs/screenshots/3-ride.jpg" width="200" alt="Ride screen: a map from pickup to drop, the number plate and each person's share"> | <img src="docs/screenshots/4-saved.jpg" width="200" alt="End of the ride: you saved 133.33 rupees, pay Ravi 66.67 rupees"> |

## How it works

1. **Gather.** Choose where you are and where you're going. Search landmarks
   and places on the map, adjust the drop radius with the slider or metres box,
   and join a party that drops near you or create one.
2. **Meet.** The leader taps **Go** (or **Go anyway** if alone, keeping the
   party open on the board until the ride starts). Every phone in the party
   turns the same colour so people can spot each other. Whoever finds a vehicle
   adds the last 4 digits of its number plate for everyone to see.
3. **Ride.** See the route, talk to the driver in their language, and share a
   live trip page with someone you trust.
4. **Destination.** See what you saved and who to pay, then tap
   **I've reached**.

### Trying it alone (Practice ride)

In **Demo mode**, a solo leader in Gather can tap **Add practice riders**. Two
pretend riders (**Practice Asha** and **Practice Ravi**) join, check in, and
arrive on a timed schedule using Serverpod future calls. Practice rides are
hidden from other users, excluded from history counts, and show a banner on
every step.

### Profile and verification

Your profile is split into **Anonymous profile** (nickname preview, switch
between nickname and real name), **Private details** (name, phone, gender,
language), **Verification**, **Safety** (emergency contact and blocked
people), and **Account** (sign out).

- **Phone** shows **Demo sign-in** while SMS isn't enabled.
- **College or work email** verifies non-free domains with a 6-digit code
  (in development/test without an email sender, use demo code **123456**).
  Other riders see only the **Email verified** badge, never your address.
  An email does not prove identity or gender.
- **Government ID** is coming later and is never collected here.

Huddle doesn't book rides or handle money. It opens Uber, Ola or Rapido, or you
stop an auto. Whoever found the ride pays the driver, and the others pay them
back.

### Also in the app

- **Groups:** a class or team scans one QR code, and each person picks a
  destination and how far from it they can be dropped.
- **Women-only parties**, which nobody else can see.
- **Find:** makes a co-rider's phone flash and buzz.
- **Report and block**, plus a record of no-shows and unpaid rides.
- **English, Hindi and Telugu** phrases for chat and for the driver.

## What's inside

```mermaid
flowchart LR
  App["huddle_flutter<br>the app"] --> Client["huddle_client<br>generated"]
  Client <-->|"calls and live updates"| Server["huddle_server<br>Serverpod"]
  Server --> DB[("PostgreSQL")]
  Server -. "optional" .-> Gnani["Gnani<br>speech and translation"]
```

| Folder | What it is |
| --- | --- |
| `huddle_flutter` | The app, with Riverpod for state and OpenStreetMap for maps |
| `huddle_server` | API, database, live updates and the shared trip page |
| `huddle_client` | Generated from the server. Never edit it by hand |

[AGENTS.md](AGENTS.md) has the code layout and the rules to keep when changing
it.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44.4 or newer
and the Serverpod command line tool:

```
dart install serverpod_cli@4.2.0
```

If `serverpod` isn't found afterwards, add the folder that `dart install` prints
to your PATH. You don't need to install PostgreSQL: Serverpod downloads it the
first time.

**1. Get the code**

```
git clone https://github.com/bhuvan-0412/Huddle.git
cd Huddle
flutter pub get
cd huddle_server
```

**2. Create your passwords file.** Git ignores it, so each person makes their
own. The example values are fine on your own computer.

```
cp config/passwords.example.yaml config/passwords.yaml
```

**3. Build the app and start the server**

```
serverpod run flutter_build
serverpod start
```

Open http://localhost:8082 and sign in with any 10-digit Indian mobile number
(starting with 6 to 9) and the demo code **1234**. The pickup points and landmarks are already there.

After pulling new code, run `serverpod run flutter_build` again.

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

From the main folder:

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

## Privacy

- Other riders see a name or nickname, never a phone number, gender or
  emergency contact.
- A leader can hide the exact drop. Strangers then see only its area.
- The shared trip page is about one person and names nobody else.
- Recordings, UPI IDs and payment details are never stored.

## Before real people use it

- The demo code lets anyone sign in as any number. Replace it with SMS codes in
  `lib/src/endpoints/phone_auth_endpoint.dart`.
- Reports are saved in the `report` table, but nobody is alerted and there is no
  screen to review them.
- Gender is self-declared, so women-only parties are not verified.
- Ask native speakers to check the Hindi and Telugu in
  `lib/src/business/phrasebook.dart`.
- The map uses OpenStreetMap's public tiles, which are not meant for heavy use.
