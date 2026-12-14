# harbour-ua-alerts - Deployment Guide

**GitHub Repository**: https://github.com/Nokius/harbour-ua-alerts  
**Version**: 0.1.0  
**Status**: Ready for Build & Testing  

---

## 📋 Table of Contents

1. [Quick Start](#quick-start)
2. [Prerequisites](#prerequisites)
3. [Sound Conversion](#sound-conversion)
4. [Icon Conversion](#icon-conversion)
5. [Git Setup](#git-setup)
6. [Build with OBS](#build-with-obs)
7. [Local Build](#local-build)
8. [Testing](#testing)
9. [Harbour Submission](#harbour-submission)
10. [Troubleshooting](#troubleshooting)

---

## 🚀 Quick Start

```bash
# 1. Convert sounds (requires ffmpeg)
cd sounds/
sudo apt install ffmpeg  # If not installed
./convert_sounds.sh

# 2. Convert icons (requires ImageMagick)
cd ..
convert icons/harbour-ua-alerts.svg -resize 86x86 icons/86x86/harbour-ua-alerts.png
convert icons/harbour-ua-alerts.svg -resize 128x128 icons/128x128/harbour-ua-alerts.png
convert icons/harbour-ua-alerts.svg -resize 172x172 icons/172x172/harbour-ua-alerts.png

# 3. Commit and push to GitHub
git add .
git commit -m "Initial commit - harbour-ua-alerts v0.1.0"
git push origin main

# 4. Build with OBS
# Visit: https://build.merproject.org/
# Create project and upload sources

# 5. Test on emulator/device
# Install RPM and test
```

---

## 📦 Prerequisites

### For Development
- SailfishOS SDK (latest version)
- Qt Creator / Sailfish IDE
- Git
- ffmpeg (for sound conversion)
- ImageMagick (for icon conversion)

### For Building
- OBS (Open Build Service) account
- OR local build environment with:
  - Mer SDK
  - sb2 (sandbox)
  - RPM build tools

### For Testing
- SailfishOS device OR
- SailfishOS emulator

---

## 🔊 Sound Conversion

### Automated (Recommended)
```bash
cd harbour-ua-alerts/sounds/
./convert_sounds.sh
```

### Manual
```bash
cd harbour-ua-alerts/sounds/

# Install ffmpeg if needed
sudo apt install ffmpeg

# Convert FLAC to WAV
ffmpeg -i alert_original.flac -ar 44100 -ac 1 air_raid.wav

# Create copies for other alert types
cp air_raid.wav drone.wav
cp air_raid.wav missile.wav
cp air_raid.wav artillery.wav
cp air_raid.wav notification.wav

# Verify
ls -lh *.wav
file *.wav
```

**Expected Output**:
- 5 WAV files (~400 KB each)
- Format: 44.1kHz, mono, 16-bit

---

## 🎨 Icon Conversion

### Using ImageMagick
```bash
cd harbour-ua-alerts/

# Create directories
mkdir -p icons/86x86 icons/128x128 icons/172x172

# Convert SVG to PNG
convert icons/harbour-ua-alerts.svg -resize 86x86 icons/86x86/harbour-ua-alerts.png
convert icons/harbour-ua-alerts.svg -resize 128x128 icons/128x128/harbour-ua-alerts.png
convert icons/harbour-ua-alerts.svg -resize 172x172 icons/172x172/harbour-ua-alerts.png

# Verify
file icons/*/harbour-ua-alerts.png
```

### Using Inkscape (GUI)
1. Open `icons/harbour-ua-alerts.svg` in Inkscape
2. File → Export PNG Image
3. Set dimensions: 86x86, export to `icons/86x86/`
4. Repeat for 128x128 and 172x172

### Using GIMP (GUI)
1. Open SVG in GIMP
2. Image → Scale Image
3. Set width/height to desired size
4. Export As PNG
5. Repeat for all three sizes

---

## 🐙 Git Setup

### Initial Commit
```bash
cd harbour-ua-alerts/

# Initialize git (if not done)
git init
git branch -M main

# Add remote (already configured)
git remote add origin git@github.com:Nokius/harbour-ua-alerts.git

# Add all files
git add .

# Commit
git commit -m "Initial commit - harbour-ua-alerts v0.1.0

Features:
- Real-time air raid alerts for Ukraine
- Interactive map with colored oblasts
- System notifications
- Secure API token storage
- Sound alerts (Freesound CC0)
- Dynamic Cover UI

Harbour compliant application for SailfishOS."

# Push to GitHub
git push -u origin main
```

### Verify GitHub Repository
```bash
# Check remote
git remote -v

# Should show:
# origin  git@github.com:Nokius/harbour-ua-alerts.git (fetch)
# origin  git@github.com:Nokius/harbour-ua-alerts.git (push)

# Visit repository
# https://github.com/Nokius/harbour-ua-alerts
```

---

## 🏗️ Build with OBS (Recommended)

### Step 1: Create OBS Account
1. Visit https://build.merproject.org/
2. Create account (if you don't have one)
3. Note your username

### Step 2: Create Project
1. Go to "Create New Project"
2. Project name: `home:Nokius:harbour-ua-alerts`
3. Title: harbour-ua-alerts
4. Description: Real-time air raid alerts for Ukraine
5. Click "Create Project"

### Step 3: Add Package
1. In your project, click "Add Package"
2. Package name: `harbour-ua-alerts`
3. Upload `harbour-ua-alerts.yaml`
4. Or use `osc` command line:
   ```bash
   osc checkout home:Nokius
   cd home:Nokius
   osc meta pkg harbour-ua-alerts
   # Edit and save YAML
   ```

### Step 4: Upload Sources
**Option A: GitHub Auto-build**
1. In package, go to "Source Service"
2. Add source service: `tar_scm`
3. URL: `https://github.com/Nokius/harbour-ua-alerts.git`
4. Branch: `main`
5. Commit: leave empty for latest
6. Save and trigger rebuild

**Option B: Manual Upload**
```bash
# Create source tarball
cd ..
tar -cjf harbour-ua-alerts-0.1.0.tar.bz2 harbour-ua-alerts/

# Upload to OBS
osc checkout home:Nokius/harbour-ua-alerts
cd home:Nokius/harbour-ua-alerts
cp ../../harbour-ua-alerts-0.1.0.tar.bz2 .
osc addremove
osc commit -m "Initial release v0.1.0"
```

### Step 5: Configure Targets
1. Add repositories:
   - SailfishOS latest (4.x)
   - SailfishOS 3.x (if needed)
2. Add architectures:
   - armv7hl (32-bit devices)
   - aarch64 (64-bit devices)

### Step 6: Build
1. Click "Trigger Build"
2. Wait for build to complete (~10-20 minutes)
3. Download RPM from build results

### Step 7: Monitor Build
```bash
# Monitor build status
osc results home:Nokius:harbour-ua-alerts

# View build log
osc log home:Nokius:harbour-ua-alerts harbour-ua-alerts
```

---

## 💻 Local Build (Advanced)

### Setup Build Environment
```bash
# Install Mer SDK
# Follow: https://wiki.merproject.org/wiki/Sdk

# Source SDK
source /opt/mer-sdk/sdk-init.sh
```

### Build RPM
```bash
cd harbour-ua-alerts/

# Create source tarball
cd ..
tar -cjf harbour-ua-alerts-0.1.0.tar.bz2 harbour-ua-alerts/

# Setup build directory
mkdir -p ~/build/harbour-ua-alerts
cd ~/build/harbour-ua-alerts

# Copy spec and sources
cp ../../harbour-ua-alerts/rpm/harbour-ua-alerts.spec .
cp ../../harbour-ua-alerts-0.1.0.tar.bz2 .

# Build with mb2
mb2 build --target armv7hl harbour-ua-alerts.spec
```

---

## 🧪 Testing

### Install on Device/Emulator
```bash
# Copy RPM to device
scp harbour-ua-alerts-0.1.0-1.armv7hl.rpm user@device:/home/user/

# SSH to device
ssh user@device

# Install
devel-su rpm -i harbour-ua-alerts-0.1.0-1.armv7hl.rpm

# Or use pkcon
pkcon install-local harbour-ua-alerts-0.1.0-1.armv7hl.rpm
```

### Test Checklist
- [ ] App launches successfully
- [ ] Settings page opens
- [ ] Can enter API token
- [ ] Token saves securely
- [ ] Region selection works
- [ ] Can select multiple regions
- [ ] Map displays Ukraine
- [ ] Oblasts color correctly
- [ ] API calls work (with valid token)
- [ ] Alerts display in list
- [ ] Notifications appear
- [ ] Sounds play
- [ ] Volume control works
- [ ] Cover UI updates
- [ ] Pull-to-refresh works
- [ ] About page shows info
- [ ] No crashes or errors

### Test API Integration
1. Open app
2. Go to Settings
3. Enter API token (when obtained)
4. Tap "Test Connection"
5. Should show "Token is valid"
6. Go back to main page
7. Pull down to refresh
8. Should see alerts (if any active)

### Test Notifications
1. Trigger test notification in Settings
2. Should see system notification
3. Tap notification → app opens
4. Check notification appears in drawer

### Test Sounds
1. Go to Settings → Sound Settings
2. Tap "Test Sound" for each type
3. Should hear alert sound
4. Adjust volume slider
5. Test mute/unmute

---

## 📤 Harbour Submission

### Prerequisites
- ✅ All tests pass
- ✅ No Harbour validator errors
- ✅ Icons in correct sizes
- ✅ Proper attributions included
- ✅ No copyright issues
- ✅ Harbour account created

### Step 1: Run Harbour Validator
```bash
# Install sfdk (if not already)
# In Sailfish IDE: Tools → Options → Sailfish OS

# Run validator
sfdk validate

# Check for errors/warnings
# Fix any issues before submission
```

### Step 2: Create Harbour Account
1. Visit https://harbour.jolla.com/
2. Sign up with Jolla account
3. Verify email

### Step 3: Submit Application
1. Log in to Harbour
2. Click "Submit New Application"
3. Fill in details:
   - Name: harbour-ua-alerts
   - Version: 0.1.0
   - Category: Utilities
   - Price: Free
   - Description: (from README)
   - Screenshots: (3-6 images)
4. Upload RPM package
5. Submit for review

### Step 4: QA Review
- Harbour QA team reviews app (~1-2 weeks)
- They may request changes
- Address any issues promptly
- Resubmit if needed

### Step 5: Approval & Release
- Once approved, app goes to Jolla Store
- Available for all SailfishOS users
- Monitor downloads and reviews
- Respond to user feedback

---

## 🔧 Troubleshooting

### Build Fails
**Issue**: Build fails in OBS  
**Solution**:
- Check build log for errors
- Verify all dependencies in YAML
- Ensure file paths are correct
- Test local build first

### Icons Not Showing
**Issue**: App icon missing  
**Solution**:
- Verify PNG files exist in correct directories
- Check file permissions (644)
- Ensure desktop file references correct icon name
- Rebuild RPM after adding icons

### Sounds Not Playing
**Issue**: No sound when alerts detected  
**Solution**:
- Verify WAV files exist in package
- Check SoundManager.js paths
- Ensure QtMultimedia is installed
- Test volume settings
- Check device is not in silent mode

### API Errors
**Issue**: "Invalid token" or network errors  
**Solution**:
- Verify token is correct
- Check internet connection
- Ensure API endpoint is correct
- Check API rate limits
- Verify token obfuscation/deobfuscation works

### Map Not Displaying
**Issue**: Map shows blank or errors  
**Solution**:
- Verify SVG map files exist
- Check UkraineMap.qml loads correctly
- Ensure oblast mapping JSON is valid
- Check console for QML errors

### Harbour Rejection
**Issue**: Application rejected from Harbour  
**Solution**:
- Read rejection reason carefully
- Fix all listed issues
- Use only allowed APIs
- Remove any private API usage
- Ensure proper licensing
- Resubmit after fixes

---

## 📞 Support & Resources

### Documentation
- [SailfishOS Docs](https://docs.sailfishos.org/)
- [Harbour Guidelines](https://docs.sailfishos.org/Develop/Apps/Harbour/)
- [Silica Components](https://sailfishos.org/develop/docs/silica/)
- [OBS Documentation](https://build.merproject.org/help)

### Community
- [SailfishOS Forum](https://forum.sailfishos.org/)
- [TAP Chat](https://t.me/sailfishos)
- [Reddit r/sailfishos](https://reddit.com/r/sailfishos)

### Project Links
- GitHub: https://github.com/Nokius/harbour-ua-alerts
- API: https://alerts.in.ua
- Sound Source: https://freesound.org/sounds/263621/

---

## ✅ Deployment Checklist

### Pre-Build
- [ ] Sounds converted to WAV
- [ ] Icons converted to PNG (3 sizes)
- [ ] Git repository created
- [ ] All files committed
- [ ] Pushed to GitHub
- [ ] OBS account created

### Build
- [ ] OBS project created
- [ ] Package configured
- [ ] Sources uploaded/linked
- [ ] Build targets added
- [ ] Build triggered
- [ ] Build successful
- [ ] RPM downloaded

### Testing
- [ ] Installed on device/emulator
- [ ] All features tested
- [ ] No crashes
- [ ] API integration works
- [ ] Notifications work
- [ ] Sounds play
- [ ] Map displays correctly
- [ ] Cover UI updates

### Harbour Submission
- [ ] Harbour validator passed
- [ ] Screenshots captured
- [ ] Description written
- [ ] Harbour account created
- [ ] Application submitted
- [ ] QA review passed
- [ ] App published to store

---

**Status**: Ready for Deployment ✅  
**Next Step**: Convert sounds and icons, then build!  

*Last updated: December 14, 2024*
