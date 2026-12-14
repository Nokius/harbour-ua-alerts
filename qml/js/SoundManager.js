.pragma library
.import QtMultimedia 5.6 as Multimedia

/**
 * SoundManager - Alert Sound Playback
 * Manages audio playback for different alert types
 */

// Sound file mappings
var ALERT_SOUNDS = {
    "air_raid": "qrc:/sounds/air_raid.wav",
    "drones": "qrc:/sounds/drone.wav",
    "missiles": "qrc:/sounds/missile.wav",
    "artillery": "qrc:/sounds/artillery.wav",
    "default": "qrc:/sounds/notification.wav"
}

// Audio players cache
var players = {}
var masterVolume = 0.8
var soundEnabled = true

/**
 * Initialize sound manager
 * Pre-loads all alert sounds
 */
function initialize() {
    console.log("SoundManager: Initializing...")
    
    for (var alertType in ALERT_SOUNDS) {
        try {
            var player = new Multimedia.Audio()
            player.source = ALERT_SOUNDS[alertType]
            player.volume = masterVolume
            player.loops = 1
            players[alertType] = player
            
            player.onErrorChanged.connect(function() {
                if (this.error !== Multimedia.Audio.NoError) {
                    console.log("SoundManager: Error loading " + this.source)
                }
            })
            
        } catch (e) {
            console.log("SoundManager: Failed to create player for " + alertType)
        }
    }
    
    console.log("SoundManager: Initialized " + Object.keys(players).length + " sounds")
}

/**
 * Play alert sound for specific threat type
 * @param {string} alertType - Type of alert (air_raid, drones, etc.)
 * @param {string} alertLevel - Alert level (red, yellow)
 * @param {number} volume - Volume override (0.0-1.0)
 */
function playAlert(alertType, alertLevel, volume) {
    if (!soundEnabled) {
        console.log("SoundManager: Sounds disabled")
        return
    }
    
    // Get or create player for this alert type
    var player = players[alertType]
    
    if (!player) {
        console.log("SoundManager: No sound for " + alertType + ", using default")
        player = players["default"]
    }
    
    if (!player) {
        console.log("SoundManager: No audio player available")
        return
    }
    
    // Stop any currently playing sound
    stopAllSounds()
    
    // Set volume
    player.volume = volume !== undefined ? volume : masterVolume
    
    // Play the sound
    try {
        player.play()
        console.log("SoundManager: Playing " + alertType + " (level: " + alertLevel + ")")
    } catch (e) {
        console.log("SoundManager: Play error: " + e.toString())
    }
}

/**
 * Stop all currently playing sounds
 */
function stopAllSounds() {
    for (var type in players) {
        if (players[type].playing) {
            players[type].stop()
        }
    }
}

/**
 * Set master volume (0.0 - 1.0)
 */
function setMasterVolume(volume) {
    masterVolume = Math.max(0.0, Math.min(1.0, volume))
    
    for (var type in players) {
        players[type].volume = masterVolume
    }
    
    console.log("SoundManager: Volume set to " + (masterVolume * 100) + "%")
}

/**
 * Enable/disable sounds
 */
function setSoundEnabled(enabled) {
    soundEnabled = enabled
    console.log("SoundManager: Sounds " + (enabled ? "enabled" : "disabled"))
}

/**
 * Test sound playback
 * @param {string} alertType - Type to test
 */
function testSound(alertType) {
    console.log("SoundManager: Testing " + alertType)
    playAlert(alertType, "test", 0.5)
}

/**
 * Get list of available alert types
 */
function getAvailableSounds() {
    return Object.keys(ALERT_SOUNDS)
}

/**
 * Check if a sound is available
 */
function hasSound(alertType) {
    return ALERT_SOUNDS.hasOwnProperty(alertType)
}

// Auto-initialize when module is loaded
initialize()
