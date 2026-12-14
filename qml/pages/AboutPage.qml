import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: aboutPage
    allowedOrientations: defaultAllowedOrientations

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge
            padding: Theme.paddingLarge

            PageHeader {
                title: qsTr("About UA-Alert")
            }

            // App logo/icon placeholder
            Rectangle {
                width: Theme.itemSizeLarge
                height: Theme.itemSizeLarge
                radius: Theme.paddingMedium
                color: Theme.rgba(Theme.highlightColor, 0.2)
                anchors.horizontalCenter: parent.horizontalCenter

                Label {
                    anchors.centerIn: parent
                    text: "🇺🇦"
                    font.pixelSize: Theme.fontSizeExtraLarge
                }
            }

            // App name and version
            Label {
                width: parent.width
                text: qsTr("UA-Alert")
                font.pixelSize: Theme.fontSizeExtraLarge
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                color: Theme.highlightColor
            }

            Label {
                width: parent.width
                text: qsTr("Version 0.1.0")
                font.pixelSize: Theme.fontSizeSmall
                horizontalAlignment: Text.AlignHCenter
                color: Theme.secondaryColor
            }

            // Description
            Label {
                width: parent.width
                text: qsTr("Real-time air raid alerts for Ukraine")
                font.pixelSize: Theme.fontSizeMedium
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }

            // Important disclaimer
            Rectangle {
                width: parent.width
                height: disclaimerColumn.height + Theme.paddingLarge * 2
                color: Theme.rgba(Theme.redColor, 0.1)
                radius: Theme.paddingSmall

                Column {
                    id: disclaimerColumn
                    width: parent.width - Theme.paddingLarge * 2
                    anchors.centerIn: parent
                    spacing: Theme.paddingSmall

                    Label {
                        width: parent.width
                        text: qsTr("⚠️ IMPORTANT DISCLAIMER")
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: true
                        color: Theme.redColor
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Label {
                        width: parent.width
                        text: qsTr("This is a supplementary tool and should NOT be your primary alert system. Always use official alerts and follow local authorities.")
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.redColor
                    }
                }
            }

            // API attribution
            SectionHeader {
                text: qsTr("Data Source")
            }

            ValueButton {
                label: qsTr("API Provider")
                value: "alerts.in.ua"
                description: qsTr("Powered by alerts.in.ua API")
                onClicked: Qt.openUrlExternally("https://alerts.in.ua")
            }

            ValueButton {
                label: qsTr("API Documentation")
                value: "devs.alerts.in.ua"
                onClicked: Qt.openUrlExternally("https://devs.alerts.in.ua")
            }

            // Features
            SectionHeader {
                text: qsTr("Features")
            }

            Label {
                width: parent.width
                text: qsTr("• Real-time alert monitoring\n• Multiple region selection\n• Distinct sounds per alert type\n• Interactive map visualization\n• Background notifications\n• Cover UI integration")
                font.pixelSize: Theme.fontSizeSmall
                wrapMode: Text.Wrap
            }

            // Credits
            SectionHeader {
                text: qsTr("Credits")
            }

            Label {
                width: parent.width
                text: qsTr("• alerts.in.ua team - API data\n• Material Icons - Icons\n• SailfishOS community - Platform")
                font.pixelSize: Theme.fontSizeSmall
                wrapMode: Text.Wrap
            }

            // Sound Attribution
            SectionHeader {
                text: qsTr("Sound Attribution")
            }

            ValueButton {
                label: qsTr("Alert Sounds")
                value: qsTr("Freesound.org (CC0)")
                description: qsTr("by deleted_user_2906614")
                onClicked: Qt.openUrlExternally("https://freesound.org/people/deleted_user_2906614/sounds/263621/")
            }

            // Links
            SectionHeader {
                text: qsTr("Links")
            }

            ValueButton {
                label: qsTr("Source Code")
                value: "GitHub"
                description: qsTr("View on GitHub")
                onClicked: Qt.openUrlExternally("https://github.com/ua-alert")
            }

            ValueButton {
                label: qsTr("Report Issue")
                value: "GitHub Issues"
                onClicked: Qt.openUrlExternally("https://github.com/ua-alert/issues")
            }

            // Legal
            SectionHeader {
                text: qsTr("Legal")
            }

            ValueButton {
                label: qsTr("License")
                value: "MIT License"
                onClicked: showLicense()
            }

            ValueButton {
                label: qsTr("Privacy")
                value: qsTr("No tracking, no data collection")
                onClicked: showPrivacy()
            }

            // Support
            SectionHeader {
                text: qsTr("Support")
            }

            Label {
                width: parent.width
                text: qsTr("This is a community project. Support alerts.in.ua to keep the API running.")
                font.pixelSize: Theme.fontSizeSmall
                wrapMode: Text.Wrap
            }

            Button {
                text: qsTr("Support alerts.in.ua")
                width: parent.width
                onClicked: Qt.openUrlExternally("https://alerts.in.ua/support")
            }

            // Spacer
            Item {
                width: 1
                height: Theme.paddingXXLarge * 2
            }
        }
    }

    function showLicense() {
        pageStack.push(Qt.resolvedUrl("LicensePage.qml"))
    }

    function showPrivacy() {
        pageStack.push(Qt.resolvedUrl("PrivacyPage.qml"))
    }
}
