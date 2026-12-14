# harbour-ua-alerts - Assets & Resources Needed

## 📋 What You Need to Provide

This document lists all assets, resources, and decisions needed from your side to complete harbour-ua-alerts for release.

---

## ✅ Already Provided

- ✅ Sound attribution (Freesound.org #263621)
- ✅ Map source (Wikimedia Commons)
- ✅ Project vision and requirements
- ✅ API endpoint (alerts.in.ua)

---

## ⏳ Critical Assets Needed (Required for Release)

### 1. Icon PNG Files 🎨

**Status**: Placeholder SVGs created, need PNG conversion

**What's Needed**:
Convert the main SVG icon to PNG format in three sizes:

```
icons/
├── 86x86/harbour-ua-alerts.png    ⏳ Need PNG (cover icon)
├── 128x128/harbour-ua-alerts.png  ⏳ Need PNG (notification icon)
└── 172x172/harbour-ua-alerts.png  ⏳ Need PNG (launcher icon)
```

**Current Files**:
- ✅ `icons/harbour-ua-alerts.svg` (172x172 original)
- ✅ Placeholder SVGs in size-specific directories

**How to Create**:

**Option A: Using ImageMagick (Command Line)**
```bash
cd /path/to/harbour-ua-alerts/icons

# Convert to PNG
convert harbour-ua-alerts.svg -resize 86x86 86x86/harbour-ua-alerts.png
convert harbour-ua-alerts.svg -resize 128x128 128x128/harbour-ua-alerts.png
convert harbour-ua-alerts.svg -resize 172x172 172x172/harbour-ua-alerts.png

# Or use the placeholder SVGs temporarily
convert 86x86/harbour-ua-alerts.png.svg -resize 86x86 86x86/harbour-ua-alerts.png
convert 128x128/harbour-ua-alerts.png.svg -resize 128x128 128x128/harbour-ua-alerts.png
convert 172x172/harbour-ua-alerts.png.svg -resize 172x172 172x172/harbour-ua-alerts.png
```

**Option B: Using Inkscape (GUI)**
1. Open `icons/harbour-ua-alerts.svg` in Inkscape
2. File → Export PNG Image
3. Set width/height to 86, 128, 172 respectively
4. Export to respective directories

**Option C: Using GIMP (GUI)**
1. Open SVG in GIMP
2. Image → Scale Image (set to 86x86, 128x128, or 172x172)
3. Export As PNG

**Deadline**: Required before Harbour submission  
**Priority**: 🔴 **CRITICAL**

---

### 2. API Token for Testing 🔑

**Status**: Not yet provided

**What's Needed**:
- API token from alerts.in.ua for testing
- Token will be stored securely using obfuscation

**How to Get**:
1. Visit https://devs.alerts.in.ua/
2. Register for API access
3. Request token via email (api@alerts.in.ua)
4. Provide token for integration testing

**Security**:
- ✅ Token stored with XOR + Base64 obfuscation
- ✅ Never logged or displayed
- ✅ Only sent to api.alerts.in.ua over HTTPS
- ✅ Can be cleared/reset anytime

**Deadline**: Needed for testing before release  
**Priority**: 🔴 **CRITICAL**

---

### 3. Build Configuration Files 📦

**Status**: Templates ready, need final values

**What's Needed**:

#### A. OBS Build YAML (`harbour-ua-alerts.yaml`)
```yaml
Name: harbour-ua-alerts
Summary: Air raid alerts for Ukraine
Description: Real-time air raid alerts for SailfishOS
Version: 0.1.0
Release: 1
Group: Qt/Qt
URL: https://github.com/YOUR_USERNAME/harbour-ua-alerts
License: MIT
Sources:
  - .
Configure: true
Builder: qmake

# Dependencies
BuildRequires:
  - sailfish-silica-devel
  - qt5-qtdeclarative-devel
  - qt5-qtmultimedia-devel
  - nemo-configuration-devel
  - nemo-notifications-devel
```

**Your Action**: 
- [ ] Replace `YOUR_USERNAME` with your GitHub username
- [ ] Verify version number (0.1.0 for MVP)

#### B. RPM Spec File (`rpm/harbour-ua-alerts.spec`)
Template ready, needs:
- [ ] Your GitHub URL
- [ ] Maintainer email
- [ ] Final file list

#### C. RPM Changelog (`rpm/harbour-ua-alerts.changes`)
Template ready with initial entry.

**Deadline**: Required for OBS build  
**Priority**: 🔴 **CRITICAL**

---

### 4. GitHub Repository 🐙

**Status**: Not yet created (or URL not provided)

**What's Needed**:
- Create GitHub repository for harbour-ua-alerts
- Push current code
- Provide repository URL

**Why Needed**:
- Harbour submission requires source code access
- Community contributions
- Issue tracking
- CI/CD integration (future)

**Suggested Repository Structure**:
```
https://github.com/YOUR_USERNAME/harbour-ua-alerts
├── qml/
├── src/
├── sounds/
├── resources/
├── icons/
├── rpm/
├── README.md
├── PLAN.md
└── ... (all current files)
```

**Deadline**: Before Harbour submission  
**Priority**: 🟡 **HIGH**

---

## 🟡 Nice to Have (For Better UX)

### 5. Actual Alert Sound Files 🔊

**Status**: Placeholder sounds generated

**Current**:
- ✅ Generated siren sounds (2.5-3.0 seconds)
- ✅ Same sound for all alert types

**What Could Be Better**:
Download the actual Freesound.org audio or find alternatives:

**Option A: Download Freesound #263621**
```bash
# If you have Freesound account
# Download from: https://freesound.org/people/deleted_user_2906614/sounds/263621/
# Replace placeholder in sounds/alert_alert.wav
```

**Option B: Find Alternative CC Sounds**
Search for:
- "air raid siren" (CC licensed)
- "emergency alert" (CC licensed)
- "alarm sound" (CC licensed)

**Recommended Sources**:
- Freesound.org (filter by CC license)
- BBC Sound Effects (some CC)
- NASA Audio Library (public domain)

**Requirements**:
- Format: WAV or OGG
- Duration: 2-5 seconds
- Volume: Normalized (-6dB to -3dB)
- License: CC0, CC-BY, or Public Domain

**Deadline**: Can be updated in v0.1.1 or v0.2.0  
**Priority**: 🟢 **MEDIUM**

---

### 6. Translations 🌍

**Status**: Not started

**What's Needed**:

#### Ukrainian Translation (`resources/translations/harbour-ua-alerts-uk.ts`)
Most UI is already in Ukrainian/English, but formal translation files needed:

```xml
<?xml version="1.0" encoding="utf-8"?>
<!DOCTYPE TS>
<TS version="2.1" language="uk_UA">
<context>
    <name>MainPage</name>
    <message>
        <source>UA-Alert</source>
        <translation>UA-Тривога</translation>
    </message>
    <!-- ... more translations ... -->
</context>
</TS>
```

#### English Translation (`resources/translations/harbour-ua-alerts-en.ts`)
Similar structure for English.

**How to Create**:
1. Run `lupdate harbour-ua-alerts.pro` to extract strings
2. Translate in Qt Linguist or text editor
3. Run `lrelease` to compile .qm files

**Deadline**: Can be v0.2.0 feature  
**Priority**: 🟢 **MEDIUM** (Ukrainian users can use English for now)

---

### 7. App Screenshots 📸

**Status**: Not created

**What's Needed**:
Screenshots for Harbour/Jolla Store listing:

**Required Shots**:
1. Main page with alerts list
2. Map view showing colored oblasts
3. Region selection page
4. Settings page
5. Cover UI (active look)
6. About page

**Specifications**:
- Resolution: 540x960 (typical Sailfish device)
- Format: PNG or JPG
- Quantity: 3-6 screenshots
- No personal data visible

**How to Capture**:
```bash
# On SailfishOS device/emulator
# Use screenshot tool or IDE
# File → Take Screenshot in Sailfish IDE
```

**Deadline**: Before Harbour submission  
**Priority**: 🟡 **HIGH**

---

### 8. Background Service Decision ⚙️

**Status**: Implementation plan ready, need decision

**Options**:

**Option A: Include in v0.1.0**
- ✅ Works when app is closed
- ✅ Better safety
- ❌ More complex
- ❌ May need special Harbour approval

**Option B: Defer to v0.2.0**
- ✅ Simpler v0.1.0
- ✅ Faster release
- ❌ App must be open for alerts
- ❌ Relies on notifications only

**Your Decision Needed**: 
Include background Python service in v0.1.0 or wait for v0.2.0?

**Current Files Ready**:
- ⏳ `src/services/alert_monitor.py` (template)
- ⏳ Systemd service file (template)

**Deadline**: Decision needed before finalizing v0.1.0  
**Priority**: 🟡 **HIGH** (decision only)

---

## 🟢 Optional Enhancements (Future Versions)

### 9. Additional Sound Files
- Distinct sounds per alert type
- Custom sound packs
- User-selectable sounds

### 10. Advanced Map Features
- Zoom/pan controls
- Region labels
- Legend overlay
- Real-time updates animation

### 11. Alert History
- Local database of past alerts
- Statistics and charts
- Export functionality

### 12. Smart Notifications
- Geofencing (auto-select regions)
- Time-based profiles
- Escalation rules

---

## 📅 Priority Summary

| Item | Priority | Deadline | Status |
|------|----------|----------|--------|
| **Icon PNGs** | 🔴 CRITICAL | Before release | ⏳ Need conversion |
| **API Token** | 🔴 CRITICAL | Before testing | ⏳ Need from you |
| **Build Files** | 🔴 CRITICAL | Before OBS | ⏳ Need GitHub URL |
| **GitHub Repo** | 🟡 HIGH | Before Harbour | ⏳ Need to create |
| **Screenshots** | 🟡 HIGH | Before Harbour | ⏳ Need to capture |
| **Background Service** | 🟡 HIGH | Decision now | ⏳ Need decision |
| **Better Sounds** | 🟢 MEDIUM | v0.1.1 or v0.2.0 | ⏳ Optional |
| **Translations** | 🟢 MEDIUM | v0.2.0 | ⏳ Optional |

---

## 🎯 Immediate Action Items

### This Week:
1. [ ] **Convert icons to PNG** (3 files)
2. [ ] **Create GitHub repository**
3. [ ] **Decide on background service** (include or defer)
4. [ ] **Obtain API token** (if possible)

### Next Week:
5. [ ] **Complete build files** (YAML, spec)
6. [ ] **Take screenshots** (on emulator/device)
7. [ ] **Test on emulator** (full flow)
8. [ ] **Run Harbour validator**

### Week 3:
9. [ ] **Fix any issues** from testing
10. [ ] **Submit to Harbour**
11. [ ] **Prepare for release**

---

## 📞 How to Provide Assets

### For Icons & Screenshots
Upload to project directory:
```bash
# Copy PNG files to icons directory
cp /path/to/icon-86.png harbour-ua-alerts/icons/86x86/harbour-ua-alerts.png
cp /path/to/icon-128.png harbour-ua-alerts/icons/128x128/harbour-ua-alerts.png
cp /path/to/icon-172.png harbour-ua-alerts/icons/172x172/harbour-ua-alerts.png

# Copy screenshots
cp /path/to/screenshot1.png harbour-ua-alerts/resources/screenshots/
```

### For API Token
**DO NOT** commit token to Git! Instead:
1. Provide via secure channel
2. Or configure manually on test device
3. Or use environment variable during build

### For GitHub Repository
```bash
# Create repo on GitHub
# Then push code
cd harbour-ua-alerts
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/harbour-ua-alerts.git
git push -u origin main
```

---

## ✅ What's Already Done (No Action Needed)

- ✅ All QML pages implemented
- ✅ JavaScript modules complete (API, Settings, Sounds, Notifications)
- ✅ Map component with Ukraine SVG
- ✅ Sound system with placeholders
- ✅ Security implementation (token obfuscation)
- ✅ Documentation (11 files)
- ✅ Project structure
- ✅ Attribution files
- ✅ Placeholder sounds generated
- ✅ Placeholder icons created

---

## 🎉 Summary

**You need to provide**:
1. **3 PNG icon files** (convert from SVG)
2. **API token** (for testing)
3. **GitHub repository URL** (for Harbour)
4. **Decision** on background service (include or defer)
5. **Screenshots** (3-6 images)
6. **Build file details** (GitHub URL, email)

**Estimated Time**: 2-4 hours of work  
**Blockers**: Icons and API token are critical path

**Once provided**: I can complete build configuration and prepare for Harbour submission within 1-2 days.

---

*Created: December 14, 2024*  
*Status: Awaiting user-provided assets*  
*Next Review: After assets are provided*
