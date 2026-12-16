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
    onSelectedRegionsChanged: resyncKnown()
    property var statusMap: ({})
    property var alertList: []
    // Id of the alert currently "known" per region (strongest alert).
    // An alert is notified once: when its id first appears; while the same
    // alert keeps being reported across polls, it stays silent.
    property var knownAlerts: ({})
    property var lastAlertIds: ({})
    property var lastSuppressed: ({})
    property bool hasKnownAlerts: false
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
                text: qsTr("About")
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
            MenuItem {
                text: qsTr("Settings")
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
            }
            MenuItem {
                text: qsTr("Regions")
                onClicked: pageStack.push(Qt.resolvedUrl("RegionSelectPage.qml"))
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
                                                { "regionUid": uid,
                                                  "alertStatus": mainPage.statusMap[uid] || "N" })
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
                                                  { "regionUid": modelData.uid,
                                                    "alertStatus": modelData.status })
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
        // The tone component was created with the values of that moment; the
        // user may have changed them on the settings pages since.
        alertSound.enabled = Settings.isSoundEnabled()
        alertSound.volume = Settings.getMasterVolume()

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

        try {
            API.getActiveAlertsDetailed(token, function (err, alerts) {
                mainPage.isLoading = false
                if (err) {
                    mainPage.lastError = err.message
                    return
                }
                mainPage.applyAlerts(alerts)
            })
        } catch (e) {
            // Never leave the spinner running if the call itself fails.
            mainPage.isLoading = false
            mainPage.lastError = qsTr("Could not contact the alert service")
        }
    }

    // Build per-oblast status from the detailed alerts. An alert belongs to
    // the oblast named in location_oblast, so this is keyed by UID and cannot
    // drift from the map the way the positional v2 string did.
    function applyAlerts(alerts) {
        var parsed = API.parseDetailedAlerts(alerts)
        var statuses = parsed.statusMap
        var ids = parsed.alertIds
        var suppressed = parsed.suppressed
        var allAlerts = parsed.alertList

        // The list, banner and cover show only the selected regions (the
        // map keeps showing all of Ukraine for context).
        var list = []
        for (var i = 0; i < allAlerts.length; ++i)
            if (regionSelected(allAlerts[i].uid))
                list.push(allAlerts[i])

        // On the very first refresh, adopt the alerts that are already
        // ongoing without notifying: they started before the app was opened
        // (this is what caused notifications for old timestamps).
        var firstLoad = !hasKnownAlerts

        var known = {}
        for (var r = 0; r < selectedRegions.length; ++r) {
            var rUid = selectedRegions[r]
            var st = statuses[rUid] || "N"
            // A region whose only alert just aged out (older than an hour)
            // still "knows" it (fresh: false) - it is running, just
            // untracked - so it can neither re-alarm nor falsely all-clear.
            var curId = (st !== "N") ? ids[rUid]
                     : (rUid in suppressed) ? suppressed[rUid] : undefined
            var curFresh = (st !== "N")
            if (!firstLoad) {
                var prev = (rUid in knownAlerts) ? knownAlerts[rUid] : undefined
                if (curFresh) {
                    // A fresh (within the last hour) alert that we have not
                    // alarmed for yet: sound + system notification, once.
                    if (!prev || prev.id !== curId)
                        notifyRegion(rUid, st)
                } else if (prev && prev.fresh === true &&
                           !(curId !== undefined && curId === prev.id)) {
                    // The fresh alert we alarmed for is no longer tracked.
                    // "All clear" - unless the very same alert is still
                    // running and merely aged out of the 1h window
                    // (curId === prev.id). Other old alerts are outside the
                    // tracking window and do not block the all-clear.
                    notifyRegion(rUid, "N")
                }
            }
            // Remember "alarmed for this id" across the fresh -> stale
            // transition, so the all-clear still fires when such an alert
            // finally disappears.
            var remembered = (prev && prev.fresh === true && prev.id === curId)
            known[rUid] = (curId !== undefined)
                          ? { id: curId, fresh: curFresh || remembered } : undefined
        }

        knownAlerts = known
        lastAlertIds = ids
        lastSuppressed = suppressed
        hasKnownAlerts = true

        statusMap = statuses
        alertList = list
        lastUpdated = new Date()

        // redraw the map
        map.alertStatus = statuses

        // publish state so the cover can show it
        summaryChanged(list.length, highestLevel(),
                       list.length > 0 ? list[0].name : "")
    }

    function regionSelected(uid) {
        // The parser keys regions by string ("14"), the selection stores
        // numbers - compare by string form in both directions.
        for (var i = 0; i < selectedRegions.length; ++i)
            if (selectedRegions[i] + "" === uid + "")
                return true
        return false
    }

    // Adopt the current state of newly selected regions as "known" without
    // notifying, so selecting a region with a long-running alert does not
    // sound the alarm for it.
    function resyncKnown() {
        var known = {}
        for (var r = 0; r < selectedRegions.length; ++r) {
            var rUid = selectedRegions[r]
            var prev = (rUid in knownAlerts) ? knownAlerts[rUid] : undefined
            if (prev === undefined) {
                var st = statusMap[rUid] || "N"
                if (st !== "N")
                    prev = { id: lastAlertIds[rUid], fresh: true }
                else if (lastSuppressed[rUid] !== undefined)
                    prev = { id: lastSuppressed[rUid], fresh: false }
            }
            known[rUid] = prev
        }
        knownAlerts = known
    }

    function notifyRegion(uid, status) {
        var name = API.getRegionName(uid)
        if (status === "N") {
            if (Settings.isNotificationEnabled()) {
                if (Settings.isVibrationEnabled())
                    Settings.vibrate(150)
                notifier.allClear(name)
            }
            return
        }
        if (Settings.isSoundEnabled())
            alertSound.playSample("air_raid", Settings.getMasterVolume())
        if (Settings.isNotificationEnabled() && Settings.isVibrationEnabled())
            Settings.vibrateAlert()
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
