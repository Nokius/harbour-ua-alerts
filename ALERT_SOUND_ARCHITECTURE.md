# Alert Sound Architecture Plan

## Overview

This document outlines how harbour-ua-alerts will play alert sounds for different threat types. We'll use a **hybrid approach** combining SailfishOS system notifications with in-app sound playback.

---

## Architecture Options

### Option 1: Background Daemon/Service ❌

**Approach**: Run a continuous background service that monitors API and plays sounds

**Pros**:
- ✅ Works even when app is closed
- ✅ Full control over sound playback
- ✅ Real-time monitoring

**Cons**:
- ❌ **Not Harbour-compliant** without special permissions
- ❌ High battery drain
- ❌ Complex implementation
- ❌ May be killed by system
- ❌ Requires `RUN_ON_BACKGROUND` permission (hard to get approved)

**Verdict**: **Not recommended** for Harbour submission

---

### Option 2: App-Based Monitoring Only ⚠️

**Approach**: Only monitor and play sounds when app is open

**Pros**:
- ✅ Simple implementation
- ✅ Fully Harbour-compliant
- ✅ No special permissions needed
- ✅ Low battery impact

**Cons**:
- ❌ **Doesn't work when app is closed** (major safety issue!)
- ❌ User must keep app open
- ❌ Defeats purpose of alert app

**Verdict**: **Not acceptable** for safety-critical app

---

### Option 3: System Notifications (Nemo) ✅

**Approach**: Use SailfishOS notification system to trigger alerts

**Pros**:
- ✅ **Works when app is closed**
- ✅ Harbour-compliant (allowed API)
- ✅ System handles sound/vibration
- ✅ Shows in notification drawer
- ✅ Respects device profiles (Silent/Vibrate/Normal)
- ✅ Low battery impact

**Cons**:
- ⚠️ Limited sound customization (system sounds only)
- ⚠️ Can't play custom sounds per alert type
- ⚠️ Less control over timing

**Verdict**: **Recommended** for background alerts

---

### Option 4: Hybrid Approach ✅✅✅

**Approach**: Combine system notifications with in-app sound playback

**How it works**:
1. **Background**: Python service polls API periodically (5-10 min intervals)
2. **On alert detected**: Trigger system notification
3. **User opens notification**: App launches and plays custom sounds
4. **App in foreground**: Direct API monitoring with custom sounds

**Pros**:
- ✅ Works when app is closed (via notifications)
- ✅ Custom sounds when app is open
- ✅ Harbour-compliant
- ✅ Battery efficient
- ✅ Best user experience

**Cons**:
- ⚠️ More complex implementation
- ⚠️ Two sound systems to maintain

**Verdict**: **RECOMMENDED** - Best balance of functionality and compliance

---

## Recommended Implementation: Hybrid Approach

### Architecture Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    harbour-ua-alerts                     │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  ┌──────────────────┐         ┌──────────────────┐     │
│  │  Python Service  │         │   QML Frontend   │     │
│  │  (Background)    │         │   (When Open)    │     │
│  │                  │         │                  │     │
│  │  • Poll API      │         │  • Poll API      │     │
│  │    (5-10 min)    │         │    (30-60 sec)   │     │
│  │  • Detect changes│         │  • Detect changes│     │
│  │  • Send notify   │         │  • Play sounds   │     │
│  └────────┬─────────┘         └────────┬─────────┘     │
│           │                            │                │
│           │                            │                │
│           ▼                            ▼                │
│  ┌─────────────────────────────────────────────────┐   │
│  │        Nemo Notifications (System)              │   │
│  │                                                 │   │
│  │  • Shows in notification drawer                │   │
│  │  • System sound (respects profiles)            │   │
│  │  • Works when app closed                       │   │
│  │  • Tap to open app                             │   │
│  └─────────────────────────────────────────────────┘   │
│                                                          │
└─────────────────────────────────────────────────────────┘
                    │
                    ▼
         ┌─────────────────────┐
         │   User Experience   │
         │                     │
         │ 1. Alert detected   │
         │ 2. Notification     │
         │ 3. User taps        │
         │ 4. App opens        │
         │ 5. Custom sound     │
         └─────────────────────┘
```

---

## Implementation Details

### 1. System Notifications (Background)

**Technology**: Nemo Notifications QML Plugin  
**Harbour Status**: ✅ Allowed API

```qml
// qml/js/NotificationManager.js

.pragma library
.import Nemo.Notifications 1.0 as Notifications

var notification = null

function initialize() {
    // Create persistent notification object
    notification = new Notifications.Notification("harbour-ua-alerts")
    notification.appName = "UA-Alert"
    notification.appIcon = "harbour-ua-alerts"
    
    // Default notification sound (system sound)
    notification.soundEnabled = true
    notification.vibrateEnabled = true
    notification.urgency = Notifications.Notification.UrgencyCritical
}

function showAlertNotification(regionName, alertType, alertLevel) {
    if (!notification) {
        initialize()
    }
    
    // Customize based on alert level
    var urgency = alertLevel === "red" ? 
                  Notifications.Notification.UrgencyCritical :
                  Notifications.Notification.UrgencyNormal
    
    notification.urgency = urgency
    notification.summary = qsTr("Air Raid Alert!")
    notification.body = qsTr("%1: %2").arg(regionName).arg(alertType)
    
    // Add actions
    notification.clear()
    notification.addAction(qsTr("Open"), "open_app")
    notification.addAction(qsTr("Dismiss"), "dismiss")
    
    // Show notification
    notification.publish()
    
    console.log("Notification shown: " + regionName + " - " + alertType)
}

function clearNotifications() {
    if (notification) {
        notification.close()
    }
}

function onNotificationAction(actionId) {
    if (actionId === "open_app") {
        // Open the app (handled by system)
        console.log("User opened app from notification")
    } else if (actionId === "dismiss") {
        clearNotifications()
    }
}
```

### 2. In-App Sound Playback (Foreground)

**Technology**: QtMultimedia QML  
**Harbour Status**: ✅ Allowed API

```qml
// qml/js/SoundManager.js

.pragma library
.import QtMultimedia 5.6 as Multimedia

// Sound mappings
var ALERT_SOUNDS = {
    "air_raid": "qrc:/sounds/air_raid.wav",
    "drones": "qrc:/sounds/drone.wav",
    "ballistic_missiles": "qrc:/sounds/missile.wav",
    "cruise_missiles": "qrc:/sounds/missile.wav",
    "artillery_shelling": "qrc:/sounds/artillery.wav",
    "urban_fights": "qrc:/sounds/urban.wav",
    "chemical": "qrc:/sounds/chemical.wav",
    "nuclear": "qrc:/sounds/nuclear.wav",
    "air_defense": "qrc:/sounds/airdefense.wav"
}

// Audio players (one per sound type for overlapping)
var players = {}

function initialize() {
    // Pre-load all sounds
    for (var alertType in ALERT_SOUNDS) {
        var player = new Multimedia.Audio()
        player.source = ALERT_SOUNDS[alertType]
        player.volume = 0.8  // 80% volume
        player.loops = 1  // Play once
        players[alertType] = player
    }
}

function playAlert(alertType, alertLevel, volume) {
    var player = players[alertType]
    
    if (!player) {
        console.log("No sound for alert type: " + alertType)
        // Fallback to generic alert
        player = players["air_raid"]
    }
    
    if (!player) {
        console.log("No audio player available")
        return
    }
    
    // Set volume (0.0 - 1.0)
    player.volume = volume !== undefined ? volume : 0.8
    
    // Play sound
    player.play()
    
    console.log("Playing sound: " + alertType + " (level: " + alertLevel + ")")
}

function stopAllSounds() {
    for (var type in players) {
        players[type].stop()
    }
}

function setMasterVolume(volume) {
    for (var type in players) {
        players[type].volume = volume
    }
}

// Test sound playback
function testSound(alertType) {
    playAlert(alertType, "test", 0.5)
}
```

### 3. Background Monitoring Service (Python)

**Technology**: Python 3 (Harbour-allowed)  
**Harbour Status**: ✅ Allowed API (if using only allowed modules)

```python
#!/usr/bin/env python3
# src/services/alert_monitor.py

import sys
import time
import json
import requests
from datetime import datetime

# Configuration
API_URL = "https://api.alerts.in.ua/v2/iot/active_air_raid_alerts.json"
POLL_INTERVAL = 300  # 5 minutes (battery-friendly)
LAST_ALERTS_FILE = "/home/user/.local/share/harbour-ua-alerts/last_alerts.json"

def load_token():
    """Load API token from DConf (simplified - use proper DConf binding)"""
    # In real implementation, use DConf or pass token as argument
    try:
        with open("/home/user/.config/harbour-ua-alerts/token", "r") as f:
            return f.read().strip()
    except:
        return None

def load_last_alerts():
    """Load last known alert state"""
    try:
        with open(LAST_ALERTS_FILE, "r") as f:
            return json.load(f)
    except:
        return {}

def save_last_alerts(alerts):
    """Save current alert state"""
    try:
        with open(LAST_ALERTS_FILE, "w") as f:
            json.dump(alerts, f)
    except:
        pass

def check_alerts(token, selected_regions):
    """Check for new alerts"""
    headers = {"Authorization": f"Bearer {token}"}
    
    try:
        response = requests.get(API_URL, headers=headers, timeout=10)
        response.raise_for_status()
        
        status_string = response.text
        current_alerts = {}
        
        # Parse status string
        for i, char in enumerate(status_string):
            uid = str(i + 1)
            if uid in selected_regions and char in ['R', 'Y', 'P']:
                current_alerts[uid] = char
        
        # Compare with last state
        last_alerts = load_last_alerts()
        new_alerts = {}
        
        for uid, status in current_alerts.items():
            if uid not in last_alerts or last_alerts[uid] != status:
                new_alerts[uid] = status
        
        # Save current state
        save_last_alerts(current_alerts)
        
        return new_alerts
        
    except Exception as e:
        print(f"Error checking alerts: {e}", file=sys.stderr)
        return {}

def send_notification(region_name, alert_status):
    """Send system notification via D-Bus"""
    # Use D-Bus to send notification
    # This integrates with Nemo Notifications
    pass

def main():
    """Main monitoring loop"""
    print("Starting alert monitor service...")
    
    token = load_token()
    if not token:
        print("No API token configured", file=sys.stderr)
        sys.exit(1)
    
    # Load selected regions from config
    selected_regions = ["31", "14", "22"]  # Example: Kyiv, Kyiv Oblast, Kharkiv
    
    while True:
        try:
            new_alerts = check_alerts(token, selected_regions)
            
            for uid, status in new_alerts.items():
                region_name = f"Region {uid}"  # Get from region mapping
                print(f"New alert in {region_name}: {status}")
                send_notification(region_name, status)
            
        except Exception as e:
            print(f"Monitor error: {e}", file=sys.stderr)
        
        time.sleep(POLL_INTERVAL)

if __name__ == "__main__":
    main()
```

### 4. Service Integration (Systemd)

**Optional**: Run Python service as user systemd service

```ini
# ~/.config/systemd/user/harbour-ua-alerts-monitor.service
[Unit]
Description=UA-Alert Background Monitor
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /usr/share/harbour-ua-alerts/services/alert_monitor.py
Restart=on-failure
RestartSec=30

[Install]
WantedBy=default.target
```

**Note**: This requires user to enable the service. May be complex for Harbour.

---

## Recommended Approach: Simplified Hybrid

Given Harbour constraints, here's the **practical implementation**:

### When App is Open (Foreground)
```qml
// MainPage.qml

Timer {
    id: pollingTimer
    interval: 60000  // 1 minute when app is open
    running: true
    repeat: true
    onTriggered: loadAlerts()
}

function loadAlerts() {
    API.getActiveAlerts(function(error, response) {
        if (error) {
            console.log("Error loading alerts")
            return
        }
        
        var data = JSON.parse(response)
        var newAlerts = detectNewAlerts(data)
        
        if (newAlerts.length > 0) {
            // Play custom sounds for each new alert
            for (var i = 0; i < newAlerts.length; i++) {
                var alert = newAlerts[i]
                SoundManager.playAlert(alert.type, alert.level, settings.volume)
            }
            
            // Also show notification
            NotificationManager.showAlertNotification(
                newAlerts[0].region,
                newAlerts[0].type,
                newAlerts[0].level
            )
        }
    })
}
```

### When App is Closed (Background)
```qml
// Use system notifications only

function handleAppExit() {
    // Save state before closing
    settings.saveState()
    
    // Note: Background monitoring requires separate service
    // For Harbour, rely on user opening app or notification service
}

// When user taps notification
function onNotificationClicked() {
    // App opens automatically
    // Play sounds for active alerts
    loadAlerts()
}
```

---

## Sound Files Required

> **Status in 0.1.0:** one tone, `sounds/alert.wav`, is shipped and played for
> every threat type. The per-threat files below are the plan for a later
> release; adding one means dropping the file into `sounds/`, installing it in
> `rpm/harbour-ua-alerts.spec` and pointing the slot at it in
> `qml/components/AlertSound.qml`.

Create these sound files (2-5 seconds each, WAV or OGG):

```
sounds/
├── air_raid.wav          # Classic siren (rising/falling)
├── drone.wav             # Buzzing alert tone
├── missile.wav           # Urgent beep sequence
├── artillery.wav         # Rapid staccato
├── urban.wav             # Alert pattern
├── chemical.wav          # Hazard tone (yelp)
├── nuclear.wav           # Special hazard tone
├── airdefense.wav        # Positive confirmation
└── notification.wav      # Default notification sound
```

**Sound Sources**:
- Creative Commons (Freesound.org)
- Custom created
- SailfishOS system sounds (if allowed)

---

## Battery Impact Estimates

| Scenario | Polling Interval | Battery Impact |
|----------|-----------------|----------------|
| App Open | 30-60 seconds | ~2-3% per hour |
| Background Service | 5 minutes | ~1-2% per hour |
| Notifications Only | N/A | < 0.5% per hour |

**Recommendation**: Use notifications for background, app monitoring when open.

---

## Implementation Priority

### Phase 1 (MVP)
- [ ] System notifications (Nemo)
- [ ] Basic sound playback (QtMultimedia)
- [ ] One generic alert sound
- [ ] In-app polling (when open)

### Phase 2 (Enhanced)
- [ ] Multiple alert sounds
- [ ] Volume control
- [ ] Sound settings UI
- [ ] Background Python service (optional)

### Phase 3 (Advanced)
- [ ] Per-alert-type sounds
- [ ] Sound customization
- [ ] Smart notification grouping
- [ ] Battery optimization

---

## Harbour Compliance Notes

### ✅ Allowed
- Nemo Notifications
- QtMultimedia
- Python 3 (limited modules)
- DConf for settings

### ⚠️ Requires Review
- Background service (may need special permission)
- Systemd user services

### ❌ Not Allowed
- Root access
- Private APIs
- Continuous background execution without permission

---

## Final Recommendation

**For Harbour submission**, use this approach:

1. **Primary**: System notifications (works when closed)
2. **Secondary**: In-app sound playback (when open)
3. **Optional**: Python background service (if approved)

This ensures:
- ✅ Alerts work when app is closed
- ✅ Custom sounds when app is open
- ✅ Harbour compliance
- ✅ Good battery life
- ✅ User safety

---

*Last updated: December 14, 2024*
