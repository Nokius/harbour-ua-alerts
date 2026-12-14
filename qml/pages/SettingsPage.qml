import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: settingsPage
    allowedOrientations: defaultAllowedOrientations

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width

            PageHeader {
                title: qsTr("Settings")
            }

            // API Configuration Section
            SectionHeader {
                text: qsTr("API Configuration")
            }

            TextField {
                id: apiTokenField
                width: parent.width - Theme.paddingLarge * 2
                anchors.horizontalCenter: parent.horizontalCenter
                label: qsTr("API Token")
                placeholderText: qsTr("Enter your alerts.in.ua API token")
                text: ""  // TODO: Load from settings
                description: qsTr("Get token from devs.alerts.in.ua")
                inputMethodHints: Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                onTextChanged: saveSettings()
            }

            Button {
                text: qsTr("Test Connection")
                width: parent.width - Theme.paddingLarge * 2
                anchors.horizontalCenter: parent.horizontalCenter
                onClicked: testApiConnection()
            }

            // Notification Settings
            SectionHeader {
                text: qsTr("Notifications")
            }

            TextSwitch {
                id: enableNotifications
                width: parent.width
                text: qsTr("Enable Notifications")
                description: qsTr("Show notifications for active alerts")
                checked: true  // TODO: Load from settings
                onCheckedChanged: saveSettings()
            }

            TextSwitch {
                id: enableSound
                width: parent.width
                text: qsTr("Enable Sound Alerts")
                description: qsTr("Play sounds for new alerts")
                checked: true
                enabled: enableNotifications.checked
                onCheckedChanged: saveSettings()
            }

            TextSwitch {
                id: enableVibration
                width: parent.width
                text: qsTr("Enable Vibration")
                description: qsTr("Vibrate device on new alerts")
                checked: true
                enabled: enableNotifications.checked
                onCheckedChanged: saveSettings()
            }

            // Sound Settings
            SectionHeader {
                text: qsTr("Sound Settings")
            }

            ValueButton {
                label: qsTr("Alert Sounds")
                value: qsTr("Configure")
                description: qsTr("Customize sounds per alert type")
                onClicked: pageStack.push(Qt.resolvedUrl("SoundSettingsPage.qml"))
            }

            Slider {
                id: masterVolume
                width: parent.width - Theme.paddingLarge * 2
                anchors.horizontalCenter: parent.horizontalCenter
                label: qsTr("Master Volume")
                minimum: 0
                maximum: 100
                value: 80  // TODO: Load from settings
                stepSize: 10
                onValueChanged: saveSettings()
            }

            // Monitoring Settings
            SectionHeader {
                text: qsTr("Monitoring")
            }

            TextSwitch {
                id: backgroundMonitoring
                width: parent.width
                text: qsTr("Background Monitoring")
                description: qsTr("Check for alerts when app is closed")
                checked: true
                onCheckedChanged: saveSettings()
            }

            ValueButton {
                label: qsTr("Update Interval")
                value: "60 seconds"  // TODO: Load from settings
                description: qsTr("How often to check for new alerts")
                onClicked: showUpdateIntervalDialog()
            }

            // Region Settings
            SectionHeader {
                text: qsTr("Regions")
            }

            ValueButton {
                label: qsTr("Selected Regions")
                value: "%1 regions".arg(getSelectedRegionCount())
                description: qsTr("Choose which regions to monitor")
                onClicked: pageStack.push(Qt.resolvedUrl("RegionSelectPage.qml"))
            }

            // Advanced Settings
            SectionHeader {
                text: qsTr("Advanced")
            }

            TextSwitch {
                id: nightMode
                width: parent.width
                text: qsTr("Night Mode")
                description: qsTr("Reduce volume and notifications at night")
                checked: false
                onCheckedChanged: saveSettings()
            }

            ValueButton {
                label: qsTr("Night Mode Hours")
                value: "22:00 - 07:00"
                enabled: nightMode.checked
                description: qsTr("Quiet hours for notifications")
                onClicked: showNightHoursDialog()
            }

            ValueButton {
                label: qsTr("Clear Cache")
                value: qsTr("Clear")
                description: qsTr("Remove cached alert data")
                onClicked: clearCache()
            }

            // About
            SectionHeader {
                text: qsTr("About")
            }

            ValueButton {
                label: qsTr("About UA-Alert")
                value: "v0.1.0"
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }

            // Spacer
            Item {
                width: 1
                height: Theme.paddingXXLarge * 2
            }
        }
    }

    function saveSettings() {
        // TODO: Implement actual settings saving
        console.log("Saving settings...")
        console.log("API Token:", apiTokenField.text ? "***" : "(empty)")
        console.log("Notifications:", enableNotifications.checked)
        console.log("Sound:", enableSound.checked)
        console.log("Volume:", masterVolume.value)
    }

    function testApiConnection() {
        // TODO: Implement API test
        console.log("Testing API connection...")
    }

    function getSelectedRegionCount() {
        // TODO: Get from settings
        return 0
    }

    function showUpdateIntervalDialog() {
        // TODO: Show dialog with interval options
        console.log("Show update interval dialog")
    }

    function showNightHoursDialog() {
        // TODO: Show dialog for night mode hours
        console.log("Show night hours dialog")
    }

    function clearCache() {
        // TODO: Implement cache clearing
        console.log("Clearing cache...")
    }
}
