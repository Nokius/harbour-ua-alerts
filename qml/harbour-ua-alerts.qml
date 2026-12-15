import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import "pages"
import "cover"
import "js/SettingsManager.js" as Settings

ApplicationWindow {
    id: appWindow

    initialPage: Component {
        MainPage {
            onSummaryChanged: {
                appWindow.alertCount = count
                appWindow.highestLevel = level
                appWindow.topRegionName = region
            }
        }
    }

    // Data published to the cover
    property int alertCount: 0
    property string highestLevel: "none"
    property string topRegionName: ""

    // Single settings store, shared with SettingsManager.js.
    // ConfigurationGroup (MDConfGroup) exposes `path`, not `location`, and
    // appends the trailing '/' itself, so the path must not end with one.
    ConfigurationGroup {
        id: config
        path: "/harbour/ua-alerts"
        synchronous: true
        Component.onCompleted: Settings.setConfig(config)
    }

    cover: Component {
        CoverPage {
            alertCount: appWindow.alertCount
            highestLevel: appWindow.highestLevel
            regionName: appWindow.topRegionName
            onRefreshRequested: appWindow.refreshAlerts()
        }
    }

    Component.onCompleted: {
        Settings.setConfig(config)
        console.log("harbour-ua-alerts started")
    }

    // Called by the cover action; forwards to the current page.
    function refreshAlerts() {
        var page = pageStack.currentPage
        if (page && page.refresh)
            page.refresh()
    }
}
