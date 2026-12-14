import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: mainPage
    allowedOrientations: defaultAllowedOrientations

    // Property to hold active alerts
    property var activeAlerts: []
    property bool isLoading: false

    // Pull-down menu
    PullDownMenu {
        MenuItem {
            text: qsTr("Settings")
            onClicked: pageStack.push(Qt.resolvedUrl("pages/SettingsPage.qml"))
        }
        MenuItem {
            text: qsTr("Region Selection")
            onClicked: pageStack.push(Qt.resolvedUrl("pages/RegionSelectPage.qml"))
        }
        MenuItem {
            text: qsTr("About")
            onClicked: pageStack.push(Qt.resolvedUrl("pages/AboutPage.qml"))
        }
        MenuItem {
            text: isLoading ? qsTr("Refreshing...") : qsTr("Refresh")
            enabled: !isLoading
            onClicked: loadAlerts()
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge

            // Header with alert count
            PageHeader {
                title: qsTr("UA-Alert")
                description: activeAlerts.length > 0 ? 
                    qsTr("%1 active alert(s)").arg(activeAlerts.length) : 
                    qsTr("No active alerts")
            }

            // Alert status banner
            AlertBanner {
                width: parent.width
                visible: activeAlerts.length > 0
                alertCount: activeAlerts.length
                highestAlertLevel: getHighestAlertLevel()
            }

            // Map preview section
            SectionHeader {
                text: qsTr("Map View")
                visible: !isLoading && activeAlerts.length === 0
            }

            // Placeholder for map (to be implemented)
            Rectangle {
                width: parent.width
                height: Theme.itemSizeLarge * 3
                color: Theme.rgba(Theme.highlightColor, 0.1)
                radius: Theme.paddingSmall

                Label {
                    anchors.centerIn: parent
                    text: qsTr("Interactive Map\n(Coming Soon)")
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeMedium
                }
            }

            // Active alerts list
            SectionHeader {
                text: qsTr("Active Alerts")
                visible: activeAlerts.length > 0
            }

            Repeater {
                model: activeAlerts

                AlertItem {
                    width: parent.width
                    alertData: modelData
                    onClicked: {
                        // Show alert details
                        console.log("Alert clicked:", modelData)
                    }
                }
            }

            // Empty state
            EmptyState {
                width: parent.width
                visible: !isLoading && activeAlerts.length === 0
                title: qsTr("All Clear")
                description: qsTr("No active alerts in your selected regions")
                image: "image://theme/icon-cover-calendar"
            }

            // Loading indicator
            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: isLoading
                running: isLoading
                size: BusyIndicatorSize.Large
            }
        }
    }

    Component.onCompleted: {
        loadAlerts()
    }

    function loadAlerts() {
        if (isLoading) return

        isLoading = true
        console.log("Loading alerts...")

        // TODO: Implement actual API call
        // This is a placeholder for the API integration
        setTimeout(function() {
            // Simulated data for development
            activeAlerts = []
            isLoading = false
        }, 1000)
    }

    function getHighestAlertLevel() {
        // Determine highest alert level from active alerts
        if (activeAlerts.length === 0) return "none"
        
        for (var i = 0; i < activeAlerts.length; i++) {
            if (activeAlerts[i].alert_level === "red") return "red"
        }
        for (var i = 0; i < activeAlerts.length; i++) {
            if (activeAlerts[i].alert_level === "yellow") return "yellow"
        }
        return "partial"
    }

    function setTimeout(callback, delay) {
        var timer = Qt.callLater(callback)
    }
}
