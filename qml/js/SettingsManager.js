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
 * Haptics are created lazily with Qt.createQmlObject() instead of a static
 * import in a QML file: if the feedback module is missing on a device, a
 * top-level import would abort the whole document at load time. Lazily, the
 * app works with or without it, and the test row tells the user exactly
 * why it does not work.
 *
 * IMPORTANT - the module is Mer's fork (qt5-qtfeedback), whose QML API is
 * NOT the one in the Qt documentation. It exports no "Vibrator" type at
 * all; the types are:
 *   QtFeedback 5.0: Actuator, HapticsEffect, FileEffect, FeedbackEffect,
 *                   EffectPlayer, ThemeEffect
 * (verified against sailfishos/qtfeedback, branch mer-master-on-5.6).
 * The earlier code instantiated a non-existent "Vibrator" with vibrate()
 * / maximumDuration methods, so Qt.createQmlObject() threw and the whole
 * feature silently read as "not available". The working path on Mer is a
 * HapticsEffect aimed at one of the actuators reported by availableActuators.
 */
var _haptics = null
var _actuator = null
var _hapticsProbed = false
var _hapticsError = ""   // why the probe failed ("" = no problem known)

var HAPTICS_QML = 'import QtQuick 2.6\nimport QtFeedback 5.0\nHapticsEffect {}'

// Probe once. Returns the HapticsEffect, or null (with _hapticsError set).
function getHaptics() {
    if (_haptics)
        return _haptics
    if (_hapticsProbed)
        return null
    _hapticsProbed = true
    try {
        _haptics = Qt.createQmlObject(HAPTICS_QML, null, "UAAlertHaptics")
    } catch (e) {
        _haptics = null
        _hapticsError = "module"
        console.log("haptics module unavailable: " + e)
        return null
    }
    // Pick the first available actuator (the device's vibrator).
    try {
        var actuators = _haptics.availableActuators || []
        for (var i = 0; i < actuators.length; ++i) {
            if (actuators[i] && actuators[i].valid) {
                _actuator = actuators[i]
                break
            }
        }
    } catch (e) {
        _actuator = null
        _hapticsError = "actuator"
    }
    return _haptics
}

// True when the device actually exposes a usable actuator.
function vibratorSupported() {
    if (!getHaptics())
        return false
    return _actuator !== null && _actuator.enabled !== false
}

// A pulse of the given duration (ms). Returns false when not sent.
function vibrate(durationMs) {
    var h = getHaptics()
    if (!h || !_actuator)
        return false
    try {
        h.actuator = _actuator
        h.duration = durationMs
        h.start()
        // Release the actuator right away; the effect keeps running.
        h.actuator = null
        return true
    } catch (e) {
        console.log("vibrate failed: " + e)
        return false
    }
}

// Alert: one firm, longer pulse - distinct from the short confirmation.
function vibrateAlert() {
    return vibrate(600)
}

// Test: the same firm pulse, so the user feels exactly what an alert does.
function vibrateTest() {
    return vibrate(600)
}

// Short, human-readable explanation for the settings page.
function vibrationNote() {
    if (_hapticsProbed && _hapticsError === "module")
        return qsTr("Haptic feedback is not installed on this system (qt5-qtfeedback).")
    if (_hapticsProbed && _actuator === null)
        return qsTr("No vibrator hardware is available on this device.")
    return ""
}
