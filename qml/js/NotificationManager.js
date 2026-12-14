.pragma library
.import Nemo.Notifications 1.0 as Notifications

var notification = null
var lastNotificationTime = 0
var NOTIFICATION_COOLDOWN = 30000  // 30 seconds between notifications

/**
 * Initialize notification system
 */
function initialize() {
    if (notification) {
        return
    }
    
    notification = new Notifications.Notification("harbour-ua-alerts")
    notification.appName = "UA-Alert"
    notification.appIcon = "harbour-ua-alerts"
    notification.soundEnabled = true
    notification.vibrateEnabled = true
    notification.urgency = Notifications.Notification.UrgencyCritical
}

/**
 * Show alert notification
 */
function showAlertNotification(regionName, alertType, alertLevel, timestamp) {
    // Check cooldown
    var now = Date.now()
    if (now - lastNotificationTime < NOTIFICATION_COOLDOWN) {
        console.log("Notification: Cooldown active, skipping")
        return
    }
    
    initialize()
    
    // Set urgency based on alert level
    notification.urgency = alertLevel === "red" ? 
                          Notifications.Notification.UrgencyCritical :
                          Notifications.Notification.UrgencyNormal
    
    // Set notification content
    notification.summary = alertLevel === "red" ? 
                          qsTr("⚠️ RED ALERT") : 
                          qsTr("⚡ Air Raid Alert")
    
    notification.body = qsTr("%1 - %2").arg(regionName).arg(alertType)
    
    // Clear old actions and add new ones
    notification.clearActions()
    notification.addAction(qsTr("Open"), "open_app")
    notification.addAction(qsTr("Dismiss"), "dismiss")
    
    // Publish notification
    notification.publish()
    lastNotificationTime = now
    
    console.log("Notification: " + regionName + " - " + alertType + " (" + alertLevel + ")")
}

/**
 * Show all-clear notification (when alerts end)
 */
function showAllClearNotification(regionName) {
    initialize()
    
    notification.urgency = Notifications.Notification.UrgencyLow
    notification.summary = qsTr("✓ All Clear")
    notification.body = qsTr("Alerts ended in %1").arg(regionName)
    notification.soundEnabled = false  // Don't play sound for all-clear
    
    notification.clearActions()
    notification.addAction(qsTr("OK"), "dismiss")
    
    notification.publish()
    
    console.log("Notification: All clear for " + regionName)
}

/**
 * Close all notifications
 */
function closeNotifications() {
    if (notification) {
        notification.close()
    }
}

/**
 * Handle notification actions
 */
function onNotificationAction(actionId, callback) {
    if (actionId === "open_app") {
        console.log("Notification: User opened app")
        if (callback) callback("open")
    } else if (actionId === "dismiss") {
        console.log("Notification: User dismissed")
        closeNotifications()
        if (callback) callback("dismiss")
    }
}

/**
 * Test notification
 */
function sendTestNotification() {
    showAlertNotification(
        qsTr("Test Region"),
        qsTr("Test Alert"),
        "yellow",
        new Date()
    )
}
