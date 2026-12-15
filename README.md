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

- 🚨 **Real-time Monitoring**: Active alerts from alerts.in.ua API
- 🗺️ **Interactive Map**: Color-coded Ukrainian regions by alert status
- 🔊 **Distinct Alert Sounds**: Different sounds for each threat type
- 📍 **Region Selection**: Monitor single or multiple oblasts/raions
- 🔔 **Push Notifications**: Instant alerts for selected regions
- 🌙 **Night Mode**: Configurable sound and notification settings
- 📱 **Sailfish Integration**: Cover UI, ambient indicators, swipe actions

## Alert Types Supported

- Air Raid Alerts (Повітряна тривога)
- Drone Threats
- Missile Threats (Ballistic, Cruise)
- Aircraft Activity (Tactical, Strategic, MiG-31K)
- Artillery Shelling
- Urban Fights
- Chemical/Nuclear Hazards
- Guided Aerial Bombs
- Air Defense Operations

## Requirements

- SailfishOS 4.0 or later
- API token from alerts.in.ua (free, register at https://devs.alerts.in.ua/)
- Internet connection for real-time updates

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

1. Open application
2. Go to Settings → API Configuration
3. Enter your API token from alerts.in.ua
4. Select regions you want to monitor
5. Configure sound preferences

### Getting API Token

1. Visit https://devs.alerts.in.ua/
2. Register for API access
3. Request API token via email (api@alerts.in.ua)
4. Enter token in app settings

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
Each threat type has a unique sound:
- Air Raid: Classic siren
- Drones: Buzzing alert
- Missiles: Urgent beeps
- Artillery: Rapid pattern
- Chemical/Nuclear: Hazard tone

Configure volume per type in Settings → Sounds

### Background Monitoring
- App monitors alerts even when closed
- Notifications appear for selected regions
- Configurable polling interval (30s - 5min)
- Battery-efficient design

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

### Running Tests

```bash
cd tests
python3 -m pytest
```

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

Currently supported:
- 🇺🇦 Ukrainian (UA)
- 🇬🇧 English (EN)

Help translate to more languages! See `resources/translations/README.md`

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
- Background service may be killed by system under memory pressure
- API rate limits may cause delayed updates during high alert activity

See [CHANGELOG.md](CHANGELOG.md) for version history and known bugs.

## Support

- **Issues**: GitHub Issues
- **API Support**: api@alerts.in.ua
- **General Questions**: GitHub Discussions

## Credits

- **API**: [alerts.in.ua](https://alerts.in.ua)
- **Alert Sounds**: Freesound.org - deleted_user_2906614 (CC0 License)
  - Source: https://freesound.org/people/deleted_user_2906614/sounds/263621/
- **Region geometry**: geoBoundaries (UKR/ADM1), ODbL 1.0, derived from OpenStreetMap
  — see `resources/map/README.md` for the map asset and its regeneration
- **Icons**: Material Icons (Apache 2.0)
- **Sounds**: Community contributed / Creative Commons
- **Original Concept**: alerts.in.ua team

## License

This project is licensed under the MIT License - see [LICENSE](LICENSE) file for details.

## Donations

Support this project:
- [alerts.in.ua support](https://alerts.in.ua/support)
- [GitHub Sponsors](#) (coming soon)

## Related Projects

- [alerts.in.ua](https://alerts.in.ua) - Original alert service
- [Diia](https://diia.gov.ua/) - Official Ukrainian government app
- [Air Alert](https://play.google.com/store/apps/details?id=com.airalert) - Another community alert app

---

**Stay safe! 🇺🇦**

*Last updated: December 2024*
