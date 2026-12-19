# 3-minute demo test

What you need:
- **Laptop:** open https://huddle-chinions-007.serverpod.space/?board=1
- **Phone A & Phone B:** mobile browsers (or the app) signed in with two
  different 10-digit Indian mobile numbers and the demo login code.

## Script

1. **Create & scan a group (0:00 – 0:30)**
   - On Phone A, tap **Group**, name it (e.g. `Demo Room`), and tap **Create the
     code**.
   - On Phone B, scan the QR code (or open the `?group=...` link).
   - Check: both phones show the group name. The link uses `?group=<code>`, never
     a numeric ID.

2. **Create & join a party (0:30 – 1:00)**
   - On Phone A, create a party to **Hitech City** with fare `₹200`.
   - On Phone B, pick a destination nearby and tap **Join**.
   - Check: both phones show 2 of 4 seats taken and ₹100 each.

3. **Go opens the shared colour screen (1:00 – 1:30)**
   - On Phone A (leader), tap **Go**.
   - Check:
     - Both Phone A and Phone B open the full-screen party colour automatically
       within ~1 second.
     - Both show **0 of 2 here** and **"I'm here, and ₹100 is fine"**.
     - The laptop big board shows a 10-second banner like
       `Hitech City group: look for red` (no names, no plate).

4. **Check in & pulse (1:30 – 2:00)**
   - Tap **"I'm here, and ₹100 is fine"** on Phone B, then Phone A.
   - Check: each tap pulses and updates the count (`1 of 2 here` →
     `Everyone's here`). On a real phone, check the location prompt runs once
     and never blocks check-in if refused.

5. **Flashlight (2:00 – 2:20)**
   - On a **real phone with a flash**, pick **Flashlight**.
   - Check: `"Flashing light"` shows before starting, then the torch flashes in
     the party's pattern at ≤ 2 flashes/sec. On web/laptop, **Flashlight** is
     hidden and **Blink** stays available.
   - Leaving the screen or locking the phone turns the torch off immediately.

6. **Translation (2:20 – 2:40)**
   - Tap **Back to Meet** → **Talk to driver** (or **Chat**).
   - Tap a quick phrase in English, Hindi, or Telugu.
   - Check: quick phrases work even without `GNANI_API_KEY`.

7. **Start & finish (2:40 – 3:00)**
   - On Phone A, tap **We're all in, start**, then **We're at the drop**.
   - Check: the colour screen closes automatically when the ride starts, the
     **Change fare** button is hidden mid-ride, and the summary shows who to pay
     and how much each person saved.
