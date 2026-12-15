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

This will convert FLAC → WAV (44.1 kHz, mono, 16-bit) and replace
`sounds/alert.wav`, the single tone the app plays.

### Option 2: Manual Conversion

```bash
cd /home/jjann/agent-world/UA-Alert/sounds/

# Convert the alert tone
ffmpeg -i alert_original.flac -ar 44100 -ac 1 alert.wav
```

### Option 3: Online Converter

If you can't install ffmpeg:

1. Visit: https://cloudconvert.com/flac-to-wav
2. Upload `alert_original.flac`
3. Settings: 44100 Hz, Mono, 16-bit
4. Download WAV file
5. Rename to `alert.wav`

---

## 📊 Expected Output

After conversion, you should have:

```
sounds/
├── alert_original.flac   (913 KB) - source recording
└── alert.wav             (~260 KB) - the alert tone
```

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
alert.wav:          RIFF (little-endian) data, WAVE audio, mono, 44100 Hz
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
