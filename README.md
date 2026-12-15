# harbour-ua-alerts

**Air Raid Alert Application for SailfishOS**

Real-time alerts for drone, missile, and air raid threats across Ukraine territories.

![Version](https://img.shields.io/badge/version-0.1.0-blue)
![Platform](https://img.shields.io/badge/platform-SailfishOS-green)
![License](https://img.shields.io/badge/license-MIT-lightgrey)
![Harbour](https://img.shields.io/badge/Harbour-compliant-orange)

## ⚠️ Important Disclaimer

**This application is a SUPPLEMENTARY tool and should NOT be considered a primary or official alert system.**

- Always follow official Ukrainian government alerts
- This app may have delays or technical issues  
- Do not rely solely on this application for safety
- Keep official alerts.in.ua app or other official channels active
- This is a community project, not an official government application

## Features

- 🚨 **Real-time Monitoring**: Polls the alerts.in.ua API while the app is open
- 🗺️ **Interactive Map**: Colour-coded Ukrainian oblasts by alert status
- 🔊 **Alert Sound**: A distinct tone on new/changed alerts (single tone in v0.1.0)
- 📍 **Region Selection**: Monitor a single oblast or several at once
- 🔔 **System Notifications**: Alert banners for new alerts in your regions
- ⚙️ **Configurable**: Sound, notifications, vibration and polling interval
- 📱 **Sailfish Integration**: Live cover that reflects the current alert level

## What the app shows

Version 0.1.0 reads the overall **regional alert level** (red / yellow /
partial / clear) for each oblast you monitor, and raises a tone and notification
when a monitored region enters alert. A per-threat-type breakdown (drones,
missiles, artillery, urban fighting, …) is available from the alerts.in.ua
detailed API and is planned for a later release.

## Requirements

- SailfishOS 4.0 or later
- API token from alerts.in.ua (free, register at https://devs.alerts.in.ua/)
- Internet connection for real-time updates

The app also has a slot for a bundled fallback token (stored obfuscated). It
is currently a placeholder, so for now each user enters their own token in
Settings; the slot activates once a value is supplied.

## Installation

### From Harbour/Jolla Store (Recommended)
```
# Once published
jolla-store install harbour-ua-alerts
```

### From openrepos.net
```
# Add repository
ssu ar <repository-url>

# Install package
pkcon install harbour-ua-alerts
```

### Manual Installation
```bash
# Download RPM package
# Transfer to device
# Install via SSH
 devel-su
 rpm -i harbour-ua-alerts-*.rpm
```

## Configuration

### First Launch

1. Open the application
2. Go to Settings → API access and enter your alerts.in.ua API token
3. Select the regions you want to monitor (Settings → Regions)
4. Configure sound and notification preferences

### Getting an API Token

1. Visit https://devs.alerts.in.ua/
2. Register for API access
3. Request an API token via email (api@alerts.in.ua)
4. Enter the token in the app settings

## Usage

### Map View (Home)
- View all Ukrainian regions with color-coded alert status
- **Red**: Active alert (red level)
- **Yellow**: Active alert (yellow level)
- **Green**: No alert
- **Gray**: No data
- Tap region for details

### Region Selection
- Select/deselect oblasts, raions, hromadas
- Use search for quick finding
- Select all/none for bulk operations
- Your selections are saved automatically

### Alert Sounds
Version 0.1.0 plays one alert tone (a CC0 recording from Freesound.org) for
every threat type, and the system notification carries the same tone so it is
heard even when the app is in the background. Distinct per-threat sounds are
planned for a later release.

Adjust volume and the on/off switch in **Settings → Alert sounds**.

### Monitoring
- The app polls the API while it is open; the cover stays live in the background
- Notifications and the alert tone fire for new alerts in your regions
- Polling interval is configurable (30 s to 10 min)
- A background service (alerts while the app is closed) is planned for v0.2.0

## Project Structure

```
harbour-ua-alerts/
├── harbour-ua-alerts.pro        # qmake project (CONFIG += sailfishapp)
├── src/harbour-ua-alerts.cpp    # main(): SailfishApp::application/createView
├── harbour-ua-alerts.yaml       # OBS build description
├── harbour-ua-alerts.desktop    # desktop entry
├── qml/
│   ├── harbour-ua-alerts.qml    # application window + cover wiring
│   ├── pages/                   # MainPage, RegionSelect, RegionDetails,
│   │                            # Settings, SoundSettings, About, License, Privacy
│   ├── components/              # UkraineMap, AlertItem, AlertBanner,
│   │                            # AlertSound, AlertNotifier
│   ├── cover/CoverPage.qml
│   └── js/                      # API, Settings, Token, Colors, UkraineRegions
├── sounds/                      # alert WAV files + attribution
├── icons/                       # 86 / 108 / 128 / 172 px app icons
├── rpm/                         # spec + changes
├── resources/map/ukraine.svg    # canonical colour-able oblast map
├── tools/                       # gen_svg.py, svg_to_qml.py, check_qml.py
└── BUILD_REPORT.md              # build failure analysis + code audit
```

## Map data

`resources/map/ukraine.svg` is a flat, generated map where every oblast is a
single `<path>` with `id="region-<uid>"` and `data-uid`, so regions can be
coloured by uid. It is produced from geoBoundaries boundaries and is the source
from which the runtime geometry (`qml/js/UkraineRegions.js`) is derived.

See [resources/map/README.md](resources/map/README.md) for the SVG contract,
the regeneration commands and the licence (ODbL 1.0).

## Development

### Prerequisites

- SailfishOS SDK (latest version)
- Qt 5.6+
- Sailfish IDE (Qt Creator based)
- OBS (Open Build Service) account
- Sailfish OS device or emulator

### Building from Source

```bash
# Clone repository
git clone https://github.com/Nokius/harbour-ua-alerts.git
cd harbour-ua-alerts

# Open in Sailfish IDE
# File -> Open Project -> Select harbour-ua-alerts.pro

# Build and run on emulator or device
# IDE will handle build engine and deployment
```

### Building RPM Package

```bash
# Using sfdk command line
sfdk build

# Or using OBS
# Upload to OBS and build for all targets
```

### Checking

```bash
python3 tools/check_qml.py    # structural QML checks
python3 tools/check_spec.py   # RPM spec sanity
```

There is no automated test suite yet; on-device testing is tracked in
[YOU_NEED_TO_PROVIDE.md](YOU_NEED_TO_PROVIDE.md).

## Contributing

Contributions welcome! Areas needing help:

- 🎨 UI/UX improvements
- 🔊 Sound design
- 🌍 Translations (currently EN/UA)
- 🗺️ Map visualization
- 🧪 Testing on devices
- 📝 Documentation

### How to Contribute

1. Fork the repository
2. Create feature branch
3. Make changes
4. Test thoroughly
5. Submit pull request

## Translations

The interface is in **English**; region names are shown in Ukrainian.
Compiled `.ts`/`.qm` translation files are not present yet — that is planned.

## Privacy

- No user tracking or analytics
- No location data collection
- No personal data stored or transmitted
- All data stays on device
- Open source codebase

## Technical Details

- **API**: alerts.in.ua v2
- **Framework**: Sailfish Silica, QtQuick
- **Polling Interval**: Configurable (30s - 5min default)
- **Battery Impact**: < 5% daily (estimated)
- **Storage**: ~5MB (app + cache)
- **Languages**: QML, JavaScript
- **Harbour Compliant**: Yes (uses only allowed APIs)

## Known Issues

- Map rendering may be slow on older devices
- The app only updates while it is open (no background service yet — see
  YOU_NEED_TO_PROVIDE.md); the cover stays live, but a closed app will not poll
- API rate limits may cause delayed updates during high alert activity

See [CHANGELOG.md](CHANGELOG.md) for version history and known bugs.

## Support

- **Issues**: GitHub Issues
- **API Support**: api@alerts.in.ua
- **General Questions**: GitHub Discussions

## Credits

- **Alert data**: [alerts.in.ua](https://alerts.in.ua) API
- **Alert sound**: "Permission to panic" by deleted_user_2906614, Freesound.org,
  CC0 1.0 — https://freesound.org/people/deleted_user_2906614/sounds/263621/
- **Region geometry**: geoBoundaries (UKR/ADM1), ODbL 1.0, derived from
  OpenStreetMap — see `resources/map/README.md`
- **Icons**: generated from the map geometry (`tools/gen_icons.py`)

## License

This project is licensed under the MIT License - see [LICENSE](LICENSE) file for details.

## Donations

If you find this useful, please consider supporting the alert data provider:
- [alerts.in.ua support](https://alerts.in.ua/support)

## Related Projects

- [alerts.in.ua](https://alerts.in.ua) - Original alert service
- [Diia](https://diia.gov.ua/) - Official Ukrainian government app
- [Air Alert](https://play.google.com/store/apps/details?id=com.airalert) - Another community alert app

---

**Stay safe! 🇺🇦**

*Last updated: December 2026*
