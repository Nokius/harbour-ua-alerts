import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings
import "../js/Colors.js" as Colors

/*
 * RegionDetailsPage - the status of one oblast.
 *
 * Opened by passing { regionUid, alertStatus }. The indicator uses the passed
 * status, so it matches the situation the user tapped (red on the map or a
 * red list row both pass their live status). "Monitor this region" reads the
 * selection live and refreshes on activation, so its label is always correct.
 */

Page {
    id: detailsPage
    allowedOrientations: defaultAllowedOrientations

    property string regionUid: ""
    property string alertStatus: "N"    // R / Y / P / N, supplied at open

    readonly property string regionName: API.getRegionName(regionUid)

    // Whether this region is monitored; refreshed so the button label is
    // correct whenever the page is (re)shown.
    property bool monitored: false

    Component.onCompleted: refreshMonitored()
    onStatusChanged: {
        if (status === PageStatus.Active)
            refreshMonitored()
    }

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
                    color: Colors.forStatus(detailsPage.alertStatus)
                    border.color: Colors.border
                    border.width: 1
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Colors.labelForStatus(detailsPage.alertStatus)
                    font.pixelSize: Theme.fontSizeMedium
                    color: Theme.primaryColor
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
                    text: detailsPage.monitored ? qsTr("Stop monitoring")
                                                 : qsTr("Monitor this region")
                    onClicked: detailsPage.toggleMonitoring()
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                text: qsTr("This shows the region's current alert level as seen when you opened it. This is a supplementary source — always follow the official alerts.")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }
        }

        VerticalScrollDecorator {}
    }

    function refreshMonitored() {
        monitored = Settings.loadSelectedRegions().indexOf(regionUid) >= 0
    }

    function toggleMonitoring() {
        var list = Settings.loadSelectedRegions().slice()
        var i = list.indexOf(regionUid)
        if (i >= 0)
            list.splice(i, 1)
        else
            list.push(regionUid)
        Settings.saveSelectedRegions(list)
        monitored = (i < 0)   // now monitored iff we just added it
    }
}
