import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings

/*
 * RegionSelectPage - pick the oblasts to monitor.
 *
 * Uses the standard SailfishOS picker pattern: a SilicaListView of
 * checkable SilicaListItem (the theme draws its own checkmark), a
 * SearchField on top, Select all / Clear all in the pull-down. Toggling a
 * row saves immediately; the page re-reads the selection whenever it
 * becomes active, so coming back from the details page shows current state.
 */

Page {
    id: regionSelectPage
    allowedOrientations: defaultAllowedOrientations

    property var allRegions: API.getAllRegions()
    property var selectedRegions: Settings.loadSelectedRegions()
    property string filterText: ""

    // ------------------------------------------------------------ filtering
    // Matches the Ukrainian name, the English name, or the "NN: name" form,
    // so the user can search an oblast in either language.
    property var shownRegions: {
        var out = []
        var needle = filterText.toLowerCase()
        for (var i = 0; i < allRegions.length; ++i) {
            var r = allRegions[i]
            if (needle === ""
                    || r.name.toLowerCase().indexOf(needle) >= 0
                    || r.nameEn.toLowerCase().indexOf(needle) >= 0
                    || (r.uid + ": " + r.name).toLowerCase().indexOf(needle) >= 0)
                out.push(r)
        }
        return out
    }

    // ------------------------------------------------------------ UI
    SilicaListView {
        id: listView
        anchors.fill: parent
        model: shownRegions
        spacing: Theme.paddingSmall
        currentIndex: -1
        cacheBuffer: 400

        header: Column {
            width: listView.width

            PageHeader {
                title: qsTr("Regions")
                description: qsTr("%n selected", "", regionSelectPage.selectedRegions.length)
            }

            SearchField {
                id: searchField
                width: parent.width - Theme.horizontalPageMargin * 2
                x: Theme.horizontalPageMargin
                placeholderText: qsTr("Search (Ukrainian or English)")
                onTextChanged: regionSelectPage.filterText = text
            }
        }

        PullDownMenu {
            MenuItem {
                text: qsTr("Select all")
                onClicked: regionSelectPage.selectAll()
            }
            MenuItem {
                text: qsTr("Clear selection")
                onClicked: regionSelectPage.clearAll()
            }
        }

        delegate: SilicaListItem {
            width: listView.width
            height: Theme.itemSizeMedium
            checkable: true
            // A binding: re-evaluates when the selection changes, so the
            // checkmarks stay in sync while the page is open.
            checked: regionSelectPage.selectedRegions.indexOf(modelData.uid) >= 0
            text: modelData.name
            subtext: modelData.nameEn
            onClicked: regionSelectPage.toggle(modelData.uid)
        }

        ViewPlaceholder {
            enabled: listView.count === 0
            text: qsTr("No regions match")
            hintText: qsTr("Try another name, in Ukrainian or English")
        }

        VerticalScrollDecorator {}
    }

    // ------------------------------------------------------------ logic
    function toggle(uid) {
        var list = selectedRegions.slice()
        var idx = list.indexOf(uid)
        if (idx >= 0)
            list.splice(idx, 1)
        else
            list.push(uid)
        selectedRegions = list
    }

    function selectAll() {
        var list = []
        for (var i = 0; i < allRegions.length; ++i)
            list.push(allRegions[i].uid)
        selectedRegions = list
    }

    function clearAll() {
        selectedRegions = []
    }

    // Save on every change, and re-read when the page becomes active (it
    // stays on the stack; the details page can change the selection too).
    onSelectedRegionsChanged: Settings.saveSelectedRegions(selectedRegions)
    onStatusChanged: {
        if (status !== PageStatus.Active)
            return
        Settings.beginReload()
        selectedRegions = Settings.loadSelectedRegions()
        Settings.endReload()
    }
}
