# What you need to bring

Single, current list of everything that is **not in the repo** and needs you
(the maintainer) to provide or do before a clean release. Items are ordered by
impact. Anything I could do in the sandbox has already been done and is not
listed here.

> Repo state as of this file: the app builds on OBS (i586 + aarch64), the
> blank-window bug is fixed, and the icon PNGs + alert tone are already in the
> tree. What remains is almost entirely *verification and credentials*, which
> only you can supply.

---

## 1. API token — CRITICAL, blocks real testing

- **What:** a working alerts.in.ua API token.
- **Why:** the API returns `401` without one, so I could not observe the real
  response or exercise polling, the *Test* button, or live data. This is the
  single biggest unknown right now.
- **Get it:** register at <https://devs.alerts.in.ua/>, request via
  `api@alerts.in.ua`.
- **How to hand it over:** do **not** commit it. Either
  (a) enter it yourself in the app on your test device, or
  (b) send it through a secure channel so I can test locally.
- **One open technical question a token resolves:** I made the status parser
  accept either a bare status string or a JSON envelope (`{"data": "NNN…"}`).
  Without a token I could not confirm which the API actually returns. Once you
  have one, hit Settings → **Test** — a non-empty status string means we're
  good; if it still shows nothing, that tells us the real envelope shape and it
  is a one-line fix.

## 2. On-device / emulator test — REQUIRED before release

I have no SailfishOS device or emulator here, so nothing below has been seen
running. Please install the RPM and confirm:

- [ ] App opens to the main page (no blank window)
- [ ] Map renders and colours the 27 oblasts
- [ ] Entering a valid token + **Test** reports success
- [ ] Selecting regions persists across app restarts
- [ ] A live (or simulated) alert triggers the tone + system notification
- [ ] The cover updates and the cover refresh action works
- [ ] All pages reachable: Settings, Regions, Region details, About, License,
      Privacy, Sound settings

## 3. Store screenshots — REQUIRED for the Jolla Store / Harbour listing

- 3–6 images, PNG/JPG, roughly 540×960, no personal data visible.
- Suggested shots: main page with a coloured map, an active-alert state, the
  region picker, the settings page, and the cover in the "alert" state.
- Put them in `docs/screenshots/` (I can wire the listing copy around them).

## 4. Store listing copy — REQUIRED for submission

Short description, detailed description, and a category for the store listing.
I can draft this from the README; you just need to confirm the wording and
pricing (free).

## 5. Verify the sound's exact title — NICE TO HAVE

The shipped tone is a CC0 Freesound recording (#263621). The in-app pages
cite it as **"Permission to panic"**; the older `sounds/` notes called it
"Alert/Alarm Sound". I aligned the repo to "Permission to panic" but could not
re-check the live Freesound page (the API is auth-gated). Please confirm the
canonical title/author on
<https://freesound.org/people/deleted_user_2906614/sounds/263621/> and I'll
make sure the credit matches exactly.

## 6. Replace the placeholder tone — OPTIONAL

`sounds/alert.wav` is currently a **generated sine-wave placeholder**. The
real recording is present as `sounds/alert_original.flac`. I could not convert
it because **ffmpeg is not available** in this sandbox. If you have ffmpeg:

```bash
cd sounds/ && ./convert_sounds.sh
```

That overwrites `alert.wav` with the real recording. Not a blocker (the
placeholder works and is correctly attributed), but nicer.

## 7. Distinct per-threat sounds — FUTURE (v0.2.0)

Out of scope for 0.1.0. When you want different tones per threat type, they
slot in via the `samples` map in `qml/components/AlertSound.qml`.

---

## Not needed (already handled — listed so you don't re-do it)

| Item | Status |
|---|---|
| Icon PNGs (86/108/128/172) | ✅ in the repo, generated from the map |
| RPM spec + OBS yaml + desktop file | ✅ correct; OBS build succeeds |
| C++ entry point / QML tree | ✅ builds and is structurally checked |
| Alert tone file | ✅ present (placeholder) + FLAC source |
| Token obfuscation + secure storage | ✅ implemented (see SECURITY_PLAN.md) |
| Harbour naming/packaging compliance | ✅ `harbour-` prefix, spec, icons |

## Explicitly deferred (documented, not forgotten)

- **Background monitoring** (alerts while the app is closed) — v0.2.0
- **Translations** (`.ts`/`.qm`) — UI is English + Ukrainian region names
- **Alert history** via the rate-limited region endpoint

---

*Keep this file up to date as items are cleared — cross the checkbox or move
the item down.*
