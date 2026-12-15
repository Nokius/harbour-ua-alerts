import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/SettingsManager.js" as Settings

Page {
    id: soundPage
    allowedOrientations: defaultAllowedOrientations

    // Alert sound slots exposed by AlertSound.qml
    readonly property var soundKeys: [
        { key: "air_raid",   label: qsTr("Air raid") },
        { key: "drones",     label: qsTr("Drones") },
        { key: "missiles",   label: qsTr("Missiles") },
        { key: "artillery",  label: qsTr("Artillery") },
        { key: "default",    label: qsTr("General / other") }
    ]

    AlertSound {
        id: alertSound
        enabled: Settings.isSoundEnabled()
        volume: Settings.getMasterVolume()
    }

    SilicaListView {
        anchors.fill: parent
        model: soundKeys

        header: Column {
            width: parent.width

            PageHeader {
                title: qsTr("Alert sounds")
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
                onValueChanged: Settings.saveSoundSettings(soundSwitch.checked, value / 100)
            }

            SectionHeader {
                text: qsTr("Test a sound")
            }
        }

        delegate: BackgroundItem {
            width: ListView.view.width
            height: Theme.itemSizeMedium

            onClicked: alertSound.testSample(modelData.key)

            Label {
                anchors {
                    left: parent.left
                    leftMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                text: modelData.label
                font.pixelSize: Theme.fontSizeSmall
                color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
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

        footer: Label {
            x: Theme.horizontalPageMargin
            width: ListView.view.width - Theme.horizontalPageMargin * 2
            topPadding: Theme.paddingLarge
            bottomPadding: Theme.paddingLarge
            text: qsTr("Version 0.1.0 uses the same alert tone for every threat type. Distinct per-threat sounds are planned for a later release.")
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
        }

        VerticalScrollDecorator {}
    }
}
