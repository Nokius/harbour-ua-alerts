.pragma library
.import "TokenManager.js" as TokenManager

/*
 * SettingsManager.js - persistent settings
 *
 * The ConfigurationGroup instance is owned by the root QML document and
 * handed over with setConfig(), because a QML type cannot be constructed
 * from a plain JS library.
 */

var SETTINGS_LOCATION = "/harbour/ua-alerts/"
var _config = null

function setConfig(group) {
    _config = group
}

function _cfg() {
    if (_config)
        return _config
    // Fallback: create one detached group (only used if setConfig() was
    // never called, e.g. from a test harness).
    _config = Qt.createQmlObject(
        'import Nemo.Configuration 1.0\nConfigurationGroup { location: "'
        + SETTINGS_LOCATION + '" }', null, "SettingsManager")
    return _config
}

// ------------------------------------------------------------------ token
function saveToken(token) {
    if (!token || token.length === 0) {
        _cfg().apiToken = ""
        return true
    }
    if (!isValidTokenFormat(token))
        return false
    _cfg().apiToken = TokenManager.obfuscateToken(token)
    return true
}

function loadToken() {
    var obfuscated = _cfg().apiToken || ""
    if (obfuscated === "")
        return ""
    return TokenManager.deobfuscateToken(obfuscated)
}

function hasValidToken() {
    var t = loadToken()
    return t.length > 0
}

function isValidTokenFormat(token) {
    if (!token || token.length < 10)
        return false
    return /^[A-Za-z0-9_-]+$/.test(token)
}

// ----------------------------------------------------------------- regions
function saveSelectedRegions(regions) {
    _cfg().selectedRegions = regions.join(",")
}

function loadSelectedRegions() {
    var raw = _cfg().selectedRegions || ""
    if (raw === "")
        return getAllOblastUids()
    var parts = raw.split(",")
    var out = []
    for (var i = 0; i < parts.length; ++i)
        if (parts[i] !== "")
            out.push(parts[i])
    return out
}

function getAllOblastUids() {
    // 3..31 with 6 and 7 unused by alerts.in.ua
    var uids = []
    for (var i = 3; i <= 31; ++i)
        if (i !== 6 && i !== 7)
            uids.push(String(i))
    return uids
}

// ------------------------------------------------------------------ sound
function saveSoundSettings(enabled, volume) {
    _cfg().soundEnabled = enabled
    _cfg().masterVolume = volume
}

function isSoundEnabled() {
    var v = _cfg().soundEnabled
    return v === undefined ? true : v
}

function getMasterVolume() {
    var v = _cfg().masterVolume
    return v === undefined ? 0.8 : v
}

// ----------------------------------------------------------- notifications
function saveNotificationSettings(enabled, vibration) {
    _cfg().notificationsEnabled = enabled
    _cfg().vibrationEnabled = vibration
}

function isNotificationEnabled() {
    var v = _cfg().notificationsEnabled
    return v === undefined ? true : v
}

function isVibrationEnabled() {
    var v = _cfg().vibrationEnabled
    return v === undefined ? true : v
}

// --------------------------------------------------------------- polling
function savePollingInterval(seconds) {
    _cfg().pollingInterval = seconds
}

function getPollingInterval() {
    var v = _cfg().pollingInterval
    return v === undefined ? 60 : v
}

function resetAllSettings() {
    var c = _cfg()
    c.apiToken = ""
    c.selectedRegions = ""
    c.soundEnabled = true
    c.masterVolume = 0.8
    c.notificationsEnabled = true
    c.vibrationEnabled = true
    c.pollingInterval = 60
}
