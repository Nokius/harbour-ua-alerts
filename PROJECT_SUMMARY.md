# UA-Alert Project - Planning Summary

## 📋 Project Overview

**UA-Alert** is a SailfishOS application that provides real-time air raid, missile, and drone alerts for Ukraine using the alerts.in.ua API. The app features acoustic alerts with distinct sounds per threat type, region selection, interactive map visualization, and SailfishOS integration.

---

## ✅ What's Been Completed

### Documentation
- ✅ **PLAN.md** - Comprehensive development plan with all features, architecture, and timeline
- ✅ **README.md** - User-facing documentation with features, installation, and usage
- ✅ **API_REFERENCE.md** - Complete API documentation with endpoints, examples, and UIDs
- ✅ **DISCLAIMER.md** - Critical safety disclaimers and legal notices
- ✅ **LICENSE** - MIT License with additional safety terms
- ✅ **CHANGELOG.md** - Change tracking template

### Project Structure
- ✅ Created directory structure for QML, Python API, services, storage, sounds
- ✅ `.gitignore` configured for SailfishOS/Python/QML development

### Core Components (Initial)
- ✅ **Python API Client** (`src/api/alerts_client.py`) - Full API integration with all endpoints
- ✅ **Main QML Application** (`src/qml/Main.qml`) - Application window structure
- ✅ **Main Page** (`src/qml/pages/MainPage.qml`) - Home page with alert list
- ✅ **About Page** (`src/qml/pages/AboutPage.qml`) - App info and disclaimers
- ✅ **Region Selection** (`src/qml/pages/RegionSelectPage.qml`) - Select oblasts to monitor
- ✅ **Settings Page** (`src/qml/pages/SettingsPage.qml`) - Configuration UI
- ✅ **Cover Page** (`src/qml/cover/CoverPage.qml`) - Sailfish cover UI

---

## 🎯 Key Features Planned

### Alert Monitoring
- Real-time polling of alerts.in.ua API (v1 and v2 endpoints)
- Support for all alert types: air raid, drones, missiles, artillery, etc.
- Alert levels: Red (serious), Yellow (warning), Partial
- Background monitoring service with configurable intervals

### Region Management
- All 31 Ukrainian oblasts/special status regions
- Support for raions and hromadas (future)
- Multi-select capability
- Search and filter functionality

### Acoustic Alerts
- Unique sounds per threat type:
  - Air raid: Classic siren
  - Drones: Buzzing alert
  - Missiles: Urgent beeps
  - Artillery: Rapid pattern
  - Chemical/Nuclear: Hazard tone
- Per-type volume control
- Night mode with reduced volume
- Vibration support

### Map Visualization
- Interactive Ukraine map
- Color-coded regions (red/yellow/green/gray)
- Tap for details
- Zoom and pan
- Legend

### SailfishOS Integration
- Cover UI showing active alerts
- Pull-down menus
- Swipe actions
- Ambient indicators
- System notifications
- Background service

---

## 📁 Project Structure

```
UA-Alert/
├── src/
│   ├── qml/
│   │   ├── Main.qml                    ✅ Main app window
│   │   ├── pages/
│   │   │   ├── MainPage.qml            ✅ Home page
│   │   │   ├── AboutPage.qml           ✅ About screen
│   │   │   ├── RegionSelectPage.qml    ✅ Region picker
│   │   │   ├── SettingsPage.qml        ✅ Settings UI
│   │   │   ├── MapPage.qml             ⏳ Map view (TODO)
│   │   │   ├── AlertListPage.qml       ⏳ Alert details (TODO)
│   │   │   └── SoundSettingsPage.qml   ⏳ Sound config (TODO)
│   │   ├── components/
│   │   │   ├── AlertBanner.qml         ⏳ Reusable components (TODO)
│   │   │   ├── AlertItem.qml           ⏳ (TODO)
│   │   │   ├── RegionItem.qml          ⏳ (TODO)
│   │   │   └── MapOverlay.qml          ⏳ (TODO)
│   │   └── cover/
│   │       └── CoverPage.qml           ✅ Cover UI
│   ├── api/
│   │   ├── alerts_client.py            ✅ API client
│   │   ├── models.py                   ⏳ Data models (TODO)
│   │   └── constants.py                ⏳ Constants (TODO)
│   ├── services/
│   │   ├── alert_monitor.py            ⏳ Background service (TODO)
│   │   └── sound_manager.py            ⏳ Sound manager (TODO)
│   ├── storage/
│   │   ├── database.py                 ⏳ SQLite layer (TODO)
│   │   └── settings.py                 ⏳ Settings manager (TODO)
│   └── sounds/
│       ├── air_raid.wav                ⏳ Sound files (TODO)
│       ├── drone.wav                   ⏳
│       ├── missile.wav                 ⏳
│       └── ...                         ⏳
├── resources/
│   ├── icons/                          ⏳ (TODO)
│   ├── map_data/                       ⏳ Ukraine map (TODO)
│   └── translations/
│       ├── ua.ts                       ⏳ Ukrainian (TODO)
│       └── en.ts                       ⏳ English (TODO)
├── packaging/
│   ├── ua-alert.pro                    ⏳ OBS build (TODO)
│   ├── ua-alert.yaml                   ⏳ OBS spec (TODO)
│   └── icons/                          ⏳ App icons (TODO)
├── tests/
│   ├── test_api.py                     ⏳ API tests (TODO)
│   └── test_models.py                  ⏳ Model tests (TODO)
├── PLAN.md                             ✅ Development plan
├── API_REFERENCE.md                    ✅ API docs
├── README.md                           ✅ User docs
├── DISCLAIMER.md                       ✅ Safety notices
├── LICENSE                             ✅ MIT License
├── CHANGELOG.md                        ✅ Version history
└── .gitignore                          ✅ Git ignore rules
```

**Legend**: ✅ Completed | ⏳ TODO

---

## 🔧 Technical Architecture

### API Integration
- **Base URL**: https://api.alerts.in.ua
- **Auth**: Bearer token (user-provided)
- **Endpoints**:
  - `/v2/iot/active_air_raid_alerts.json` - Status string with levels
  - `/v1/alerts/active.json` - Detailed alert objects
  - `/v1/regions/{uid}/alerts/month_ago.json` - History

### Data Flow
```
API → Python Client → QML Models → UI
              ↓
        SQLite Cache
              ↓
       Settings (GConf)
```

### Background Service
- Python daemon or systemd service
- Polls API every 30-300 seconds (configurable)
- Triggers system notifications
- Plays alert sounds
- Updates local database

---

## 📊 Development Phases

### Phase 1: Foundation (Week 1-2) ✅ COMPLETE
- Project setup ✅
- API client ✅
- Basic UI shell ✅
- Settings storage ⏳

### Phase 2: Core Features (Week 3-4)
- Map visualization
- Alert list with details
- Background monitoring service
- Sound playback
- System notifications

### Phase 3: Polish (Week 5-6)
- Cover UI enhancements
- Sound configuration
- Error handling
- Translations (UA/EN)
- Performance optimization

### Phase 4: Testing & Release (Week 7-8)
- Device testing
- Bug fixes
- OBS packaging
- Documentation
- Release to openrepos.net

---

## 🔑 Next Steps (Immediate)

1. **Complete Settings Storage**
   - Implement GConf-based settings
   - Store API token securely
   - Persist region selections

2. **Build Map Component**
   - Choose map library (Mapbox GL or custom)
   - Create Ukraine region geometries
   - Implement color-coding by alert status

3. **Implement Alert Monitor Service**
   - Background polling logic
   - State change detection
   - Notification triggering

4. **Add Sound System**
   - Source/create alert sounds
   - Implement playback with volume control
   - Test on real device

5. **Create Reusable Components**
   - AlertBanner
   - AlertItem
   - RegionItem
   - Loading states

6. **Add Translations**
   - Ukrainian (.ts files)
   - English (.ts files)
   - Implement language switching

---

## ⚠️ Important Considerations

### Safety & Legal
- Prominent disclaimers required
- Not a replacement for official alerts
- Clear attribution to alerts.in.ua
- MIT license with safety disclaimers

### Technical Challenges
- **Battery Life**: Background polling must be efficient
- **Map Performance**: Simplify geometries for mobile
- **API Rate Limits**: Implement caching and backoff
- **Sound Reliability**: Test on actual Sailfish devices

### User Experience
- Simple, intuitive interface
- Clear alert status at a glance
- Customizable notifications
- Respect battery and data usage

---

## 📞 Resources

### API & Documentation
- API Docs: https://devs.alerts.in.ua/
- API Contact: api@alerts.in.ua
- Full Location List: [Google Sheets](https://docs.google.com/spreadsheets/d/1XnTOzcPHd1LZUrarR1Fk43FUyl8Ae6a6M7pcwDRjNdA/edit)

### SailfishOS Development
- [SailfishOS Docs](https://sailfishos.org/develop/)
- [Silica Components](https://sailfishos.org/develop/docs/silica/)
- [OBS Build Service](https://build.merproject.org/)

### Design Assets
- [Material Icons](https://fonts.google.com/icons)
- Sound libraries: Freesound, BBC Sound Effects

---

## 🎯 Success Criteria

- ✅ All alert types detected and displayed
- ✅ < 2 second detection latency (after polling)
- ✅ < 5% daily battery impact
- ✅ Intuitive region selection
- ✅ Clear map visualization
- ✅ Reliable sound notifications
- ✅ Published on openrepos.net

---

## 📝 Notes

- **API Token**: Users must obtain their own token from alerts.in.ua
- **Translations**: Start with UA/EN, expand based on community help
- **Sounds**: Consider Creative Commons or custom creation
- **Testing**: Critical to test on real SailfishOS devices
- **Community**: Engage with SailfishOS and Ukrainian tech communities

---

**Status**: Planning Phase Complete ✅  
**Ready for**: Development Phase 2 - Core Features

*Last updated: December 14, 2024*
