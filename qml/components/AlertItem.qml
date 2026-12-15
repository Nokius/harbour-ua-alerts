import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/Colors.js" as Colors

/*
 * AlertItem.qml - one row in the active-alert list
 */

ListItem {
    id: item

    property string regionUid: ""
    property string regionName: ""
    property string status: "N"        // R / Y / P / N
    property string alertType: ""      // air_raid, drones, ...
    property string typeName: ""
    property string notes: ""
    property var startedAt: null

    signal clicked()

    contentHeight: Theme.itemSizeMedium

    onClicked: item.clicked()

    Rectangle {
        id: badge
        anchors {
            left: parent.left
            leftMargin: Theme.horizontalPageMargin
            verticalCenter: parent.verticalCenter
        }
        width: Theme.paddingLarge
        height: Theme.paddingLarge
        radius: width / 2
        color: Colors.forStatus(item.status)
        border.color: Colors.border
        border.width: 1
    }

    Column {
        anchors {
            left: badge.right
            leftMargin: Theme.paddingMedium
            right: parent.right
            rightMargin: Theme.horizontalPageMargin
            verticalCenter: parent.verticalCenter
        }
        spacing: Theme.paddingExtraSmall

        Label {
            width: parent.width
            text: item.regionName
            font.pixelSize: Theme.fontSizeSmall
            color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
            truncationMode: TruncationMode.Elide
        }

        Label {
            width: parent.width
            text: {
                var parts = []
                if (item.typeName)
                    parts.push(item.typeName)
                parts.push(Colors.labelForStatus(item.status))
                if (item.startedAt)
                    parts.push(Qt.formatTime(item.startedAt, "hh:mm"))
                return parts.join(" · ")
            }
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            truncationMode: TruncationMode.Elide
        }
    }
}
