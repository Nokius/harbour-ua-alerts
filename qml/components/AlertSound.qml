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

    readonly property string soundsDir: "/usr/share/harbour-ua-alerts/sounds/"

    // Slot -> file. 0.1.0 ships a single tone for every threat type; adding
    // a distinct sound later means dropping a file into sounds/ and pointing
    // the slot at it here. Unknown slots fall back to "alert".
    readonly property var samples: ({
        "alert": soundsDir + "alert.wav"
    })

    Audio {
        id: player
        volume: root.volume
        onErrorChanged: {
            if (error !== Audio.NoError)
                console.log("AlertSound: playback error " + error + " on " + source)
        }
    }

    function playSample(slot, vol) {
        if (!root.enabled)
            return
        var src = root.samples[slot] || root.samples["alert"]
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
