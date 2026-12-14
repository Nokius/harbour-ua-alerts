import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id: mapComponent
    width: parent ? parent.width : 400
    height: width * 0.68  // Maintain aspect ratio from 700x480

    // Properties
    property var alertStatus: ({})  // { uid: "R"|"Y"|"N"|"P" }
    property var selectedRegions: []  // Array of UIDs
    property bool showOnlySelected: false
    property alias hoverEnabled: mouseArea.hoverEnabled

    // Alert level colors
    readonly property color colorRed: "#FF4444"
    readonly property color colorYellow: "#FFDD00"
    readonly property color colorGreen: "#44DD44"
    readonly property color colorPartial: "#FFA500"
    readonly property color colorGray: "#CCCCCC"
    readonly property color colorNoData: "#EEEEEE"

    // Map component
    Loader {
        id: svgLoader
        anchors.fill: parent
        source: "qrc:/resources/map/ukraine_map_clean.svg"
        asynchronous: true

        onStatusChanged: {
            if (status === Loader.Ready) {
                console.log("Map loaded successfully")
                applyAlertColors()
            } else if (status === Loader.Error) {
                console.log("Map loading failed")
            }
        }
    }

    // Mouse interaction
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton

        onPositionChanged: {
            var item = mapComponent.mapItemFromPosition(mouse.x, mouse.y)
            if (item) {
                // Show tooltip with region info
                var uid = getRegionUidFromItem(item)
                if (uid) {
                    var name = API.getRegionName(uid)
                    var status = alertStatus[uid] || "N"
                    tooltip.text = name + "\n" + getStatusText(status)
                    tooltip.x = mouse.x + 10
                    tooltip.y = mouse.y - 30
                    tooltip.visible = true
                }
            } else {
                tooltip.visible = false
            }
        }

        onContainsMouseChanged: {
            if (!containsMouse) {
                tooltip.visible = false
            }
        }

        onClicked: {
            var item = mapComponent.mapItemFromPosition(mouse.x, mouse.y)
            if (item) {
                var uid = getRegionUidFromItem(item)
                if (uid) {
                    regionClicked(uid)
                }
            }
        }
    }

    // Tooltip
    Rectangle {
        id: tooltip
        visible: false
        width: tooltipText.width + Theme.paddingMedium * 2
        height: tooltipText.height + Theme.paddingMedium
        radius: Theme.paddingSmall
        color: Theme.rgba(Theme.highlightColor, 0.9)
        z: 1000

        Label {
            id: tooltipText
            anchors.centerIn: parent
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.primaryColor
            wrapMode: Text.Wrap
            maximumLineCount: 3
        }
    }

    // Signal when region is clicked
    signal regionClicked(string uid)

    // Functions
    function getRegionUidFromItem(item) {
        if (!item || !item.id) {
            return null
        }

        // Reverse lookup from SVG item ID to UID
        var mapping = {
            "khmelnytsk_obl": "3",
            "vinnytsya_obl": "4",
            "rivne_obl": "5",
            "volynska_obl": "8",
            "dnipropetrovsk_obl": "9",
            "zhytomyr_obl": "10",
            "zakarpattia_obl": "11",
            "zaporizha_obl": "12",
            "ivano-frankivsk": "13",
            "kyiv_obl": "14",
            "kirovohrad_obl": "15",
            "luhansk_obl": "16",
            "mykolaiv_obl": "17",
            "odesa_obl": "18",
            "poltava_obl": "19",
            "sumy_obl": "20",
            "ternopil_obl": "21",
            "kharkiv_obl-9": "22",
            "kherson_obl": "23",
            "cherkasy_obl": "24",
            "chernihov_obl": "25",
            "chernivtsi_obl": "26",
            "lviv_obl": "27",
            "crimea": "29",
            "sevastopil": "30",
            "kyiv": "31"
        }

        return mapping[item.id] || null
    }

    function mapItemFromPosition(x, y) {
        if (!svgLoader.item) {
            return null
        }

        // Find SVG path element at position
        var item = svgLoader.item.childAt(x, y)
        while (item) {
            if (item.tagName === "path" && item.id && item.id.indexOf("obl") >= 0) {
                return item
            }
            item = item.parent
        }
        return null
    }

    function getStatusText(status) {
        switch (status) {
            case "R": return qsTr("Red Alert")
            case "Y": return qsTr("Yellow Alert")
            case "P": return qsTr("Partial Alert")
            case "N": return qsTr("No Alert")
            default: return qsTr("No Data")
        }
    }

    function getColorForStatus(status) {
        switch (status) {
            case "R": return colorRed
            case "Y": return colorYellow
            case "P": return colorPartial
            case "N": return colorGreen
            default: return colorNoData
        }
    }

    function applyAlertColors() {
        if (!svgLoader.item) {
            return
        }

        // Get all path elements
        var paths = svgLoader.item.querySelectorAll("path")
        for (var i = 0; i < paths.length; i++) {
            var path = paths[i]
            var uid = getRegionUidFromItem(path)

            if (uid) {
                // Check if we should show this region
                var shouldShow = !showOnlySelected || selectedRegions.indexOf(uid) >= 0

                if (shouldShow && alertStatus[uid]) {
                    var status = alertStatus[uid]
                    path.fill = getColorForStatus(status)
                    path.opacity = 1.0
                } else if (shouldShow) {
                    path.fill = colorGreen  // No alert = green
                    path.opacity = 0.5
                } else {
                    path.fill = colorNoData
                    path.opacity = 0.2  // Dim non-selected regions
                }
            }
        }
    }

    function updateRegion(uid, status) {
        alertStatus[uid] = status
        applyAlertColors()
    }

    function clearAlerts() {
        alertStatus = {}
        applyAlertColors()
    }

    // Watch for changes in alert status
    onAlertStatusChanged: {
        if (svgLoader.status === Loader.Ready) {
            applyAlertColors()
        }
    }
}
