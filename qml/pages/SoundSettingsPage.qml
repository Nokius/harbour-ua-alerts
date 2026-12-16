import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/SettingsManager.js" as Settings

/*
 * SoundSettingsPage - every alert-related setting lives here, in one place:
 * sound, volume, system notifications and vibration, each with a test
 * control. The main settings page only shows a single "Alert sounds"
 * ValueButton with a summary - no duplicated controls.
 *
 * (This page keeps the name the settings page links to: "Alert sounds".)
 */

Page {
    id: soundPage
    allowedOrientations: defaultAllowedOrientations

    // 0.1.0 ships one alert tone; the list keeps room for per-threat sounds.
    readonly property var soundKeys: [
        { key: "alert", label: qsTr("Alert tone") }
    ]

    AlertSound {
        id: alertSound
        enabled: Settings.isSoundEnabled()
        volume: Settings.getMasterVolume()
    }

    // The main settings page stays underneath this one while it is open, and
    // its "Alert sounds" row shows a summary of these values. Re-read the
    // store on activation (guarded, so the re-assignment does not fire the
    // controls' save handlers with stale sibling values).
    onStatusChanged: resyncFromStore()

    function resyncFromStore() {
        if (status !== PageStatus.Active)
            return
        Settings.beginReload()
        alertSound.enabled = Settings.isSoundEnabled()
        alertSound.volume = Settings.getMasterVolume()
        soundSwitch.checked = Settings.isSoundEnabled()
        volumeSlider.value = Math.round(Settings.getMasterVolume() * 100)
        notificationsSwitch.checked = Settings.isNotificationEnabled()
        vibrationSwitch.checked = Settings.isVibrationEnabled()
        Settings.endReload()
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: col.height + Theme.paddingLarge

        Column {
            id: col
            width: parent.width
            spacing: Theme.paddingSmall

            PageHeader {
                title: qsTr("Alert sounds")
            }

            // --------------------------------------------------- sound
            SectionHeader {
                text: qsTr("Sound")
            }

            TextSwitch {
                id: soundSwitch
                text: qsTr("Play sounds")
                checked: Settings.isSoundEnabled()
                onCheckedChanged: Settings.saveSoundSettings(checked,
                                                             volumeSlider.value / 100)
            }

            Slider {
                id: volumeSlider
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                label: qsTr("Master volume")
                minimumValue: 0
                maximumValue: 100
                stepSize: 5
                value: Math.round(Settings.getMasterVolume() * 100)
                enabled: soundSwitch.checked
                valueText: value + "%"
                onValueChanged: Settings.saveSoundSettings(soundSwitch.checked,
                                                           value / 100)
            }

            Repeater {
                model: soundKeys

                delegate: BackgroundItem {
                    width: parent.width
                    height: Theme.itemSizeMedium

                    onClicked: {
                        // Use the current switch/slider values so the test
                        // always plays exactly what is configured.
                        alertSound.enabled = soundSwitch.checked
                        alertSound.volume = volumeSlider.value / 100
                        alertSound.testSample(modelData.key)
                    }

                    Label {
                        anchors {
                            left: parent.left
                            leftMargin: Theme.horizontalPageMargin
                            verticalCenter: parent.verticalCenter
                        }
                        text: modelData.label
                        color: highlighted ? Theme.highlightColor : Theme.primaryColor
                    }
                    Label {
                        anchors {
                            right: parent.right
                            rightMargin: Theme.horizontalPageMargin
                            verticalCenter: parent.verticalCenter
                        }
                        text: qsTr("Play")
                        font.pixelSize: Theme.fontSizeExtraSmall
                        color: Theme.secondaryColor
                    }
                }
            }

            // ------------------------------------------------- notifications
            SectionHeader {
                text: qsTr("Notifications")
            }

            TextSwitch {
                id: notificationsSwitch
                text: qsTr("System notifications")
                checked: Settings.isNotificationEnabled()
                onCheckedChanged: Settings.saveNotificationSettings(checked,
                                                                    vibrationSwitch.checked)
            }

            TextSwitch {
                id: vibrationSwitch
                text: qsTr("Vibration")
                checked: Settings.isVibrationEnabled()
                enabled: notificationsSwitch.checked
                onCheckedChanged: Settings.saveNotificationSettings(notificationsSwitch.checked,
                                                                    checked)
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
                        anchors {
                            left: parent.left
                            leftMargin: Theme.horizontalPageMargin
                            verticalCenter: parent.verticalCenter
                        }
                        text: qsTr("Test vibration")
                        color: highlighted ? Theme.highlightColor : Theme.primaryColor
                    }
                    Label {
                        anchors {
                            right: parent.right
                            rightMargin: Theme.horizontalPageMargin
                            verticalCenter: parent.verticalCenter
                        }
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

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                text: qsTr("Notifications and vibration fire exactly once per alert, only for the regions you monitor. Version 0.1.0 plays one alert tone for every threat type; distinct per-threat sounds are planned for a later release.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }
        }

        VerticalScrollDecorator {}
    }
}
