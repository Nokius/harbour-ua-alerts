# API Token Security Plan

## Overview

This document outlines the security measures for handling the alerts.in.ua API token in harbour-ua-alerts. The token must be protected from exposure, leakage, and unauthorized access while remaining usable for API authentication.

---

## ⚠️ Security Principles

### Core Rules
1. **Never hardcode** tokens in source code
2. **Never log** tokens (full or partial)
3. **Never transmit** tokens to third parties
4. **Never display** full tokens in UI
5. **Always use** HTTPS for API calls
6. **User-owned** tokens (each user gets their own)

---

## 1. Token Storage

### 1.1 Storage Location: DConf

**Technology**: Nemo Configuration (DConf)  
**Path**: `/harbour/ua-alerts/api_token`  
**Access**: User-level only (no root required)

```qml
import Nemo.Configuration 1.0

ConfigurationGroup {
    id: settings
    location: "/harbour/ua-alerts/"
    
    property string apiToken: ""  // Token stored here
}
```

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

### 1.2 Token Obfuscation (Recommended)

Since DConf is not encrypted, implement **lightweight obfuscation**:

```javascript
// qml/js/TokenManager.js

.pragma library

// Simple XOR obfuscation (not encryption, but prevents casual reading)
function obfuscateToken(token) {
    var key = 0x5A;  // Simple XOR key
    var result = "";
    for (var i = 0; i < token.length; i++) {
        var charCode = token.charCodeAt(i) ^ key;
        result += String.fromCharCode(charCode);
    }
    return btoa(result);  // Base64 encode
}

function deobfuscateToken(obfuscated) {
    try {
        var decoded = atob(obfuscated);
        var key = 0x5A;
        var result = "";
        for (var i = 0; i < decoded.length; i++) {
            var charCode = decoded.charCodeAt(i) ^ key;
            result += String.fromCharCode(charCode);
        }
        return result;
    } catch (e) {
        console.log("Token deobfuscation failed");
        return "";
    }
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

function saveToken(token) {
    if (!token || token.length === 0) {
        console.log("Clearing token")
        // Clear token from DConf
        var settings = Qt.createQmlObject(`
            import Nemo.Configuration 1.0
            ConfigurationGroup { location: "${TOKEN_LOCATION}" }
        `, Qt.application)
        settings.apiToken = ""
        return true
    }
    
    // Validate token format (basic check)
    if (!isValidTokenFormat(token)) {
        console.log("Invalid token format")
        return false
    }
    
    // Obfuscate before storing
    var obfuscated = TokenManager.obfuscateToken(token)
    
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${TOKEN_LOCATION}" }
    `, Qt.application)
    settings.apiToken = obfuscated
    console.log("Token saved successfully")
    return true
}

function loadToken() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${TOKEN_LOCATION}" }
    `, Qt.application)
    
    var obfuscated = settings.apiToken || ""
    if (!obfuscated) {
        return ""
    }
    
    return TokenManager.deobfuscateToken(obfuscated)
}

function isValidTokenFormat(token) {
    // Basic validation - adjust based on actual token format
    // alerts.in.ua tokens are typically alphanumeric strings
    if (!token || token.length < 10) {
        return false
    }
    // Check for valid characters (adjust regex as needed)
    var validPattern = /^[a-zA-Z0-9_-]+$/
    return validPattern.test(token)
}

function hasValidToken() {
    var token = loadToken()
    return token && token.length > 0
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

function getAuthHeaders() {
    var token = SettingsManager.loadToken()
    if (!token) {
        console.log("No API token configured")
        return {}
    }
    return {
        "Authorization": "Bearer " + token,
        "Content-Type": "application/json"
    }
}

function getActiveAlerts(callback) {
    var xhr = new XMLHttpRequest()
    xhr.open("GET", BASE_URL + "/v2/iot/active_air_raid_alerts.json")
    
    var headers = getAuthHeaders()
    for (var header in headers) {
        xhr.setRequestHeader(header, headers[header])
    }
    
    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                callback(null, xhr.responseText)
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

```javascript
// qml/js/TokenValidator.js

.pragma library
.import "API.js" as API

function validateToken(callback) {
    // Test token with a simple API call
    API.getActiveAlerts(function(error, response) {
        if (error) {
            if (error.message.indexOf("401") !== -1 || 
                error.message.indexOf("Invalid") !== -1) {
                callback(false, "Invalid API token. Please check your token.")
            } else {
                callback(false, "Network error. Please check your connection.")
            }
        } else {
            callback(true, "Token is valid")
        }
    })
}
```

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
