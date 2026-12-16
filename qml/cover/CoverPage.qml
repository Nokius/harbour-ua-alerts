import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/Colors.js" as Colors

CoverBackground {
    id: cover

    // Set from the application window (see harbour-ua-alerts.qml)
    property int alertCount: 0
    property string highestLevel: "none"      // none / partial / yellow / red
    property string regionName: ""

    signal refreshRequested()

    Column {
        anchors.fill: parent
        anchors.margins: Theme.paddingMedium
        spacing: Theme.paddingSmall

        Label {
            text: "UA-Alert"
            font.pixelSize: Theme.fontSizeExtraSmall
            font.bold: true
            color: Theme.primaryColor
        }

        Rectangle {
            width: parent.width
            height: statusLabel.height + Theme.paddingMedium
            radius: Theme.paddingSmall
            color: Colors.fillForStatus(cover.highestLevel, 0.35)

            Label {
                id: statusLabel
                anchors.centerIn: parent
                width: parent.width - Theme.paddingSmall
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: {
                    switch (cover.highestLevel) {
                    case "red":     return qsTr("RED ALERT")
                    case "yellow":  return qsTr("Yellow alert")
                    case "partial": return qsTr("Partial alert")
                    default:        return qsTr("All clear")
                    }
                }
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
                color: Theme.primaryColor
            }
        }

        Label {
            width: parent.width
            visible: cover.alertCount > 0
            text: qsTr("%n alert(s)", "", cover.alertCount)
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        Label {
            width: parent.width
            visible: cover.regionName !== ""
            text: cover.regionName
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            maximumLineCount: 1
            elide: Text.ElideRight
        }
    }

    CoverActionList {
        CoverAction {
            iconSource: "image://theme/icon-cover-refresh"
            onTriggered: cover.refreshRequested()
        }
    }
}
