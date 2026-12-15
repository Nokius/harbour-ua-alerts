.pragma library
.import "TokenManager.js" as TokenManager

/*
 * SettingsManager.js - persistent settings in DConf.
 *
 * The configuration object is a Nemo.Configuration.ConfigurationGroup owned by
 * the root QML document and handed over with setConfig(). A QML component
 * cannot be created from a plain JS library, so the instance is injected.
 *
 * Note: ConfigurationGroup only binds QML properties that are *declared* on
 * it, so assigning arbitrary names from JavaScript would be a silent no-op.
 * The inherited MDConfGroup API is used instead:
 *
 *     value(key, default)   read  <path>/<key>
 *     setValue(key, value)  write <path>/<key>
 */

var SETTINGS_LOCATION = "/harbour/ua-alerts"
var _config = null

function setConfig(group) {
    _config = group
}

function _cfg() {
    if (_config)
        return _config
    // Fallback for a caller that did not go through setConfig().
    _config = Qt.createQmlObject(
        'import Nemo.Configuration 1.0\n'
        + 'ConfigurationGroup { path: "' + SETTINGS_LOCATION + '"; synchronous: true }',
        null, "SettingsManager")
    return _config
}

function _get(key, fallback) {
    var v = _cfg().value(key, fallback)
    return (v === undefined || v === null) ? fallback : v
}

function _set(key, value) {
    _cfg().setValue(key, value)
}

// ------------------------------------------------------------------ token
function saveToken(token) {
    if (!token || token.length === 0) {
        _set("apiToken", "")
        return true
    }
    if (!isValidTokenFormat(token))
        return false
    _set("apiToken", TokenManager.obfuscateToken(token))
    return true
}

function loadToken() {
    var obfuscated = _get("apiToken", "")
    if (obfuscated === "")
        return ""
    return TokenManager.deobfuscateToken(obfuscated)
}

function hasValidToken() {
    return loadToken().length > 0
}

function isValidTokenFormat(token) {
    if (!token || token.length < 10)
        return false
    return /^[A-Za-z0-9_-]+$/.test(token)
}

// ----------------------------------------------------------------- regions
function saveSelectedRegions(regions) {
    _set("selectedRegions", regions.join(","))
}

function loadSelectedRegions() {
    var raw = _get("selectedRegions", "")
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
    // 3..31; alerts.in.ua does not use 6 and 7
    var uids = []
    for (var i = 3; i <= 31; ++i)
        if (i !== 6 && i !== 7)
            uids.push(String(i))
    return uids
}

// ------------------------------------------------------------------ sound
function saveSoundSettings(enabled, volume) {
    _set("soundEnabled", enabled)
    _set("masterVolume", volume)
}

function isSoundEnabled() {
    return _get("soundEnabled", true) === true
}

function getMasterVolume() {
    var v = _get("masterVolume", 0.8)
    return typeof v === "number" ? v : 0.8
}

// ----------------------------------------------------------- notifications
function saveNotificationSettings(enabled, vibration) {
    _set("notificationsEnabled", enabled)
    _set("vibrationEnabled", vibration)
}

function isNotificationEnabled() {
    return _get("notificationsEnabled", true) === true
}

function isVibrationEnabled() {
    return _get("vibrationEnabled", true) === true
}

// --------------------------------------------------------------- polling
function savePollingInterval(seconds) {
    _set("pollingInterval", seconds)
}

function getPollingInterval() {
    var v = _get("pollingInterval", 60)
    return typeof v === "number" ? v : 60
}

function resetAllSettings() {
    var c = _cfg()
    c.clear()
}
