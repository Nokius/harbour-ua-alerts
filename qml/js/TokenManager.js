.pragma library

/*
 * TokenManager.js - obfuscation for the alerts.in.ua API token
 *
 * NOTE: this is obfuscation, not encryption. Its only purpose is to keep
 * the token from appearing as plain text in the device configuration store
 * and in backups.
 *
 * Base64 is implemented here because Qt.btoa()/Qt.atob() are not available
 * on Qt 5.6.
 */

var XOR_KEY = 0x5A

var B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

function base64Encode(bytes) {
    var out = ""
    var i = 0
    while (i < bytes.length) {
        var b0 = bytes[i++] & 0xff
        var b1 = i < bytes.length ? bytes[i++] & 0xff : NaN
        var b2 = i < bytes.length ? bytes[i++] & 0xff : NaN

        out += B64.charAt(b0 >> 2)
        if (isNaN(b1)) {
            out += B64.charAt((b0 & 3) << 4) + "=="
            break
        }
        out += B64.charAt(((b0 & 3) << 4) | (b1 >> 4))
        if (isNaN(b2)) {
            out += B64.charAt((b1 & 15) << 2) + "="
            break
        }
        out += B64.charAt(((b1 & 15) << 2) | (b2 >> 6))
        out += B64.charAt(b2 & 63)
    }
    return out
}

function base64Decode(str) {
    var clean = str.replace(/[^A-Za-z0-9+/]/g, "")
    var out = []
    var i = 0
    while (i + 3 < clean.length + 1 && i < clean.length) {
        var c0 = B64.indexOf(clean.charAt(i++))
        var c1 = i < clean.length ? B64.indexOf(clean.charAt(i++)) : -1
        var c2 = i < clean.length ? B64.indexOf(clean.charAt(i++)) : -1
        var c3 = i < clean.length ? B64.indexOf(clean.charAt(i++)) : -1
        if (c0 < 0 || c1 < 0)
            break
        out.push(((c0 << 2) | (c1 >> 4)) & 0xff)
        if (c2 >= 0)
            out.push(((c1 << 4) | (c2 >> 2)) & 0xff)
        if (c3 >= 0)
            out.push(((c2 << 6) | c3) & 0xff)
    }
    return out
}

/**
 * Obfuscate a token for storage.
 * @param {string} token plain text
 * @return {string} base64 of XOR'ed UTF-8-less bytes
 */
function obfuscateToken(token) {
    if (!token || token.length === 0)
        return ""
    var bytes = []
    for (var i = 0; i < token.length; ++i)
        bytes.push((token.charCodeAt(i) ^ XOR_KEY) & 0xff)
    return base64Encode(bytes)
}

/**
 * Reverse obfuscateToken().
 */
function deobfuscateToken(obfuscated) {
    if (!obfuscated || obfuscated.length === 0)
        return ""
    try {
        var bytes = base64Decode(obfuscated)
        var out = ""
        for (var i = 0; i < bytes.length; ++i)
            out += String.fromCharCode(bytes[i] ^ XOR_KEY)
        return out
    } catch (e) {
        console.log("TokenManager: deobfuscation failed: " + e)
        return ""
    }
}

function isObfuscated(str) {
    if (!str || str.length === 0)
        return false
    return /^[A-Za-z0-9+/]+={0,2}$/.test(str) && str.length > 10
}
