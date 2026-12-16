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

// Bundled fallback token (OBFUSCATED form), so the app can work out of the
// box once a real value is provided. loadToken() uses the user's own token
// first and only falls back to this when none is stored. The value is the
// output of TokenManager.obfuscateToken(), so plaintext never appears in the
// source. It is currently a PLACEHOLDER, so hasBundledToken() is false and
// the app requires the user to enter a token (Settings -> API access).
var BUNDLED_TOKEN_OBFUSCATED = "__BUNDLED_TOKEN__"

// True once a real (non-placeholder) bundled token has been provided.
function hasBundledToken() {
    return BUNDLED_TOKEN_OBFUSCATED !== "" &&
           BUNDLED_TOKEN_OBFUSCATED !== "__BUNDLED_TOKEN__"
}

function setConfig(group) {
    _config = group
}

/*
 * Reload guard.
 * Settings pages stay on the page stack: while the sound page is open, the
 * settings page behind it keeps showing the OLD values. When the user comes
 * back, the page re-displays its controls from the store - and each
 * assignment synchronously fires the control's onCheckedChanged/
 * onValueChanged handler. Without this guard, re-syncing one stale control
 * would save the SIBLING control's stale value (e.g. restoring the volume
 * slider would re-save the sound switch as it was displayed, clobbering the
 * change made on the other page). The save functions below skip writing
 * while a reload is in progress.
 */
var _suppressSave = false

function beginReload() {
    _suppressSave = true
}

function endReload() {
    _suppressSave = false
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
    if (_suppressSave)
        return true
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
    if (obfuscated !== "")
        // User-entered token takes priority.
        return TokenManager.deobfuscateToken(obfuscated)
    // No user token: fall back to the bundled one, when a real one is set.
    if (hasBundledToken())
        return TokenManager.deobfuscateToken(BUNDLED_TOKEN_OBFUSCATED)
    return ""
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
    if (_suppressSave)
        return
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
    if (_suppressSave)
        return
    _set("soundEnabled", enabled)
    _set("masterVolume", volume)
}

function isSoundEnabled() {
    return _get("soundEnabled", true) === true
}

// One-line human summary of the alert-related settings, shown on the
// "Alert sounds" ValueButton in the main settings list. Reads live so it
// always reflects the current store.
function alertsSummaryText() {
    var parts = []
    if (isSoundEnabled())
        parts.push(qsTr("Sound"))
    if (isNotificationEnabled()) {
        parts.push(qsTr("Notifications"))
        if (isVibrationEnabled())
            parts.push(qsTr("Vibration"))
    }
    if (parts.length === 0)
        return qsTr("All off")
    if (parts.length === 1)
        return parts[0]
    if (parts.length === 2)
        return parts[0] + " and " + parts[1]
    // Three items: "A, B and C"
    return parts.slice(0, parts.length - 1).join(", ")
           + ", and " + parts[parts.length - 1]
}

function getMasterVolume() {
    // DConf returns stored values as strings, so a previously saved 0.4
    // comes back as "0.4" - parse it, don't reject it. Clamp to 0..1.
    var v = _get("masterVolume", 0.8)
    var n = (typeof v === "number") ? v : parseFloat(v)
    if (isNaN(n))
        return 0.8
    return Math.max(0, Math.min(1, n))
}

// ----------------------------------------------------------- notifications
function saveNotificationSettings(enabled, vibration) {
    if (_suppressSave)
        return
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
    if (_suppressSave)
        return
    _set("pollingInterval", seconds)
}

function getPollingInterval() {
    var v = _get("pollingInterval", 60)
    var n = (typeof v === "number") ? v : parseInt(v, 10)
    if (isNaN(n) || n < 15)          // sane minimum: 15 s
        return 60
    return n
}

// ------------------------------------------------------------ vibration
/*
 * The Vibrator is created lazily with Qt.createQmlObject() instead of a
 * static `import QtFeedback 1.0` in a QML file: a missing Qt module in a
 * top-level import fails the whole document at load time. Lazily, the app
 * works with or without the feedback module - and without any new RPM
 * dependency. (SailfishOS ships QtFeedback, so on real devices this is
 * the working path; the guards simply keep it from breaking anything else.)
 */
var _vibrator = null
var _vibratorAvailable = null   // null = not yet probed

function getVibrator() {
    if (_vibrator)
        return _vibrator
    if (_vibratorAvailable === false)
        return null
    try {
        _vibrator = Qt.createQmlObject(
            'import QtQuick 2.6\nimport QtFeedback 1.0\nVibrator { id: hapticVibrator }',
            null, "UAAlertVibrator")
        _vibratorAvailable = true
    } catch (e) {
        _vibrator = null
        _vibratorAvailable = false
        console.log("vibration unavailable: " + e)
    }
    return _vibrator
}

// The device's maximum duration in milliseconds (0 = no vibrator).
function vibratorMaxDuration() {
    var v = getVibrator()
    return (v && v.maximumDuration > 0) ? v.maximumDuration : 0
}

// True once we know the device has a usable vibrator.
function vibratorSupported() {
    return vibratorMaxDuration() > 0
}

// A short pulse. Returns false when the request was not sent.
function vibrate(durationMs) {
    var v = getVibrator()
    if (!v || v.maximumDuration <= 0)
        return false
    if (!v.vibrate(durationMs))
        return false
    return true
}

// Alert pattern: an attention pulse, a short gap, then a longer one.
// vibrateWithCustomPattern() needs Qt 5.5+; on older modules fall back
// to a single pulse.
function vibrateAlert() {
    var v = getVibrator()
    if (!v || v.maximumDuration <= 0)
        return false
    if (typeof v.vibrateWithCustomPattern === "function")
        v.vibrateWithCustomPattern([300, 400, 500])
    else
        v.vibrate(500)
    return true
}

// Test pattern: the longest single pulse the device allows.
function vibrateTest() {
    var v = getVibrator()
    if (!v || v.maximumDuration <= 0)
        return false
    v.vibrate(v.maximumDuration)
    return true
}

// Short, human-readable explanation for the Settings page. Shown when the
// device has no usable vibrator (no module, or maximumDuration is 0).
function vibrationNote() {
    var v = getVibrator()
    if (!v || v.maximumDuration <= 0)
        return qsTr("Vibration is not available on this device.")
    return ""
}

function resetAllSettings() {
    var c = _cfg()
    c.clear()
}
