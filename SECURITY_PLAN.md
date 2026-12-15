# API Token Security Plan

## Overview

This document outlines the security measures for handling the alerts.in.ua API token in harbour-ua-alerts. The token must be protected from exposure, leakage, and unauthorized access while remaining usable for API authentication.

---

## ⚠️ Security Principles

### Core Rules
1. **Never store or transmit a token in plaintext** — the bundled fallback is
   an obfuscated blob; a user's own token is obfuscated before it reaches DConf.
2. **Never log** tokens (full or partial)
3. **Never transmit** tokens to third parties
4. **Never display** full tokens in UI
5. **Always use** HTTPS for API calls
6. **Bundled fallback + optional user token** — the app ships a working token
   (obfuscated) so it runs out of the box; a user may enter their own, which
   then takes priority (each user's own token stays on their device)

> **Reading this document:** the code samples below are *simplified* to show
> the security approach. The authoritative implementation lives in
> `qml/js/TokenManager.js` (obfuscation), `qml/js/SettingsManager.js`
> (storage via the shared `ConfigurationGroup`), and
> `qml/js/API.js` (authentication). Where a sample and the code differ, the
> code wins.

---

## 1. Token Storage

### 1.1 Storage Location: DConf

**Technology**: Nemo Configuration (DConf)  
**Path**: `/harbour/ua-alerts/api_token`  
**Access**: User-level only (no root required)

```qml
// qml/harbour-ua-alerts.qml — the shared settings store
import Nemo.Configuration 1.0

ConfigurationGroup {
    id: config
    // MDConfGroup exposes `path`, not `location`, and appends the '/' itself.
    path: "/harbour/ua-alerts"
    synchronous: true
}
```

`ConfigurationGroup` only binds QML properties that are declared on it, so the
token is not a named property. It is stored as an **untyped key** via the
inherited `MDConfGroup` API (`value(key, default)` / `setValue(key, value)`),
which is why nothing needs to be declared on the group.

**Why DConf?**
- ✅ Standard SailfishOS settings storage
- ✅ User-level permissions only
- ✅ No root access required
- ✅ Harbour-compliant (allowed API)
- ✅ Isolated per application

**Limitations:**
- ❌ Not encrypted by default
- ❌ User can read with dconf-editor
- ❌ Backed up in device backups

### 1.0 The bundled fallback token

The app reserves a slot for a bundled fallback token so it *can* work without
the user doing anything. `SettingsManager.BUNDLED_TOKEN_OBFUSCATED` holds it
in obfuscated form; at start, `loadToken()` uses the user's own token if one
is stored and otherwise de-obfuscates the bundled blob. The slot is currently
a **placeholder** (so the app asks the user for a token); replacing the
placeholder with a real obfuscated value activates the out-of-the-box fallback.

**Be clear about what a bundled token is:** the de-obfuscation code is open
source, so a bundled token is **obfuscated, not secret** — anyone who unpacks
the RPM can recover it. It would be a *shared* token: every user who does not
supply their own uses it, so all their traffic runs on it and the provider can
see one token used widely (and can block it, breaking all such users). A
user-entered token removes that dependency for that user.

When a real value is bundled, it is generated with the same
`TokenManager.obfuscateToken()` used for user tokens, so no plaintext token
ever appears in the source or in git. Only the user-entered token is written
to DConf; the bundled one is never written anywhere.

### 1.2 Token Obfuscation (Recommended)

Since DConf is not encrypted, implement **lightweight obfuscation**:

```javascript
// qml/js/TokenManager.js — obfuscate before it ever touches DConf
.pragma library

var XOR_KEY = 0x5A

// Qt 5.6 has no btoa()/atob(), so a small self-contained Base64 is included.
function obfuscateToken(token) {
    var bytes = []
    for (var i = 0; i < token.length; ++i)
        bytes.push((token.charCodeAt(i) ^ XOR_KEY) & 0xff)
    return base64Encode(bytes)
}

function deobfuscateToken(obfuscated) {
    var bytes = base64Decode(obfuscated)
    var out = ""
    for (var i = 0; i < bytes.length; ++i)
        out += String.fromCharCode(bytes[i] ^ XOR_KEY)
    return out
}
```

**Benefits:**
- ✅ Prevents casual reading in dconf-editor
- ✅ Token not visible in plain text in backups
- ✅ Minimal performance impact
- ✅ No external dependencies

**Note:** This is **obfuscation, not encryption**. A determined attacker can still extract the token. For true encryption, see Section 4.

### 1.3 Storage Implementation

```qml
// qml/js/SettingsManager.js

.pragma library
.import "TokenManager.js" as TokenManager

var TOKEN_LOCATION = "/harbour/ua-alerts"

```javascript
// qml/js/SettingsManager.js — the group is injected, not constructed here.
// A QML component can't be created from a plain JS library, so the root
// document hands the single ConfigurationGroup to setConfig() at start.

var _config = null
function setConfig(group) { _config = group }

function saveToken(token) {
    if (!token || token.length === 0) {          // clear
        _config.setValue("apiToken", "")
        return true
    }
    if (!isValidTokenFormat(token))
        return false
    _config.setValue("apiToken", TokenManager.obfuscateToken(token))
    return true
}

function loadToken() {
    var obfuscated = _config.value("apiToken", "")
    if (obfuscated === "")
        return ""
    return TokenManager.deobfuscateToken(obfuscated)
}
```

---

## 2. Token Usage

### 2.1 API Client Integration

```javascript
// qml/js/API.js

.pragma library
.import "SettingsManager.js" as SettingsManager

var BASE_URL = "https://api.alerts.in.ua"

function getAuthHeaders(token) {
    if (!token || token.length === 0) {
        return {}
    }
    return {
        "Authorization": "Bearer " + token,
        "Content-Type": "application/json"
    }
}

function getActiveAlertsStatus(token, callback) {
    var xhr = new XMLHttpRequest()
    xhr.open("GET", BASE_URL + "/v2/iot/active_air_raid_alerts.json")

    var headers = getAuthHeaders(token)
    for (var header in headers) {
        xhr.setRequestHeader(header, headers[header])
    }

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                // The body is a JSON envelope, not the bare status string;
                // see extractStatusString() in API.js.
                callback(null, extractStatusString(xhr.responseText))
            } else if (xhr.status === 401) {
                callback(new Error("Invalid API token"), null)
            } else {
                callback(new Error("API error: " + xhr.status), null)
            }
        }
    }

    xhr.send()
}

// NEVER log the token
function logApiCall(endpoint, status) {
    // Safe logging - no token information
    console.log("API call: " + endpoint + " - Status: " + status)
}
```

### 2.2 Token Validation

There is no separate validator module. The **Settings** page's *Test* button
calls the real endpoint through the client and reports success / `401`:

```javascript
// qml/pages/SettingsPage.qml
function testConnection() {
    API.getActiveAlertsStatus(Settings.loadToken(), function (err, body) {
        // err set on 401 / network failure; body is the status string
    })
}
```

The token format is validated locally before storage in
`SettingsManager.isValidTokenFormat()` (length ≥ 10, `[A-Za-z0-9_-]`).

---

## 3. UI Security

### 3.1 Token Input (Settings Page)

```qml
// qml/pages/SettingsPage.qml

Page {
    id: settingsPage
    
    TextField {
        id: apiTokenField
        label: qsTr("API Token")
        placeholderText: qsTr("Enter your alerts.in.ua API token")
        passwordCharacter: "•"  // Hide token input
        inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText | Qt.ImhHiddenText
        
        // Load token (obfuscated) on page open
        Component.onCompleted: {
            var token = SettingsManager.loadToken()
            // Don't pre-fill for security, or show masked
            // text = token ? "••••••••••••" : ""
        }
        
        // Save token on change
        onTextChanged: {
            // Only save if user explicitly changes
            if (focus && text.length > 0) {
                saveTokenButton.enabled = true
            }
        }
    }
    
    Button {
        id: saveTokenButton
        text: qsTr("Save Token")
        enabled: false
        onClicked: {
            if (SettingsManager.saveToken(apiTokenField.text)) {
                notificationManager.showNotification(
                    qsTr("Token saved"),
                    qsTr("API token has been saved securely")
                )
                apiTokenField.text = ""  // Clear field after save
            } else {
                notificationManager.showNotification(
                    qsTr("Error"),
                    qsTr("Invalid token format")
                )
            }
        }
    }
    
    Button {
        text: qsTr("Test Connection")
        onClicked: {
            TokenValidator.validateToken(function(valid, message) {
                notificationManager.showNotification(
                    valid ? qsTr("Success") : qsTr("Error"),
                    message
                )
            })
        }
    }
    
    // Show token status (not the token itself)
    Label {
        text: SettingsManager.hasValidToken() ? 
              qsTr("✓ API token configured") : 
              qsTr("✗ No API token configured")
        color: SettingsManager.hasValidToken() ? 
               Theme.greenColor : Theme.redColor
    }
}
```

### 3.2 Token Display (Masked)

```qml
// Show masked token if needed
function getMaskedToken() {
    var token = SettingsManager.loadToken()
    if (!token || token.length === 0) {
        return qsTr("Not configured")
    }
    // Show only last 4 characters
    var lastChars = token.substring(token.length - 4)
    return "••••••••••••" + lastChars
}

// Usage in UI
Label {
    text: qsTr("Token: ") + getMaskedToken()
}
```

---

## 4. Advanced Security (Optional)

### 4.1 QtKeychain Integration (If Available)

For stronger security, consider using **QtKeychain** (system keychain):

```cpp
// Requires C++ integration (more complex)
// Only if QtKeychain is available on SailfishOS

#include <keychain.h>

void saveTokenSecurely(const QString &token) {
    QKeychain::WritePasswordJob *job = 
        new QKeychain::WritePasswordJob("harbour-ua-alerts");
    job->setKey("api_token");
    job->setBinaryData(token.toUtf8());
    job->start();
}
```

**Note:** This requires C++ integration and QtKeychain availability. May not be Harbour-compliant without verification.

### 4.2 Token Rotation

Encourage users to rotate tokens periodically:

```qml
Label {
    text: qsTr("For security, consider rotating your API token every 90 days")
    font.pixelSize: Theme.fontSizeSmall
    color: Theme.secondaryColor
    wrapMode: Text.Wrap
}

Button {
    text: qsTr("Learn about token rotation")
    onClicked: Qt.openUrlExternally(
        "https://devs.alerts.in.ua/#security"
    )
}
```

---

## 5. Security Checklist

### Token Storage
- [x] Store in DConf (user-level only)
- [x] Obfuscate before storage (XOR + Base64)
- [x] Never store in plain text
- [x] Never commit tokens to version control
- [x] Add to .gitignore: `*.conf`, `*.settings`

### Token Usage
- [x] Load token only when needed
- [x] Keep token in memory only during API calls
- [x] Clear token from variables after use
- [x] Never log token (full or partial)
- [x] Use HTTPS for all API calls

### UI Security
- [x] Hide token input (password mode)
- [x] Never display full token
- [x] Show masked token if needed (••••abcd)
- [x] Clear input field after save
- [x] Provide token test/validation

### Code Security
- [x] No hardcoded tokens in source
- [x] No tokens in comments
- [x] No tokens in error messages
- [x] No tokens in network logs
- [x] Validate token format before save

### User Education
- [x] Explain token importance in UI
- [x] Provide link to obtain token
- [x] Explain token rotation best practices
- [x] Warn about token sharing risks
- [x] Provide security documentation

---

## 6. Error Handling

### 401 Unauthorized (Invalid Token)

```javascript
function handleApiError(statusCode, response) {
    if (statusCode === 401) {
        // Token is invalid or expired
        console.log("API authentication failed")
        
        // Don't expose token details
        notificationManager.showNotification(
            qsTr("Authentication Error"),
            qsTr("API token is invalid. Please update your token in Settings.")
        )
        
        // Optionally clear stored token
        // SettingsManager.saveToken("")
        
        // Navigate to settings
        // pageStack.push(Qt.resolvedUrl("pages/SettingsPage.qml"))
    }
}
```

### Network Errors

```javascript
function handleNetworkError(error) {
    // Never include token in error details
    console.log("Network error occurred")
    
    notificationManager.showNotification(
        qsTr("Connection Error"),
        qsTr("Unable to connect to alerts service. Check your internet connection.")
    )
}
```

---

## 7. .gitignore Updates

```gitignore
# Security - Never commit tokens or settings
*.conf
*.settings
dconf/
.config/
harbour-ua-alerts.conf
*.key
*.token
api_key.txt
token.txt
config.local
.local_settings

# Logs (may contain sensitive data)
*.log
logs/
```

---

## 8. User Documentation

### In-App Help (About Page)

```qml
SectionHeader {
    text: qsTr("API Token Security")
}

Label {
    width: parent.width
    text: qsTr("Your API token is stored securely on your device and is never transmitted to third parties. For maximum security:") + 
          "\n\n" +
          qsTr("• Obtain your own token from alerts.in.ua") + "\n" +
          qsTr("• Never share your token with others") + "\n" +
          qsTr("• Rotate your token periodically") + "\n" +
          qsTr("• Report suspicious activity immediately")
    font.pixelSize: Theme.fontSizeSmall
    wrapMode: Text.Wrap
    color: Theme.secondaryColor
}
```

### README.md Section

```markdown
## Security

### API Token Protection

Your API token is stored securely using:
- **DConf storage** (user-level permissions only)
- **Obfuscation** (prevents casual reading)
- **No logging** (token never appears in logs)
- **HTTPS only** (encrypted transmission)

### Best Practices

1. **Obtain your own token** from https://devs.alerts.in.ua/
2. **Never share your token** with anyone
3. **Rotate periodically** (every 90 days recommended)
4. **Revoke compromised tokens** immediately via alerts.in.ua
5. **Monitor usage** in your alerts.in.ua dashboard

### What We Don't Do

- ❌ Never store tokens on external servers
- ❌ Never transmit tokens to third parties
- ❌ Never log tokens (full or partial)
- ❌ Never hardcode tokens in application
- ❌ Never display full tokens in UI
```

---

## 9. Incident Response

### If Token is Compromised

1. **User Actions**:
   - Revoke token immediately via alerts.in.ua dashboard
   - Generate new token
   - Update token in app settings
   - Monitor for unusual activity

2. **App Response**:
   - Provide clear instructions in UI
   - Link to token revocation page
   - Allow quick token reset
   - Log incident (without token details)

### Security Contact

```qml
ValueButton {
    label: qsTr("Report Security Issue")
    value: qsTr("Contact developers")
    onClicked: Qt.openUrlExternally(
        "mailto:security@your-project.com?subject=harbour-ua-alerts Security Issue"
    )
}
```

---

## 10. Compliance

### Harbour Security Requirements
- ✅ No private API usage for token storage
- ✅ User-level permissions only
- ✅ No root access required
- ✅ Open source (security through transparency)
- ✅ No external token storage services

### GDPR/Privacy
- ✅ Token is user-provided (not collected)
- ✅ Token stays on device (not transmitted)
- ✅ User controls token lifecycle
- ✅ No personal data linked to token

---

## 11. Implementation Priority

### Phase 1 (MVP)
- [ ] DConf storage implementation
- [ ] Basic obfuscation (XOR + Base64)
- [ ] Secure token input UI
- [ ] Token validation
- [ ] Error handling for 401

### Phase 2 (Hardening)
- [ ] Token masking in UI
- [ ] Input field clearing after save
- [ ] Security documentation
- [ ] User education in-app

### Phase 3 (Advanced)
- [ ] Token rotation reminders
- [ ] Usage monitoring
- [ ] Advanced encryption (if available)
- [ ] Security audit

---

## 12. Testing

### Security Tests

```javascript
// Test token obfuscation
function testObfuscation() {
    var original = "test_token_12345"
    var obfuscated = TokenManager.obfuscateToken(original)
    var deobfuscated = TokenManager.deobfuscateToken(obfuscated)
    
    console.assert(original === deobfuscated, "Obfuscation round-trip failed")
    console.assert(obfuscated !== original, "Token not obfuscated")
    console.assert(obfuscated.indexOf("test") === -1, "Plain text in obfuscated")
}

// Test token validation
function testTokenValidation() {
    console.assert(isValidTokenFormat("valid_token_123") === true)
    console.assert(isValidTokenFormat("") === false)
    console.assert(isValidTokenFormat("short") === false)
    console.assert(isValidTokenFormat("invalid@token!") === false)
}
```

### Manual Security Review

1. Check DConf storage: `dconf dump /harbour/ua-alerts/`
2. Verify token is obfuscated (not plain text)
3. Check logs for token leakage: `journalctl | grep -i token`
4. Monitor network traffic: token only sent to api.alerts.in.ua
5. Review UI for token exposure

---

## Summary

### Security Level: **Moderate** ✅

**What's Protected:**
- ✅ Token not visible in plain text in storage
- ✅ Token not logged or displayed
- ✅ Token only sent to official API over HTTPS
- ✅ User-level permissions only
- ✅ No third-party token storage

**What's NOT Protected:**
- ❌ Determined attacker with device access (no encryption)
- ❌ Device backups (obfuscated but present)
- ❌ Root user access (can read DConf)

**Recommendation:** This security level is **appropriate for Harbour applications**. For higher security, true encryption would require system-level keychain access (not available in Harbour without special permissions).

---

*Last updated: December 14, 2024*  
*Review schedule: Every 6 months or after security incidents*
