import QtQuick 2.6
import QtMultimedia 5.6

/*
 * AlertSound.qml - plays the alert tone.
 *
 * A QML type (Audio) cannot be created from a JavaScript library, so the
 * player lives in a component and is driven through its functions.
 */

Item {
    id: root

    property bool enabled: true
    property real volume: 0.8

    // Alert slot -> installed sound file
    readonly property var samples: ({
        "air_raid":  "/usr/share/harbour-ua-alerts/sounds/air_raid.wav",
        "drones":    "/usr/share/harbour-ua-alerts/sounds/drone.wav",
        "missiles":  "/usr/share/harbour-ua-alerts/sounds/missile.wav",
        "artillery": "/usr/share/harbour-ua-alerts/sounds/artillery.wav",
        "default":   "/usr/share/harbour-ua-alerts/sounds/notification.wav"
    })

    Audio {
        id: player
        volume: root.volume
        onError: {
            if (error !== Audio.NoError)
                console.log("AlertSound: playback error " + error + " on " + source)
        }
    }

    function playSample(slot, vol) {
        if (!root.enabled)
            return
        var src = root.samples[slot] || root.samples["default"]
        if (String(player.source) !== src)
            player.source = src
        player.volume = (vol === undefined) ? root.volume : vol
        player.stop()
        player.play()
    }

    // Kept for API compatibility with earlier code paths.
    function playAlert(slot, level, vol) {
        playSample(slot, vol)
    }

    function stop() {
        player.stop()
    }

    function testSample(slot) {
        playSample(slot, Math.max(0.15, root.volume))
    }
}
