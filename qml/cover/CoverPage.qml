import QtQuick 2.6
import Sailfish.Silica 1.0

CoverBackground {
    id: cover

    // Properties to hold alert data
    property int alertCount: 0
    property string highestLevel: "none"  // none, partial, yellow, red

    Column {
        anchors.fill: parent
        anchors.margins: Theme.paddingMedium
        spacing: Theme.paddingSmall

        // App name
        Label {
            text: "UA-Alert"
            font.pixelSize: Theme.fontSizeSmall
            font.bold: true
            color: Theme.primaryColor
        }

        // Alert status
        Rectangle {
            width: parent.width
            height: alertCountLabel.height + Theme.paddingSmall * 2
            color: getCoverColor()
            radius: Theme.paddingSmall

            Label {
                id: alertCountLabel
                anchors.centerIn: parent
                text: alertCount > 0 ? 
                    qsTr("%1 Active Alerts").arg(alertCount) : 
                    qsTr("No Alerts")
                font.pixelSize: Theme.fontSizeMedium
                font.bold: true
                color: Theme.primaryColor
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Show active regions if any alerts
        Column {
            width: parent.width
            spacing: Theme.paddingSmall / 2
            visible: alertCount > 0

            // This would be populated with actual alert data
            Label {
                width: parent.width
                text: highestLevel === "red" ? 
                    qsTr("⚠️ Red alerts active") : 
                    qsTr("⚡ Alerts in your regions")
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }
        }

        // Empty state
        Column {
            anchors.centerIn: parent
            spacing: Theme.paddingSmall
            visible: alertCount === 0

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "✓"
                font.pixelSize: Theme.fontSizeExtraLarge
                color: Theme.greenColor
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("All Clear")
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
            }
        }
    }

    function getCoverColor() {
        if (alertCount === 0) {
            return Theme.rgba(Theme.greenColor, 0.2)
        } else if (highestLevel === "red") {
            return Theme.rgba(Theme.redColor, 0.3)
        } else if (highestLevel === "yellow") {
            return Theme.rgba(Theme.yellowColor, 0.3)
        } else {
            return Theme.rgba(Theme.highlightColor, 0.2)
        }
    }
}
