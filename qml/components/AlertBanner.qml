import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/Colors.js" as Colors

/*
 * AlertBanner.qml - headline banner shown when alerts are active
 */

Rectangle {
    id: banner

    property int alertCount: 0
    property string highestLevel: "none"   // none / partial / yellow / red

    width: parent ? parent.width : implicitWidth
    height: column.height + Theme.paddingMedium * 2
    color: Colors.fillForStatus(highestLevel, 0.20)

    Column {
        id: column
        width: parent.width - Theme.horizontalPageMargin * 2
        anchors.centerIn: parent
        spacing: Theme.paddingSmall

        Label {
            width: parent.width
            text: {
                switch (banner.highestLevel) {
                case "red":     return qsTr("Red alert active")
                case "yellow":  return qsTr("Yellow alert active")
                case "partial": return qsTr("Partial alert active")
                default:        return qsTr("No alerts")
                }
            }
            font.pixelSize: Theme.fontSizeMedium
            font.bold: true
            color: Theme.primaryColor
            wrapMode: Text.Wrap
        }

        Label {
            width: parent.width
            visible: banner.alertCount > 0
            text: qsTr("%n active alert(s) in your regions", "", banner.alertCount)
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            wrapMode: Text.Wrap
        }
    }
}
