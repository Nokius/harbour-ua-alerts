import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings
import "../js/Colors.js" as Colors

Page {
    id: detailsPage
    allowedOrientations: defaultAllowedOrientations

    property string regionUid: ""
    property string status: "N"

    readonly property string regionName: API.getRegionName(regionUid)

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: col.height + Theme.paddingLarge

        Column {
            id: col
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader { title: detailsPage.regionName }

            Row {
                x: Theme.horizontalPageMargin
                spacing: Theme.paddingMedium

                Rectangle {
                    width: Theme.paddingLarge
                    height: width
                    radius: width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: Colors.forStatus(detailsPage.status)
                    border.color: Colors.border
                    border.width: 1
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Colors.labelForStatus(detailsPage.status)
                    font.pixelSize: Theme.fontSizeMedium
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: qsTr("Region UID %1").arg(detailsPage.regionUid)
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }

            ButtonLayout {
                Button {
                    text: Settings.loadSelectedRegions().indexOf(detailsPage.regionUid) >= 0
                          ? qsTr("Stop monitoring")
                          : qsTr("Monitor this region")
                    onClicked: detailsPage.toggleMonitoring()
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: qsTr("Detailed threat information for a single region is fetched from alerts.in.ua. This is a supplementary source — always follow the official alerts.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }
        }

        VerticalScrollDecorator {}
    }

    function toggleMonitoring() {
        var list = Settings.loadSelectedRegions().slice()
        var i = list.indexOf(regionUid)
        if (i >= 0)
            list.splice(i, 1)
        else
            list.push(regionUid)
        Settings.saveSelectedRegions(list)
    }
}
