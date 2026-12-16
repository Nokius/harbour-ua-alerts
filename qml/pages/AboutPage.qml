import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/Colors.js" as Colors

Page {
    id: aboutPage
    allowedOrientations: defaultAllowedOrientations

    readonly property string version: "0.1.0"

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: col.height + Theme.paddingLarge

        VerticalScrollDecorator {}

        Column {
            id: col
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: qsTr("About UA-Alert")
                description: qsTr("Version %1").arg(aboutPage.version)
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: qsTr("Real-time air raid, drone and missile alerts for Ukraine.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                horizontalAlignment: Text.AlignHCenter
            }

            // ------------------------------------------------ disclaimer
            Rectangle {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                height: disclaimer.height + Theme.paddingMedium * 2
                radius: Theme.paddingSmall
                color: Colors.fillForStatus("red", 0.15)

                Column {
                    id: disclaimer
                    width: parent.width - Theme.paddingMedium * 2
                    anchors.centerIn: parent
                    spacing: Theme.paddingSmall

                    Label {
                        width: parent.width
                        text: qsTr("Important")
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.primaryColor
                    }

                    Label {
                        width: parent.width
                        text: qsTr("This is a supplementary tool. It is not an official alert system and must not be your only source. Always follow official Ukrainian alerts, sirens and local authorities.")
                        wrapMode: Text.Wrap
                        font.pixelSize: Theme.fontSizeExtraSmall
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.secondaryColor
                    }
                }
            }

            // ------------------------------------------------ data source
            SectionHeader {
                text: qsTr("Data sources")
            }

            ValueButton {
                label: qsTr("Alert data")
                value: "alerts.in.ua"
                description: qsTr("Powered by the alerts.in.ua API")
                onClicked: Qt.openUrlExternally("https://devs.alerts.in.ua/")
            }

            ValueButton {
                label: qsTr("Boundary data")
                value: "geoBoundaries / OSM"
                description: qsTr("Oblast outlines, ODbL 1.0")
                onClicked: Qt.openUrlExternally("https://www.geoboundaries.org/")
            }

            ValueButton {
                label: qsTr("Alert sound")
                value: "Freesound #263621"
                description: qsTr("\"%1\" by deleted_user_2906614, CC0 1.0").arg("Permission to panic")
                onClicked: Qt.openUrlExternally(
                    "https://freesound.org/people/deleted_user_2906614/sounds/263621/")
            }

            // ------------------------------------------------ security
            SectionHeader {
                text: qsTr("Your API token")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: col.width - Theme.horizontalPageMargin * 2
                text: qsTr("The token is stored obfuscated on this device and is sent only to api.alerts.in.ua. It is never logged or shared. Never share your token with anyone.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }

            // ------------------------------------------------ links
            SectionHeader {
                text: qsTr("Links")
            }

            ValueButton {
                label: qsTr("Source code")
                value: "GitHub"
                onClicked: Qt.openUrlExternally("https://github.com/Nokius/harbour-ua-alerts")
            }

            ValueButton {
                label: qsTr("Report an issue")
                value: "GitHub Issues"
                onClicked: Qt.openUrlExternally("https://github.com/Nokius/harbour-ua-alerts/issues")
            }

            ValueButton {
                label: qsTr("Support alerts.in.ua")
                value: qsTr("Donate")
                onClicked: Qt.openUrlExternally("https://alerts.in.ua/")
            }

            // ------------------------------------------------ legal
            SectionHeader {
                text: qsTr("Legal")
            }

            ValueButton {
                label: qsTr("License")
                value: "MIT"
                onClicked: pageStack.push(Qt.resolvedUrl("LicensePage.qml"))
            }

            ValueButton {
                label: qsTr("Privacy")
                value: qsTr("No tracking")
                onClicked: pageStack.push(Qt.resolvedUrl("PrivacyPage.qml"))
            }

            Item {
                width: 1
                height: Theme.paddingLarge
            }
        }
    }
}
