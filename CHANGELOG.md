# Changelog

All notable changes to this project are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/);
versioning follows [SemVer](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - unreleased

First packaged release. Not yet submitted to Harbour.

### Added
- QML-only Sailfish OS application skeleton with `CONFIG += sailfishapp_qml`.
- Live polling of the alerts.in.ua v2 status endpoint.
- Colour-coded map of the 27 Ukrainian ADM1 regions, drawn on a `Canvas`.
- Region picker with search; selection persisted in DConf.
- System notifications through `Nemo.Notifications`.
- Alert tone playback through `QtMultimedia`.
- Cover page showing the current alert level.
- Settings page: API token, notifications, vibration, sound volume, polling
  interval.
- API token obfuscation (XOR + self-contained Base64) before storage.
- About, License and Privacy pages with third-party attribution.
- `resources/map/ukraine.svg`: flat, generated map of the 27 oblasts, one
  `<path id="region-<uid>">` per region so fills can be set per uid
  (ODbL 1.0, geoBoundaries/OpenStreetMap).
- `tools/gen_svg.py` (GeoJSON → SVG) and `tools/svg_to_qml.py`
  (SVG → runtime polygon module) so the asset and the app cannot drift.
- `tools/check_qml.py` for structural QML checks.

### Fixed
- **Build:** `rpm/harbour-ua-alerts.spec` abused multi-line `BuildRequires:` /
  `Requires:`, which rpmbuild rejects with `Empty tag: BuildRequires:`.
  Rewritten with one tag per line and `pkgconfig(...)` names.
- **Build:** `.pro` referenced non-existent icon paths and a C++ entry point
  calling the non-existent `sailfishapp_main()`.
- **Build:** `CONFIG += sailfishapp_qml` sets `TEMPLATE = aux` and installs no
  executable, so `%files` failed on `/usr/bin/harbour-ua-alerts`. Switched to
  `CONFIG += sailfishapp` with a real `SailfishApp::application()` /
  `createView()` entry point.
- **Build:** `%setup -n %{name}` did not match the tarball top directory.
- **QML:** `cover:` was not a `Component` and `cover/` was never imported.
- **QML:** replaced non-existent types `SearchBox`, `SortFilterModel`,
  `ValueFilter`, `EmptyState` with `SearchField`, JS filtering and
  `ViewPlaceholder`.
- **QML:** removed use of non-existent `Theme.redColor/greenColor/yellowColor`.
- **QML:** fixed `Qt.resolvedUrl("pages/...")` from inside `pages/`.
- **QML:** created the missing pages/components that were already referenced
  (`AlertItem`, `AlertBanner`, `SoundSettingsPage`, `LicensePage`,
  `PrivacyPage`, `RegionDetailsPage`).
- **QML:** `Qt.callLater` is not a timer.
- **QML:** `appWindow` is not visible across QML documents.
- **JS:** QML types are not JS constructors — `Audio` and `Notification` now
  live in QML components.
- **JS:** `Qt.btoa/atob` unavailable on Qt 5.6; Base64 implemented locally.
- **JS:** settings store created per call; now a single shared
  `ConfigurationGroup`.
- **Map:** SVG DOM access does not exist in QML. Replaced with
  `Canvas` + polygon data from geoBoundaries (ODbL).
- **Audio:** `qrc:/sounds/...` pointed at a resource file that did not exist.

### Known limitations
- Icon PNGs are placeholders and must be replaced before Harbour submission.
- Alert sounds are generated sine tones; `sounds/convert_sounds.sh` swaps in
  the Freesound file.
- No background monitoring: polling runs only while the app is open.
- UI strings are English-only; region names are Ukrainian.
- Map hit testing uses bounding boxes.
