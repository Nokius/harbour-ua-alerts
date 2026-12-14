# Sound Conversion Instructions

## ✅ FLAC File Downloaded

The original sound file has been successfully downloaded:
- **File**: `sounds/alert_original.flac`
- **Size**: 913 KB
- **Source**: Freesound.org #263621
- **Author**: deleted_user_2906614
- **License**: CC0 (Public Domain)

---

## 🔧 Conversion Required

The FLAC file needs to be converted to WAV format for use in the app.

### Option 1: Automated Script (Recommended)

```bash
cd /home/jjann/agent-world/UA-Alert/sounds/

# Install ffmpeg (if not already installed)
sudo apt install ffmpeg  # Ubuntu/Debian
# or
sudo dnf install ffmpeg  # Fedora

# Run conversion script
./convert_sounds.sh
```

This will:
1. Convert FLAC → WAV (44.1kHz, mono, 16-bit)
2. Create all 5 required sound files:
   - `air_raid.wav`
   - `drone.wav`
   - `missile.wav`
   - `artillery.wav`
   - `notification.wav`

### Option 2: Manual Conversion

```bash
cd /home/jjann/agent-world/UA-Alert/sounds/

# Convert main alert sound
ffmpeg -i alert_original.flac -ar 44100 -ac 1 air_raid.wav

# Copy for other alert types
cp air_raid.wav drone.wav
cp air_raid.wav missile.wav
cp air_raid.wav artillery.wav
cp air_raid.wav notification.wav
```

### Option 3: Online Converter

If you can't install ffmpeg:

1. Visit: https://cloudconvert.com/flac-to-wav
2. Upload `alert_original.flac`
3. Settings: 44100 Hz, Mono, 16-bit
4. Download WAV file
5. Rename to `air_raid.wav`
6. Copy for other alert types

---

## 📊 Expected Output

After conversion, you should have:

```
sounds/
├── alert_original.flac    (913 KB) - Original FLAC
├── air_raid.wav          (~400 KB) - Main alert
├── drone.wav             (~400 KB) - Drone threat
├── missile.wav           (~400 KB) - Missile threat
├── artillery.wav         (~400 KB) - Artillery
└── notification.wav      (~400 KB) - General alert
```

**Total**: ~2 MB of audio files

---

## ✅ Verification

After conversion, verify the files:

```bash
cd sounds/
ls -lh *.wav
file *.wav
```

Expected output:
```
air_raid.wav:       RIFF (little-endian) data, WAVE audio, mono, 44100 Hz
drone.wav:          RIFF (little-endian) data, WAVE audio, mono, 44100 Hz
missile.wav:        RIFF (little-endian) data, WAVE audio, mono, 44100 Hz
artillery.wav:      RIFF (little-endian) data, WAVE audio, mono, 44100 Hz
notification.wav:   RIFF (little-endian) data, WAVE audio, mono, 44100 Hz
```

---

## 🎵 Sound Details

**Original Sound**:
- Name: "Permission to Panic"
- ID: 263621
- Author: deleted_user_2906614
- Source: Freesound.org
- License: CC0 1.0 (Public Domain)
- URL: https://freesound.org/people/deleted_user_2906614/sounds/263621/

**Converted Specifications**:
- Format: WAV (uncompressed)
- Sample Rate: 44.1 kHz (CD quality)
- Channels: Mono (for small file size)
- Bit Depth: 16-bit
- Duration: ~3 seconds (from original)

---

## 🔍 Attribution

The sound attribution is already included in:
- ✅ `sounds/ATTRIBUTION.md`
- ✅ `sounds/README.md`
- ✅ `qml/pages/AboutPage.qml`
- ✅ `README.md`

**Attribution Statement**:
> "Permission to Panic" by deleted_user_2906614 from Freesound.org  
> Licensed under CC0 1.0 (Public Domain)  
> https://freesound.org/people/deleted_user_2906614/sounds/263621/

---

## 🚀 Next Steps After Conversion

Once sounds are converted:

1. ✅ Test sound playback in app
2. ✅ Adjust volume if needed (in SettingsManager.js)
3. ✅ Convert icon SVG to PNG (3 sizes)
4. ✅ Create GitHub repository
5. ✅ Obtain API token
6. ✅ Complete build files

---

## 📝 Notes

- The same sound is used for all alert types in v0.1.0
- Future versions (v0.2.0+) can add distinct sounds
- Volume can be adjusted per-alert-type in SoundManager.js
- Sound files will be packaged in the RPM automatically

---

**Status**: FLAC downloaded ✅ | Conversion script ready ✅ | Awaiting conversion ⏳

*Last updated: December 14, 2024*
