import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings

Page {
    id: settingsPage
    allowedOrientations: defaultAllowedOrientations

    property bool tokenConfigured: Settings.hasValidToken()
    property bool testRunning: false
    property string testResult: ""
    // Count shown on the "Monitored regions" row; re-read on activation
    // (a one-shot binding would show a stale number after the region page).
    property var regionCount: Settings.loadSelectedRegions().length

    // This page stays on the stack while the user opens "Alert sounds" or
    // picks regions. Those are separate pages that write the SAME settings,
    // so the one-shot `checked:`/`value:` bindings above are stale by the
    // time the user comes back. Re-read the store on activation. The reload
    // guard stops the re-assignment from firing each control's save handler
    // (which would otherwise write the *sibling* control's stale value back).
    onStatusChanged: resyncFromStore()

    // Re-display everything from the store on activation. A plain function
    // call, not inline statements, keeps the handler trivially parseable.
    function resyncFromStore() {
        if (status !== PageStatus.Active)
            return
        Settings.beginReload()
        tokenConfigured = Settings.hasValidToken()
        regionCount = Settings.loadSelectedRegions().length
        notificationsSwitch.checked = Settings.isNotificationEnabled()
        vibrationSwitch.checked = Settings.isVibrationEnabled()
        soundSwitch.checked = Settings.isSoundEnabled()
        volumeSlider.value = Math.round(Settings.getMasterVolume() * 100)
        intervalCombo.currentIndex = comboIndexFor(Settings.getPollingInterval())
        Settings.endReload()
    }

    // The interval combo's index for a stored value (a plain function, not a
    // block expression: `{ ... }` after `=` would parse as an object literal
    // and break the page).
    function comboIndexFor(v) {
        var opts = [30, 60, 120, 300, 600]
        var i = opts.indexOf(v)
        return i >= 0 ? i : 1
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width

            PageHeader {
                title: qsTr("Settings")
            }

            // ------------------------------------------------ API token
            SectionHeader {
                text: qsTr("API access")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: qsTr("Enter your alerts.in.ua API token. It is stored obfuscated on this device and sent only to api.alerts.in.ua. Without a token the app cannot fetch alerts.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }

            TextField {
                id: tokenField
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                label: qsTr("alerts.in.ua API token")
                placeholderText: qsTr("Paste your token")
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhNoAutoUppercase
                                  | Qt.ImhNoPredictiveText
                                  | Qt.ImhHiddenText
                description: qsTr("Stored obfuscated on this device and only sent to api.alerts.in.ua")
            }

            ButtonLayout {
                Button {
                    text: qsTr("Save")
                    enabled: tokenField.text.length > 0
                    onClicked: {
                        if (Settings.saveToken(tokenField.text)) {
                            tokenField.text = ""
                            settingsPage.tokenConfigured = true
                            settingsPage.testResult = qsTr("Token saved")
                        } else {
                            settingsPage.testResult = qsTr("Token rejected: expected a long alphanumeric value")
                        }
                    }
                }

                Button {
                    text: settingsPage.testRunning ? qsTr("Testing…") : qsTr("Test")
                    enabled: !settingsPage.testRunning && Settings.hasValidToken()
                    onClicked: settingsPage.testConnection()
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: settingsPage.tokenConfigured
                      ? qsTr("A token is configured")
                      : qsTr("No token configured")
                color: settingsPage.tokenConfigured ? Theme.highlightColor
                                                    : Theme.secondaryColor
                font.pixelSize: Theme.fontSizeExtraSmall
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                visible: settingsPage.testResult !== ""
                text: settingsPage.testResult
                wrapMode: Text.Wrap
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeExtraSmall
            }

            ButtonLayout {
                Button {
                    text: qsTr("Clear token")
                    enabled: settingsPage.tokenConfigured
                    onClicked: {
                        Settings.saveToken("")
                        settingsPage.tokenConfigured = false
                        settingsPage.testResult = qsTr("Token removed")
                    }
                }

                Button {
                    text: qsTr("Get a token")
                    onClicked: Qt.openUrlExternally("https://devs.alerts.in.ua/")
                }
            }

            // ------------------------------------------------ regions
            SectionHeader {
                text: qsTr("Regions")
            }

            ValueButton {
                label: qsTr("Monitored regions")
                value: qsTr("%n selected", "", settingsPage.regionCount)
                onClicked: pageStack.push(Qt.resolvedUrl("RegionSelectPage.qml"))
            }

            // ------------------------------------------------ alerts
            SectionHeader {
                text: qsTr("Alerts")
            }

            TextSwitch {
                id: notificationsSwitch
                text: qsTr("System notifications")
                checked: Settings.isNotificationEnabled()
                onCheckedChanged: Settings.saveNotificationSettings(checked, vibrationSwitch.checked)
            }

            TextSwitch {
                id: vibrationSwitch
                text: qsTr("Vibration")
                checked: Settings.isVibrationEnabled()
                enabled: notificationsSwitch.checked
                onCheckedChanged: Settings.saveNotificationSettings(notificationsSwitch.checked, checked)
            }

            // A test control so users can find out whether the device's
            // vibrator works, without waiting for a real alert.
            Item {
                height: (Settings.vibratorSupported() && notificationsSwitch.checked)
                        ? Theme.itemSizeMedium : 0
                visible: height > 0

                BackgroundItem {
                    width: parent.width
                    height: parent.height
                    onClicked: Settings.vibrateTest()

                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: Theme.horizontalPageMargin
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Test vibration")
                        color: highlighted ? Theme.highlightColor : Theme.primaryColor
                    }
                    Label {
                        anchors.right: parent.right
                        anchors.rightMargin: Theme.horizontalPageMargin
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Play")
                        font.pixelSize: Theme.fontSizeExtraSmall
                        color: Theme.secondaryColor
                    }
                }
            }

            // Shown when the platform/module provides no usable vibrator.
            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                visible: text.length > 0 && notificationsSwitch.checked
                text: Settings.vibrationNote()
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }

            TextSwitch {
                id: soundSwitch
                text: qsTr("Sound")
                checked: Settings.isSoundEnabled()
                onCheckedChanged: Settings.saveSoundSettings(checked,
                                                             volumeSlider.value / 100)
            }

            Slider {
                id: volumeSlider
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                label: qsTr("Volume")
                minimumValue: 0
                maximumValue: 100
                stepSize: 5
                value: Math.round(Settings.getMasterVolume() * 100)
                enabled: soundSwitch.checked
                valueText: value + "%"
                onValueChanged: {
                    if (soundSwitch.checked)
                        Settings.saveSoundSettings(true, value / 100)
                }
            }

            ValueButton {
                label: qsTr("Alert sounds")
                value: qsTr("Configure")
                onClicked: pageStack.push(Qt.resolvedUrl("SoundSettingsPage.qml"))
            }

            // ------------------------------------------------ polling
            SectionHeader {
                text: qsTr("Background updates")
            }

            ComboBox {
                id: intervalCombo
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                label: qsTr("Polling interval")
                currentIndex: {
                    var v = Settings.getPollingInterval()
                    var opts = [30, 60, 120, 300, 600]
                    var i = opts.indexOf(v)
                    return i >= 0 ? i : 1
                }
                menu: ContextMenu {
                    Repeater {
                        model: ["30 s", "60 s", "2 min", "5 min", "10 min"]
                        MenuItem {
                            text: modelData
                            onClicked: Settings.savePollingInterval(
                                           [30, 60, 120, 300, 600][index])
                        }
                    }
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: qsTr("The app polls alerts.in.ua while it is open. Please keep the official channels available as well.")
                wrapMode: Text.Wrap
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeExtraSmall
            }

            // ------------------------------------------------ about
            SectionHeader {
                text: qsTr("About")
            }

            ValueButton {
                label: qsTr("About UA-Alert")
                value: "0.1.0"
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
        }
    }

    function testConnection() {
        testRunning = true
        testResult = ""
        API.getActiveAlertsStatus(Settings.loadToken(), function (err, body) {
            settingsPage.testRunning = false
            if (err)
                settingsPage.testResult = qsTr("Failed: %1").arg(err.message)
            else
                settingsPage.testResult = qsTr("Connection OK (%1 regions reported)")
                                      .arg(body ? body.length : 0)
        })
    }
}
