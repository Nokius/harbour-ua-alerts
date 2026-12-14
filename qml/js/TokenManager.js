.pragma library

/**
 * TokenManager - Secure API Token Handling
 * 
 * Provides obfuscation/deobfuscation for API tokens stored in DConf.
 * This is obfuscation (not encryption) to prevent casual reading.
 * 
 * Usage:
 *   var obfuscated = TokenManager.obfuscateToken("my_token")
 *   var original = TokenManager.deobfuscateToken(obfuscated)
 */

// XOR key for obfuscation (simple but effective for preventing casual reading)
var XOR_KEY = 0x5A

/**
 * Obfuscate token before storing in DConf
 * @param {string} token - Plain text API token
 * @return {string} - Obfuscated token (Base64 encoded)
 */
function obfuscateToken(token) {
    if (!token || token.length === 0) {
        return ""
    }
    
    try {
        var result = ""
        
        // XOR each character
        for (var i = 0; i < token.length; i++) {
            var charCode = token.charCodeAt(i) ^ XOR_KEY
            result += String.fromCharCode(charCode)
        }
        
        // Base64 encode to handle special characters
        return Qt.btoa(result)
    } catch (e) {
        console.log("Token obfuscation failed: " + e.toString())
        return ""
    }
}

/**
 * Deobfuscate token loaded from DConf
 * @param {string} obfuscated - Obfuscated token (Base64 encoded)
 * @return {string} - Plain text API token
 */
function deobfuscateToken(obfuscated) {
    if (!obfuscated || obfuscated.length === 0) {
        return ""
    }
    
    try {
        // Base64 decode
        var decoded = Qt.atob(obfuscated)
        
        // XOR each character to reverse obfuscation
        var result = ""
        for (var i = 0; i < decoded.length; i++) {
            var charCode = decoded.charCodeAt(i) ^ XOR_KEY
            result += String.fromCharCode(charCode)
        }
        
        return result
    } catch (e) {
        console.log("Token deobfuscation failed: " + e.toString())
        return ""
    }
}

/**
 * Check if a string appears to be obfuscated
 * @param {string} str - String to check
 * @return {boolean} - True if likely obfuscated
 */
function isObfuscated(str) {
    if (!str || str.length === 0) {
        return false
    }
    
    // Obfuscated tokens are Base64 encoded
    // Base64 pattern: alphanumeric + / + =
    var base64Pattern = /^[A-Za-z0-9+/]*={0,2}$/
    return base64Pattern.test(str) && str.length > 10
}

/**
 * Get obfuscation info for debugging (safe - doesn't expose token)
 * @return {object} - Obfuscation metadata
 */
function getObfuscationInfo() {
    return {
        "method": "XOR + Base64",
        "key": "0x" + XOR_KEY.toString(16),
        "reversible": true,
        "encryption": false,
        "note": "This is obfuscation, not encryption"
    }
}
