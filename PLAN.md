# harbor-ua-alerts - SailfishOS Air Raid Alert Application

## Project Plan (Updated for SailfishOS/Harbour Compliance)

### Overview
Native SailfishOS application providing real-time air raid, missile, and drone alerts for Ukraine territories using the alerts.in.ua API. Features acoustic alerts with distinct sounds per threat type, region selection, interactive map visualization, and full Harbour compliance.

**Project Name**: harbor-ua-alerts  
**Package Name**: harbour-ua-alerts  
**Target**: SailfishOS 4.0+  
**Repository**: Harbour (Jolla Store)

---

## 1. Core Features

### 1.1 Alert Monitoring
- **Real-time monitoring** of active alerts across Ukraine
- **Support for all alert types**:
  - Air raid alerts (повітряна тривога)
  - Artillery shelling
  - Urban fights
  - Chemical hazards
  - Nuclear hazards
  - Drone threats
  - Missile threats (ballistic, cruise)
  - Aircraft activity (tactical, strategic, MiG-31K)
  - Guided aerial bombs
  - Air defense operations

### 1.2 Region Selection
- **Single or multiple region selection** from all Ukrainian oblasts, raions, and hromadas
- Support for all 27 oblasts + Crimea + Sevastopol + Kyiv (31 total oblasts with special status cities)
- **User preferences storage** using Nemo Configuration (DConf)
- Quick select/deselect all functionality

### 1.3 Acoustic Alerts
- **Distinct sounds for different alert types**:
  - Air raid: Classic air raid siren
  - Drone threat: Buzzing/alert tone
  - Missile threat: Urgent warning beep sequence
  - Artillery shelling: Rapid alert pattern
  - Chemical/Nuclear: Special hazard tone
  - Urban fights: Alert pattern
- **Configurable volume** per alert type
- **Silence/vibrate options**
- **Alert priority levels** (red/yellow) with different sounds

### 1.4 Map Visualization
- **Interactive map of Ukraine** showing:
  - All oblasts with color-coded alert status
  - Red: Active alert (red level)
  - Yellow: Active alert (yellow level/partial)
  - Green: No alert
  - Gray: No data
- **Tap regions** to see detailed alert information
- **Zoom and pan** functionality
- **Legend** showing alert level meanings

### 1.5 About Page
- Application information
- API attribution (alerts.in.ua)
- Disclaimer (critical safety information)
- Version information
- Support links
- License information

---

## 2. SailfishOS Technical Architecture

### 2.1 Technology Stack
- **Platform**: SailfishOS (Mer/Nemo)
- **Primary Language**: QML + JavaScript (Harbour compliant)
- **Backend Services**: Python 3 (allowed API)
- **Storage**: 
  - Nemo Configuration (DConf) for settings
  - SQLite for local data
- **Audio**: PulseAudio/ALSA via QML Multimedia
- **Maps**: `Canvas` rendering of projected geoBoundaries polygons (Qt 5.6 compatible)
- **Notifications**: Nemo Notifications QML Plugin

### 2.2 Harbour Compliance
**Allowed APIs** (per Harbour guidelines):
- ✅ Qt 5 (QtQuick, QtQuick.Controls, QtMultimedia)
- ✅ Sailfish Silica components
- ✅ Nemo Configuration (DConf)
- ✅ Nemo Notifications
- ✅ Nemo DBus
- ✅ Python 3 (limited, allowed APIs only)
- ✅ SQLite
- ✅ QtLocation (if needed for maps)

**Permissions Required**:
- `INTERNET` - API access
- `NOTIFY` - User notifications
- `AUDIO_PLAYBACK` - Alert sounds
- `RUN_ON_BACKGROUND` - Background monitoring (if implemented)

**Restrictions**:
- ❌ No private/system APIs
- ❌ No root access
- ❌ No hardware access beyond allowed
- ❌ All external connections must use allowed APIs

### 2.3 Project Structure (as implemented)

```
harbour-ua-alerts/
├── harbour-ua-alerts.pro          # qmake project, CONFIG += sailfishapp_qml
├── harbour-ua-alerts.yaml         # OBS build description
├── harbour-ua-alerts.desktop      # Desktop entry
├── icons/
│   ├── 86x86/harbour-ua-alerts.png
│   ├── 108x108/harbour-ua-alerts.png
│   ├── 128x128/harbour-ua-alerts.png
│   ├── 172x172/harbour-ua-alerts.png
│   └── harbour-ua-alerts.svg      # source artwork
├── src/
│   └── harbour-ua-alerts.cpp      # main(): SailfishApp::application/createView
├── qml/
│   ├── harbour-ua-alerts.qml      # ApplicationWindow, ConfigurationGroup, cover wiring
│   ├── cover/CoverPage.qml        # Cover: current alert level
│   ├── pages/
│   │   ├── MainPage.qml           # Map + active alerts + polling timer
│   │   ├── RegionSelectPage.qml   # Multi-select with search
│   │   ├── RegionDetailsPage.qml  # Single region
│   │   ├── SettingsPage.qml       # Token, notifications, interval
│   │   ├── SoundSettingsPage.qml  # Volume + per-slot sound test
│   │   ├── AboutPage.qml          # Attribution and disclaimer
│   │   ├── LicensePage.qml
│   │   └── PrivacyPage.qml
│   ├── components/
│   │   ├── UkraineMap.qml         # Canvas-drawn oblast map
│   │   ├── AlertItem.qml
│   │   ├── AlertBanner.qml
│   │   ├── AlertSound.qml         # owns the Audio object
│   │   └── AlertNotifier.qml      # owns the Notification object
│   └── js/
│       ├── API.js                 # alerts.in.ua client + region table
│       ├── SettingsManager.js     # DConf-backed settings
│       ├── TokenManager.js        # obfuscation + local Base64
│       ├── Colors.js              # status palette
│       └── UkraineRegions.js      # GENERATED from the SVG (ODbL)
├── sounds/
│   ├── air_raid.wav               # installed to /usr/share/harbour-ua-alerts/sounds
│   ├── drone.wav
│   ├── missile.wav
│   ├── artillery.wav
│   ├── notification.wav
│   ├── alert_original.flac        # source recording (CC0)
│   ├── convert_sounds.sh
│   ├── ATTRIBUTION.md
│   └── README.md
├── rpm/
│   ├── harbour-ua-alerts.spec     # one BuildRequires per line
│   └── harbour-ua-alerts.changes
├── resources/
│   └── map/
│       ├── ukraine.svg            # generated, one <path> per oblast (ODbL)
│       └── README.md              # SVG contract + regeneration
├── tools/
│   ├── gen_svg.py                 # GeoJSON -> resources/map/ukraine.svg
│   ├── svg_to_qml.py              # SVG -> qml/js/UkraineRegions.js
│   ├── check_qml.py               # structural QML checks
│   ├── check_spec.py              # catches empty rpm tags
│   └── alerts_client.py           # reference Python client (not shipped)
├── BUILD_REPORT.md                # build failure analysis + code audit
├── .gitignore
├── README.md
├── PLAN.md
├── API_REFERENCE.md
├── SECURITY_PLAN.md
├── ALERT_SOUND_ARCHITECTURE.md
├── DEPLOYMENT.md
├── ASSETS_NEEDED.md
├── CHANGELOG.md
├── LICENSE
└── DISCLAIMER.md
```

Removed during the 0.1.0 cleanup: the hand-written `launcher` script (`sailfishapp_qml` generates it), the Wikimedia
SVG map (unusable for per-region colouring), and `resources/` (no `.qrc`).
harbour-ua-alerts/
├── harbour-ua-alerts.pro          # Main .pro file
├── harbour-ua-alerts.yaml         # OBS build spec
├── harbour-ua-alerts.desktop      # Desktop entry
├── icons/
│   ├── harbour-ua-alerts.png      # 86x86 app icon
│   ├── harbour-ua-alerts-cover.png  # Cover icon
│   └── harbour-ua-alerts-launcher.png  # Launcher icon
├── qml/
│   ├── harbour-ua-alerts.qml      # Main QML file (libsailfishapp)
│   ├── cover/
│   │   └── Cover.qml              # Cover UI
│   ├── pages/
│   │   ├── MainPage.qml           # Home page with alerts
│   │   ├── MapPage.qml            # Map visualization
│   │   ├── RegionSelectPage.qml   # Region selection
│   │   ├── AlertDetailsPage.qml   # Alert details
│   │   ├── SettingsPage.qml       # Settings (DConf)
│   │   └── AboutPage.qml          # About page
│   ├── components/
│   │   ├── AlertBanner.qml        # Alert notification banner
│   │   ├── AlertItem.qml          # Alert list item
│   │   ├── RegionItem.qml         # Region list item
│   │   ├── MapRegion.qml          # Map region component
│   │   └── LoadingIndicator.qml   # Loading state
│   └── js/
│       ├── API.js                 # API client (JS version)
│       ├── Models.js              # Data models
│       ├── Constants.js           # Location UIDs, endpoints
│       └── SoundManager.js        # Sound playback
├── src/
│   ├── harbour-ua-alerts.cpp      # Main C++ entry (libsailfishapp)
│   ├── api/
│   │   ├── alertsclient.py        # Python API client (optional)
│   │   └── models.py              # Python models (if needed)
│   └── services/
│       └── monitor.py             # Background monitor service
├── sounds/
│   ├── air_raid.wav               # Alert sounds
│   ├── drone.wav
│   ├── missile.wav
│   ├── artillery.wav
│   ├── chemical.wav
│   └── notification.wav
├── resources/
│   ├── map/
│   │   └── ukraine_regions.svg    # SVG map of Ukraine
│   ├── translations/
│   │   ├── harbour-ua-alerts.ts   # Translation source
│   │   ├── harbour-ua-alerts-uk.ts  # Ukrainian
│   │   └── harbour-ua-alerts-en.ts  # English
│   └── qml.qrc                    # Qt resource file
├── rpm/
│   ├── harbour-ua-alerts.spec     # RPM spec file
│   └── harbour-ua-alerts.changes  # Changelog
├── tests/
│   └── manual/                    # Manual test cases
├── .gitignore
├── README.md
├── PLAN.md                        # This file
├── API_REFERENCE.md
├── CHANGELOG.md
├── LICENSE
├── DISCLAIMER.md
└── harbour-ua-alerts.png          # App icon (duplicate for OBS)
```

### 2.4 API Integration

#### Endpoints Used:
1. **`/v2/iot/active_air_raid_alerts.json`** - Get all active alerts with levels
   - Returns string where each character position = region UID
   - Characters: N (no alert), R (red), Y (yellow), P (partial), ' ' (no data)
   
2. **`/v1/alerts/active.json`** - Get detailed active alerts
   - Returns JSON with full alert details including threats
   
3. **`/v1/regions/{uid}/alerts/month_ago.json`** - Historical data (optional, rate limited)
   - For alert history view

#### Authentication:
- Requires API token from alerts.in.ua
- Token stored securely in DConf (encrypted if possible)
- Header: `Authorization: Bearer <token>`

#### Polling Strategy:
- **Active monitoring**: Every 30-60 seconds when app is running
- **Background service**: Every 2-5 minutes (battery consideration, requires permission)
- **Exponential backoff** on API errors
- **Respect rate limits**: 2 requests/minute for history endpoints

---

## 3. Data Models

### 3.1 Alert Model (QML)
```javascript
QtObject {
    property int id
    property string location_title
    property string location_title_en
    property string location_type  // oblast|raion|city|hromada
    property string location_uid
    property string location_oblast
    property string location_raion
    property date started_at
    property date finished_at  // null if active
    property date updated_at
    property string alert_type  // air_raid|artillery_shelling|...
    property string alert_level  // red|yellow
    property string notes
    property var threats: []  // Array of Threat objects
}
```

### 3.2 Threat Model (QML)
```javascript
QtObject {
    property int id
    property string threat_type  // drones|missiles|aircraft|etc
    property string level  // red|yellow
    property date started_at
    property date finished_at  // null if active
    property string source_message
}
```

### 3.3 Region Model (QML)
```javascript
QtObject {
    property string uid
    property string title
    property string title_en
    property string type
    property string oblast_uid  // parent
    property string alert_status  // N|R|Y|P
    property bool selected  // user preference
}
```

---

## 4. UI/UX Design (Sailfish Silica)

### 4.1 Main Pages

#### MainPage (Home)
- **PullDownMenu**: Settings, Region Selection, About, Refresh
- **PageHeader**: "UA-Alert" with active alert count
- **AlertBanner**: Shows highest alert level (collapsible)
- **MapPreview**: Simplified map overview (or link to full map)
- **AlertList**: Active alerts for selected regions
- **EmptyState**: "All Clear" when no alerts
- **PullToRefresh**: Manual refresh

#### MapPage
- **Full-screen map**: SVG-based Ukraine map
- **Interactive regions**: Tap to see details
- **Color coding**: Red/Yellow/Green/Gray
- **Legend**: Alert level meanings
- **Zoom/Pan**: Standard Silica gestures

#### RegionSelectPage
- **SearchBox**: Filter regions
- **ListView**: All oblasts with checkboxes
- **SectionHeader**: Grouped by type (oblast/city)
- **PullDownMenu**: Select All, Deselect All
- **Counter**: Shows selected count

#### AlertDetailsPage
- **Alert details**: Full information
- **Threats list**: Individual threats
- **Timeline**: Alert duration
- **Source notes**: Official messages

#### SettingsPage
- **TextField**: API token input
- **TextSwitch**: Enable/disable notifications
- **TextSwitch**: Enable/disable sounds
- **Slider**: Master volume
- **ValueButton**: Sound configuration
- **TextSwitch**: Background monitoring
- **ValueButton**: Update interval

#### AboutPage
- **App info**: Version, description
- **Disclaimer**: Critical safety notice (prominent)
- **Attribution**: alerts.in.ua
- **Links**: GitHub, API docs, support
- **License**: MIT

### 4.2 Sailfish-Specific Features
- **Cover UI**: Show active alert count and status
- **Ambient indicator**: LED/notification when alerts active
- **Swipe actions**: On alert items (acknowledge, mute)
- **Pull-to-refresh**: Manual refresh on all pages
- **Silent mode integration**: Respect system profiles
- **Device profiles**: Different behavior for Silent/Vibrate/Normal

---

## 5. Sound Design

### 5.1 Alert Sounds
Each alert type gets a unique, recognizable sound:

| Alert Type | Sound Profile | Priority |
|------------|---------------|----------|
| Air Raid | Classic siren (rising/falling tone) | Critical |
| Ballistic Missiles | Urgent rapid beeps | Critical |
| Cruise Missiles | Rising alert tone | Critical |
| Drones | Buzzing + alert pattern | High |
| MiG-31K Departure | Jet flyby + alert | High |
| Artillery Shelling | Rapid staccato pattern | High |
| Urban Fights | Alert pattern | Medium |
| Chemical/Nuclear | Special hazard tone (yelp) | Critical |
| Air Defense | Positive confirmation tone | Low |

**Sound Requirements**:
- Format: WAV or OGG (Harbour compliant)
- Duration: 2-5 seconds (loopable for critical alerts)
- Volume: Normalized to -6dB
- Licensing: Creative Commons or custom created

### 5.2 Sound Configuration
- Per-alert-type volume control
- Master mute switch
- Vibration toggle
- "Night mode" with reduced volume
- Test sound button for each type

---

## 6. Background Service

### 6.1 Alert Monitor Service
**Implementation Options**:
1. **Python service** (allowed API, simpler)
2. **Qt service** (C++, more control)
3. **Timer-based** (within app, no background permission)

**Recommended**: Python service with DConf integration

```python
# Background monitor service
- Poll API at configurable intervals
- Detect new alerts (compare with previous state)
- Trigger notifications for selected regions
- Play appropriate sounds (if enabled)
- Update local database
- Handle network errors gracefully
- Respect battery saver modes
```

### 6.2 Notification System
- **System notifications** for new alerts in selected regions
- **Persistent notification** when any alert is active
- **Notification actions**: View details, Mute, Open app
- **Grouping**: Group by region or alert type
- **Priority**: High priority for critical alerts
- **Category**: Use Nemo Notifications categories

---

## 7. Storage

### 7.1 Configuration (Nemo DConf)
```qml
import Nemo.Configuration 1.0

ConfigurationGroup {
    id: settings
    location: "/harbour/ua-alerts/"
    
    // API
    property string apiToken
    property int pollingInterval: 60
    
    // Notifications
    property bool notificationsEnabled: true
    property bool soundEnabled: true
    property bool vibrationEnabled: true
    property int masterVolume: 80
    
    // Regions
    property var selectedRegions: []
    
    // Advanced
    property bool backgroundMonitoring: true
    property bool nightMode: false
    property string nightModeStart: "22:00"
    property string nightModeEnd: "07:00"
}
```

### 7.2 SQLite Database
```sql
-- Selected regions
CREATE TABLE IF NOT EXISTS user_regions (
    uid TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    type TEXT,
    selected INTEGER DEFAULT 1
);

-- Alert history (cached)
CREATE TABLE IF NOT EXISTS alerts (
    id INTEGER PRIMARY KEY,
    location_uid TEXT,
    alert_type TEXT,
    alert_level TEXT,
    started_at DATETIME,
    finished_at DATETIME,
    notes TEXT,
    cached_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_alerts_location ON alerts(location_uid);
CREATE INDEX IF NOT EXISTS idx_alerts_active ON alerts(finished_at) WHERE finished_at IS NULL;
```

---

## 8. Security & Privacy (Harbour Compliant)

### 8.1 API Token Security
- Store token in DConf (user's home directory)
- Never log or display full token
- Allow user to input their own token
- Provide instructions for obtaining token
- No token transmission to third parties

### 8.2 Privacy Considerations
- No user tracking or analytics
- No location data collection
- No personal data stored or transmitted
- All data stays on device
- Open source codebase (Harbour requirement)
- No external SDKs or tracking libraries

### 8.3 Harbour Compliance Checklist
- ✅ Uses only allowed APIs (Silica, Qt, Nemo)
- ✅ No private/system API calls
- ✅ Proper icon sizes (86x86, 172x172)
- ✅ Desktop entry file
- ✅ Proper package naming (harbour- prefix)
- ✅ RPM spec file
- ✅ OBS build configuration
- ✅ Signed packages (for Harbour submission)
- ✅ No copyright violations
- ✅ Proper licensing (MIT compatible)

---

## 9. Development Phases

### Phase 1: Foundation (Week 1-2)
- [x] Project setup and structure
- [x] API client implementation (Python/JS)
- [x] Data models
- [ ] Basic UI shell with libsailfishapp
- [ ] Region selection page
- [ ] Settings storage (DConf)
- [ ] Harbour compliance review

### Phase 2: Core Features (Week 3-4)
- [ ] Map visualization (SVG-based)
- [ ] Alert list page
- [ ] Background monitoring service
- [ ] System notifications (Nemo)
- [ ] Sound playback system
- [ ] Alert sounds integration
- [ ] Cover UI

### Phase 3: Polish (Week 5-6)
- [ ] All pages complete
- [ ] Sound configuration UI
- [ ] Error handling
- [ ] Performance optimization
- [ ] Translations (Ukrainian, English)
- [ ] Harbour validator testing
- [ ] Device testing

### Phase 4: Testing & Release (Week 7-8)
- [ ] Comprehensive testing
- [ ] Bug fixes
- [ ] Harbour submission
- [ ] Documentation finalization
- [ ] Release to Harbour/Jolla Store
- [ ] openrepos.net mirror

---

## 10. Dependencies

### System Libraries (OBS)
```yaml
BuildRequires:
  - sailfish-components-webview-devel
  - sailfish-silica-devel
  - qt5-qtdeclarative-devel
  - qt5-qtmultimedia-devel
  - nemo-configuration-devel
  - nemo-notifications-devel
  - python3
  - sqlite-devel
```

### QML Imports
```qml
import QtQuick 2.6
import QtQuick.Controls 2.0
import QtMultimedia 5.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import Nemo.Notifications 1.0
import Nemo.DBus 2.0
```

### External Libraries
- None (Harbour restriction - must use system libraries only)

---

## 11. Risks & Mitigations

### Technical Risks
1. **API rate limiting**: Implement caching and respect limits
2. **Battery drain**: Optimize polling, efficient background service
3. **Map performance**: Use simplified SVG, lazy loading
4. **Sound reliability**: Test on real devices, fallback mechanisms
5. **Harbour rejection**: Pre-validate with RPM validator, use only allowed APIs

### Non-Technical Risks
1. **API availability**: Cache last known state, graceful degradation
2. **Legal/disclaimer**: Clear disclaimers, not a replacement for official alerts
3. **User safety**: Prominent warnings about critical nature
4. **Harbour approval**: Follow guidelines strictly, respond to QA feedback

---

## 12. Success Metrics

- **Functional**: All alert types detected and notified
- **Performance**: < 2 second alert detection latency (after polling)
- **Battery**: < 5% daily battery impact with background service
- **Usability**: Intuitive region selection, clear map visualization
- **Reliability**: 99% uptime for alert monitoring
- **Harbour**: Pass validation, approved for Jolla Store

---

## 13. Harbour Submission Process

### Pre-Submission
1. Run RPM validator: `sfdk validate`
2. Fix all warnings/errors
3. Test on real device
4. Ensure all icons are correct sizes
5. Verify desktop entry
6. Check allowed APIs list

### Submission
1. Create Harbour account
2. Submit RPM package
3. Fill app description (EN/UA)
4. Set pricing (free)
5. Upload screenshots
6. Wait for QA review

### Post-Approval
1. Monitor downloads/reviews
2. Respond to user feedback
3. Release updates as needed
4. Maintain Harbour dashboard

---

## 14. Future Enhancements (Post-Harbour)

- Widgets for home screen
- Alert statistics and charts
- Export alert history
- Multiple language support (beyond UA/EN)
- Integration with other alert sources
- Geofencing (auto-select regions based on location)
- Emergency contact integration
- Smartwatch companion (if Sailfish OS supports)

---

## 15. Important Disclaimers

**This application is a supplementary tool and should NOT be considered a primary or official alert system.**

- Always follow official Ukrainian government alerts
- This app may have delays or technical issues
- Do not rely solely on this application for safety
- Keep official alerts.in.ua app or other official channels active
- Report any discrepancies to authorities, not app developers

**Harbour Disclaimer**: This application is provided "as is" without warranty. See DISCLAIMER.md for complete safety information.

---

## 16. Getting API Access

Developers need to:
1. Visit https://devs.alerts.in.ua/
2. Register for API access
3. Obtain API token
4. Include token in app settings for users to configure
5. Comply with alerts.in.ua terms of service

---

## 17. License & Attribution

- **License**: MIT License (Harbour compatible)
- **API Attribution**: "Powered by alerts.in.ua API"
- **Data Source**: alerts.in.ua
- **Icons**: Sailfish OS platform icons (allowed)
- **Sounds**: Creative Commons or custom created

**Harbour Requirements**:
- Include LICENSE file in package
- Include third-party attributions
- Maintain copyright notices
- Provide source code access

---

## 18. Build & Packaging

### OBS Configuration
```yaml
Name: harbour-ua-alerts
Summary: Air raid alerts for Ukraine
Version: 0.1.0
Release: 1
Group: Qt/Qt
URL: https://github.com/Nokius/harbour-ua-alerts
License: MIT
Sources:
  - .
Configure: true
Builder: qmake
```

### RPM Spec File
- Proper harbour- prefix
- Correct file permissions
- Icon installations
- Desktop entry
- DConf defaults

---

*This plan is a living document and should be updated as development progresses. Last updated: December 2024*
