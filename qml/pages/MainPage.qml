import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings
import "../js/Colors.js" as Colors

Page {
    id: mainPage
    allowedOrientations: defaultAllowedOrientations

    property var selectedRegions: Settings.loadSelectedRegions()
    property var statusMap: ({})
    property var alertList: []
    property bool isLoading: false
    property string lastError: ""
    property var lastUpdated: null
    property bool hasToken: Settings.hasValidToken()

    // Consumed by the application window to update the cover
    signal summaryChanged(int count, string level, string region)

    AlertSound {
        id: alertSound
        enabled: Settings.isSoundEnabled()
        volume: Settings.getMasterVolume()
    }

    AlertNotifier {
        id: notifier
    }

    // ------------------------------------------------------------------ UI
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height + Theme.paddingLarge

        PullDownMenu {
            MenuItem {
                text: qsTr("Settings")
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
            }
            MenuItem {
                text: qsTr("Regions")
                onClicked: pageStack.push(Qt.resolvedUrl("RegionSelectPage.qml"))
            }
            MenuItem {
                text: qsTr("About")
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
            MenuItem {
                text: qsTr("Refresh")
                enabled: !mainPage.isLoading
                onClicked: mainPage.refresh()
            }
        }

        Column {
            id: content
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: qsTr("UA-Alert")
                description: mainPage.lastUpdated
                             ? qsTr("Updated %1").arg(Qt.formatTime(mainPage.lastUpdated, "hh:mm:ss"))
                             : qsTr("Not updated yet")
            }

            AlertBanner {
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                alertCount: mainPage.alertList.length
                highestLevel: mainPage.highestLevel()
            }

            // -------------------------------------------------- map
            SectionHeader {
                text: qsTr("Ukraine")
            }

            UkraineMap {
                id: map
                x: Theme.horizontalPageMargin
                width: parent.width - Theme.horizontalPageMargin * 2
                height: width * 0.68
                selectedRegions: mainPage.selectedRegions
                onRegionClicked: pageStack.push(Qt.resolvedUrl("RegionDetailsPage.qml"),
                                                { "regionUid": uid })
            }

            // legend
            Row {
                x: Theme.horizontalPageMargin
                spacing: Theme.paddingMedium
                Repeater {
                    model: [
                        { c: Colors.red,     t: qsTr("Red") },
                        { c: Colors.yellow,  t: qsTr("Yellow") },
                        { c: Colors.partial, t: qsTr("Partial") },
                        { c: Colors.green,   t: qsTr("Clear") }
                    ]
                    Row {
                        spacing: Theme.paddingSmall
                        Rectangle {
                            width: Theme.paddingSmall
                            height: width
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: modelData.c
                        }
                        Label {
                            text: modelData.t
                            font.pixelSize: Theme.fontSizeExtraSmall
                            color: Theme.secondaryColor
                        }
                    }
                }
            }

            // -------------------------------------------------- alerts
            SectionHeader {
                text: qsTr("Active alerts")
                visible: mainPage.alertList.length > 0
            }

            Column {
                width: parent.width
                Repeater {
                    model: mainPage.alertList
                    AlertItem {
                        width: parent.width
                        regionUid: modelData.uid
                        regionName: modelData.name
                        status: modelData.status
                        typeName: modelData.typeName
                        onClicked: pageStack.push(Qt.resolvedUrl("RegionDetailsPage.qml"),
                                                  { "regionUid": modelData.uid })
                    }
                }
            }

            // -------------------------------------------------- states
            ViewPlaceholder {
                enabled: !mainPage.isLoading
                         && mainPage.alertList.length === 0
                         && mainPage.lastError === ""
                text: qsTr("All clear")
                hintText: qsTr("No active alerts in the regions you monitor")
            }

            ViewPlaceholder {
                enabled: mainPage.lastError !== ""
                text: qsTr("Could not update")
                hintText: mainPage.lastError
            }

            ViewPlaceholder {
                enabled: !mainPage.hasToken
                text: qsTr("API token needed")
                hintText: qsTr("Add your alerts.in.ua API token in Settings")
            }

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                size: BusyIndicatorSize.Medium
                running: mainPage.isLoading
                visible: running
            }

            Item {
                width: 1
                height: Theme.paddingLarge
            }
        }

        VerticalScrollDecorator {}
    }

    // ------------------------------------------------------------ polling
    Timer {
        id: pollTimer
        interval: Math.max(30, Settings.getPollingInterval()) * 1000
        repeat: true
        running: mainPage.hasToken
        triggeredOnStart: true
        onTriggered: mainPage.refresh()
    }

    Component.onCompleted: refresh()

    onStatusChanged: {
        if (status !== PageStatus.Active)
            return

        // pick up changes made on the settings / region pages
        hasToken = Settings.hasValidToken()
        selectedRegions = Settings.loadSelectedRegions()
        pollTimer.interval = Math.max(30, Settings.getPollingInterval()) * 1000

        if (hasToken)
            refresh()
    }

    // ------------------------------------------------------------ logic
    function refresh() {
        if (isLoading)
            return
        var token = Settings.loadToken()
        if (!token) {
            lastError = qsTr("No API token configured")
            return
        }

        isLoading = true
        lastError = ""

        API.getActiveAlertsStatus(token, function (err, body) {
            mainPage.isLoading = false
            if (err) {
                mainPage.lastError = err.message
                return
            }
            mainPage.applyStatus(body)
        })
    }

    function applyStatus(statusString) {
        var statuses = {}
        for (var i = 0; i < statusString.length; ++i) {
            var uid = String(i + 1)
            var c = statusString.charAt(i)
            if (c === " " || c === "")
                continue
            statuses[uid] = c
        }

        var list = []
        var changed = []

        for (var n = 0; n < selectedRegions.length; ++n) {
            var rUid = selectedRegions[n]
            var st = statuses[rUid] || "N"
            if (st !== "N" && st !== " ") {
                list.push({
                    uid: rUid,
                    name: API.getRegionName(rUid),
                    status: st,
                    typeName: ""
                })
                if (statusMap[rUid] !== st)
                    changed.push(rUid)
            } else if (statusMap[rUid] && statusMap[rUid] !== "N") {
                // alert cleared
                changed.push(rUid)
            }
        }

        // sort: red first
        list.sort(function (a, b) {
            var rank = { "R": 0, "Y": 1, "P": 2, "N": 3 }
            return rank[a.status] - rank[b.status]
        })

        statusMap = statuses
        alertList = list
        lastUpdated = new Date()

        // redraw the map
        map.alertStatus = statuses

        // publish state so the cover can show it
        summaryChanged(list.length, highestLevel(),
                       list.length > 0 ? list[0].name : "")

        // sound + system notification for new/changed alerts
        for (var c = 0; c < changed.length; ++c)
            notifyRegion(changed[c], statuses[changed[c]] || "N")
    }

    function notifyRegion(uid, status) {
        var name = API.getRegionName(uid)
        if (status === "N") {
            if (Settings.isNotificationEnabled())
                notifier.allClear(name)
            return
        }
        if (Settings.isSoundEnabled())
            alertSound.playSample("air_raid", Settings.getMasterVolume())
        if (Settings.isNotificationEnabled())
            notifier.publishAlert(status === "R" ? qsTr("Red alert") : qsTr("Alert"),
                                  name, status === "R")
    }

    function highestLevel() {
        for (var i = 0; i < alertList.length; ++i)
            if (alertList[i].status === "R")
                return "red"
        for (var j = 0; j < alertList.length; ++j)
            if (alertList[j].status === "Y")
                return "yellow"
        for (var k = 0; k < alertList.length; ++k)
            if (alertList[k].status === "P")
                return "partial"
        return "none"
    }
}
