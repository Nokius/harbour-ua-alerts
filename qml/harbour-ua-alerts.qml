import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import "pages"
import "js"

ApplicationWindow {
    id: appWindow
    initialPage: MainPage
    cover: CoverPage
    allowedOrientations: defaultAllowedOrientations

    // Configuration group for settings
    ConfigurationGroup {
        id: settings
        location: "/harbour/ua-alerts/"
        
        // Will be populated with default values
    }

    // Global properties
    property string apiToken: settings.apiToken || ""
    property var selectedRegions: settings.selectedRegions || []
    property bool soundEnabled: settings.soundEnabled !== undefined ? settings.soundEnabled : true
    property bool backgroundMonitoring: settings.backgroundMonitoring !== undefined ? settings.backgroundMonitoring : true
    property int pollingInterval: settings.pollingInterval || 60

    onApiTokenChanged: {
        if (apiToken) {
            console.log("API token configured")
        }
    }

    Component.onCompleted: {
        console.log("UA-Alert started")
        // Initialize settings if first launch
        if (!settings.apiToken) {
            console.log("First launch - API token not set")
        }
    }

    function refreshAlerts() {
        // Trigger alert refresh from MainPage
        var mainPage = pageStack.currentPage
        if (mainPage && mainPage.loadAlerts) {
            mainPage.loadAlerts()
        }
    }
}
