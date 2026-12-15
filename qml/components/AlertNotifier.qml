import QtQuick 2.6
import Nemo.Notifications 1.0

/*
 * AlertNotifier.qml - publishes system notifications.
 *
 * Notification is a QML type, so it is declared here rather than being
 * created from a JavaScript library.
 */

Item {
    id: root

    property int cooldownMs: 30000
    property double lastPublished: 0

    Notification {
        id: notification
        appName: "UA-Alert"
        appIcon: "harbour-ua-alerts"
        expireTimeout: 10000
        // The system plays this file, so the alert tone is heard even when
        // the application is not in the foreground.
        sound: "/usr/share/harbour-ua-alerts/sounds/alert.wav"
    }

    function publishAlert(title, body, critical) {
        var now = Date.now()
        if (lastPublished !== 0 && now - lastPublished < root.cooldownMs)
            return
        lastPublished = now

        notification.summary = title
        notification.previewSummary = title
        notification.body = body
        notification.previewBody = body
        notification.publish()
    }

    function allClear(regionName) {
        notification.summary = qsTr("All clear")
        notification.previewSummary = qsTr("All clear")
        notification.body = qsTr("Alerts have ended in %1").arg(regionName)
        notification.previewBody = notification.body
        notification.publish()
        lastPublished = 0
    }

    function clear() {
        notification.close()
        lastPublished = 0
    }
}
