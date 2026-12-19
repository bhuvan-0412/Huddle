# Deploying Huddle to Serverpod Cloud

The project `huddle-chinions-007` is already created and live at
https://huddle-chinions-007.serverpod.space/.

Run every command from `huddle_server` unless noted. Only the team should run
these steps.

## 1. Check you are signed in to Serverpod Cloud

```powershell
scloud auth status
```

If not signed in, run:

```powershell
scloud auth login
```

What you type: complete the browser sign-in prompt yourself.

Check it worked: `scloud auth status` prints your account email.

## 2. Set the required demo login code (one time or to rotate)

In production, sign-in is refused if `demoLoginCode` is missing.

```powershell
scloud password set demoLoginCode
```

What you type: the demo code judges will enter when signing in (hidden input).

Check it worked: the CLI prints that the password was saved.

## 3. Set the optional Gnani key (for voice/typed translation)

Quick phrases work without this key.

```powershell
scloud password set GNANI_API_KEY
```

What you type: your Gnani API key (hidden input).

Check it worked: the CLI prints that the password was saved.

Undo:

```powershell
scloud password unset GNANI_API_KEY
```

## 4. Check tests locally before deploying

From `huddle_server` (stop the local dev server first if running):

```powershell
dart test
```

From `huddle_flutter`:

```powershell
flutter test
```

Check it worked: both commands finish with `All tests passed!`.

## 5. Deploy the server and Flutter web app

`scloud.yaml` automatically runs `serverpod generate` and
`serverpod run flutter_build` before uploading. Both `.scloudignore` files keep
`web/**` and `lib/src/generated/**` in the upload.

```powershell
scloud deploy
```

Check it worked: the CLI finishes with a live deployment message, and opening
https://huddle-chinions-007.serverpod.space/ shows the lilac Huddle splash
screen followed by sign-in.

## 6. Verify config, migrations, and logs

```powershell
scloud log
```

Check it worked:
- https://huddle-chinions-007.serverpod.space/assets/assets/config.json returns
  the `https://` API URL (not `localhost`).
- No migration errors appear in the logs.
- Existing groups automatically receive a random `code` and `closesAt` on start.

## 7. Undo a bad deploy

1. Check out the previous working Git commit locally.
2. Run `scloud deploy` from `huddle_server` to roll the service forward to that
   known-good commit.
3. Never delete old migrations; keep database schema changes additive.
