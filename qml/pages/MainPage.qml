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
    // When this page was created; the boundary between alerts that were
    // already running when the app was opened (adopted silently) and ones
    // that started while it was open (notify on the first fetch).
    property var appOpened: new Date()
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
                // Only meaningful with a token; otherwise the "token needed"
                // placeholder owns the screen (also hides a stale error from
                // before the token was cleared).
                enabled: mainPage.hasToken && mainPage.lastError !== ""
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
            // The dedicated "API token needed" placeholder explains this
            // state; setting lastError as well would make the "Could not
            // update" placeholder show up next to it at the same time.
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

        // First poll: alerts that were already running when the app was
        // opened are adopted without notifying (this is what caused
        // notifications for old timestamps); alerts that started after the
        // app opened are new and must notify on the very first fetch.
        var firstLoad = !hasKnownAlerts
        var startedAt = {}
        for (var i = 0; i < allAlerts.length; ++i)
            startedAt[allAlerts[i].uid] = allAlerts[i].startedAt

        var known = {}
        for (var r = 0; r < selectedRegions.length; ++r) {
            var rUid = selectedRegions[r]
            var st = statuses[rUid] || "N"
            // A region whose only alert just aged out (older than an hour)
            // still "knows" it - it is running, just outside the tracking
            // window - so it can neither re-alarm nor falsely all-clear.
            var curId = (st !== "N") ? ids[rUid]
                     : (rUid in suppressed) ? suppressed[rUid] : undefined
            var curFresh = (st !== "N")
            var prev = (rUid in knownAlerts) ? knownAlerts[rUid] : undefined
            // The `fresh` flag stored per region means "we sounded an alarm
            // for this alert's id and its all-clear has not gone out yet".
            // Only the act of notifying earns it: alerts adopted on the
            // first poll or on region selection were never alarmed for, so
            // they must not produce an all-clear later.
            if (curFresh) {
                if (firstLoad) {
                    var t0 = (rUid in startedAt && startedAt[rUid])
                             ? new Date(startedAt[rUid]).getTime() : NaN
                    if (!isNaN(t0) && t0 >= appOpened.getTime()) {
                        // Started while the app was open: notify now.
                        notifyRegion(rUid, st)
                        known[rUid] = { id: curId, fresh: true }
                    } else {
                        // Running before we opened (or unparseable time -
                        // fail toward silence, never a false all-clear).
                        known[rUid] = { id: curId, fresh: false }
                    }
                } else if (!prev || prev.id !== curId) {
                    notifyRegion(rUid, st)
                    known[rUid] = { id: curId, fresh: true }
                } else {
                    // Same alert, still running: keep whatever state we had
                    // (alarmed or adopted-silent) so the all-clear decision
                    // stays correct across polls.
                    known[rUid] = { id: curId, fresh: prev.fresh === true }
                }
            } else {
                if (prev && prev.fresh === true &&
                    !(curId !== undefined && curId === prev.id)) {
                    // The alert we alarmed for is no longer tracked. "All
                    // clear" - unless the very same alert is still running
                    // and merely aged out of the 1h window (curId ===
                    // prev.id), which must not be announced as cleared.
                    notifyRegion(rUid, "N")
                }
                // No fresh alert right now: remember any stale one as
                // "not alarmed for", or forget the region entirely.
                known[rUid] = (curId !== undefined)
                              ? { id: curId, fresh: false } : undefined
            }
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
    // notifying, so selecting a region with a running alert neither sounds
    // the alarm for it nor emits a later all-clear for it (fresh: false).
    // Previously alarmed-for alerts keep their state, so their all-clear is
    // still due.
    function resyncKnown() {
        var known = {}
        for (var r = 0; r < selectedRegions.length; ++r) {
            var rUid = selectedRegions[r]
            var prev = (rUid in knownAlerts) ? knownAlerts[rUid] : undefined
            if (prev === undefined) {
                var st = statusMap[rUid] || "N"
                if (st !== "N")
                    prev = { id: lastAlertIds[rUid], fresh: false }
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
            alertSound.playSample("alert", Settings.getMasterVolume())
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
