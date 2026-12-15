import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: privacyPage
    allowedOrientations: defaultAllowedOrientations

    readonly property var points: [
        qsTr("No accounts, no analytics, no tracking SDKs."),
        qsTr("Your API token is stored only on this device, obfuscated in the application's configuration storage."),
        qsTr("The token is sent only to api.alerts.in.ua over HTTPS, because that is the service it belongs to."),
        qsTr("Your region selection and settings never leave the device."),
        qsTr("No location data is collected. The app does not ask for location access."),
        qsTr("Alert data is fetched from the public alerts.in.ua API and is not shared with anyone.")
    ]

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: col.height + Theme.paddingLarge

        Column {
            id: col
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader { title: qsTr("Privacy") }

            Repeater {
                model: privacyPage.points
                Label {
                    x: Theme.horizontalPageMargin
                    width: col.width - Theme.horizontalPageMargin * 2
                    text: "• " + modelData
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.primaryColor
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: col.width - Theme.horizontalPageMargin * 2
                topPadding: Theme.paddingLarge
                text: qsTr("The upstream API provider may log requests as described in their own privacy policy.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }
        }

        VerticalScrollDecorator {}
    }
}
