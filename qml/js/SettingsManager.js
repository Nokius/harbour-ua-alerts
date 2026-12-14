.pragma library
.import "TokenManager.js" as TokenManager

var SETTINGS_LOCATION = "/harbour/ua-alerts"

/**
 * Save API token securely
 */
function saveToken(token) {
    if (!token || token.length === 0) {
        console.log("Settings: Clearing token")
        var settings = Qt.createQmlObject(`
            import Nemo.Configuration 1.0
            ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
        `, Qt.application)
        settings.apiToken = ""
        return true
    }
    
    // Validate token format (basic check)
    if (!isValidTokenFormat(token)) {
        console.log("Settings: Invalid token format")
        return false
    }
    
    // Obfuscate before storing
    var obfuscated = TokenManager.obfuscateToken(token)
    
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    settings.apiToken = obfuscated
    console.log("Settings: Token saved successfully")
    return true
}

/**
 * Load API token
 */
function loadToken() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    
    var obfuscated = settings.apiToken || ""
    if (!obfuscated) {
        return ""
    }
    
    return TokenManager.deobfuscateToken(obfuscated)
}

/**
 * Check if valid token exists
 */
function hasValidToken() {
    var token = loadToken()
    return token && token.length > 0
}

/**
 * Save selected regions
 */
function saveSelectedRegions(regions) {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    
    // Convert array to comma-separated string for storage
    settings.selectedRegions = regions.join(",")
    console.log("Settings: Saved " + regions.length + " regions")
}

/**
 * Load selected regions
 */
function loadSelectedRegions() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    
    var regionsStr = settings.selectedRegions || ""
    if (!regionsStr) {
        // Default: all oblasts
        return getAllOblastUids()
    }
    
    return regionsStr.split(",")
}

/**
 * Save sound settings
 */
function saveSoundSettings(enabled, volume) {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    
    settings.soundEnabled = enabled
    settings.masterVolume = volume
}

/**
 * Load sound enabled setting
 */
function isSoundEnabled() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    return settings.soundEnabled !== false
}

/**
 * Load master volume
 */
function getMasterVolume() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    return settings.masterVolume !== undefined ? settings.masterVolume : 0.8
}

/**
 * Save notification settings
 */
function saveNotificationSettings(enabled, vibration) {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    
    settings.notificationsEnabled = enabled
    settings.vibrationEnabled = vibration
}

/**
 * Load notification enabled setting
 */
function isNotificationEnabled() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    return settings.notificationsEnabled !== false
}

/**
 * Save polling interval (in seconds)
 */
function savePollingInterval(seconds) {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    settings.pollingInterval = seconds
}

/**
 * Load polling interval
 */
function getPollingInterval() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    return settings.pollingInterval || 60
}

/**
 * Save background monitoring setting
 */
function saveBackgroundMonitoring(enabled) {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    settings.backgroundMonitoring = enabled
}

/**
 * Load background monitoring setting
 */
function isBackgroundMonitoringEnabled() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    return settings.backgroundMonitoring !== false
}

/**
 * Validate token format (basic)
 */
function isValidTokenFormat(token) {
    if (!token || token.length < 10) {
        return false
    }
    // Alphanumeric, dash, underscore
    var validPattern = /^[a-zA-Z0-9_-]+$/
    return validPattern.test(token)
}

/**
 * Get all oblast UIDs (default selection)
 */
function getAllOblastUids() {
    var uids = []
    for (var i = 3; i <= 31; i++) {
        if (i !== 6 && i !== 7) {  // Skip non-existent UIDs
            uids.push(String(i))
        }
    }
    return uids
}

/**
 * Reset all settings to defaults
 */
function resetAllSettings() {
    var settings = Qt.createQmlObject(`
        import Nemo.Configuration 1.0
        ConfigurationGroup { location: "${SETTINGS_LOCATION}" }
    `, Qt.application)
    
    // Clear all properties
    settings.apiToken = ""
    settings.selectedRegions = ""
    settings.soundEnabled = true
    settings.masterVolume = 0.8
    settings.notificationsEnabled = true
    settings.vibrationEnabled = true
    settings.pollingInterval = 60
    settings.backgroundMonitoring = true
    
    console.log("Settings: All settings reset to defaults")
}
