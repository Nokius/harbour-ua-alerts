import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings

/*
 * RegionSelectPage - pick the oblasts to monitor.
 *
 * Uses the standard SailfishOS picker pattern: a SilicaListView of
 * ListItem rows (a check indicator + the Ukrainian name with the English
 * name as the sub-line), a SearchField on top, and Select all / Clear all
 * in the pull-down. Toggling a row saves immediately; the page re-reads
 * the selection whenever it becomes active, so coming back from the
 * details page shows the current selection.
 */

Page {
    id: regionSelectPage
    allowedOrientations: defaultAllowedOrientations

    property var allRegions: API.getAllRegions()
    property var selectedRegions: Settings.loadSelectedRegions()
    property string filterText: ""

    // ------------------------------------------------------------ filtering
    // Matches the Ukrainian name, the English name, or the "NN: name" form,
    // so the user can search an oblast in either language. The logic lives in
    // a function (not block statements inside the binding) for parser safety.
    readonly property var shownRegions: filterRegions(filterText)

    function filterRegions(text) {
        var out = []
        var needle = text.toLowerCase()
        for (var i = 0; i < allRegions.length; ++i) {
            var r = allRegions[i]
            if (needle === "" ||
                r.name.toLowerCase().indexOf(needle) >= 0 ||
                r.nameEn.toLowerCase().indexOf(needle) >= 0 ||
                (r.uid + ": " + r.name).toLowerCase().indexOf(needle) >= 0)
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

        // A real Silica ListItem row (native SFOS look, press + highlight).
        // NOTE: Silica registers the type as `ListItem` (-> ViewItem); there
        // is no `SilicaListItem` - using one aborts the page load. The check
        // indicator and the two-language text are nested children: ListItem
        // has no built-in checkable/checked/text/subtext properties, and
        // assigning unknown properties aborts the page load. Nesting works
        // because ListItem (like BackgroundItem) takes its children in its
        // content slot and handles the click on itself.
        delegate: ListItem {
            id: delegateItem
            width: listView.width
            height: Theme.itemSizeMedium
            onClicked: regionSelectPage.toggle(modelData.uid)

            // True while this region is selected; drives the indicator and
            // re-evaluates whenever the selection changes.
            property bool isSelected:
                regionSelectPage.selectedRegions.indexOf(modelData.uid) >= 0

            Row {
                anchors { fill: parent; margins: Theme.paddingSmall }
                spacing: Theme.paddingMedium

                Rectangle {
                    id: check
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.iconSizeSmall
                    height: width
                    radius: width / 2
                    color: delegateItem.isSelected ? Theme.highlightColor : "transparent"
                    border.color: Theme.highlightColor
                    border.width: Theme.paddingExtraSmall / 2

                    Label {
                        anchors.centerIn: parent
                        text: "\u2713"
                        visible: delegateItem.isSelected
                        font.pixelSize: Theme.fontSizeSmall
                        color: Theme.primaryColor
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.paddingExtraSmall

                    Label {
                        width: delegateItem.width - Theme.paddingSmall * 2 - check.width - Theme.paddingMedium
                        text: modelData.name
                        font.pixelSize: Theme.fontSizeSmall
                        color: delegateItem.highlighted ? Theme.highlightColor : Theme.primaryColor
                        truncationMode: TruncationMode.Elide
                    }

                    Label {
                        width: delegateItem.width - Theme.paddingSmall * 2 - check.width - Theme.paddingMedium
                        text: modelData.nameEn
                        font.pixelSize: Theme.fontSizeExtraSmall
                        color: Theme.secondaryColor
                        truncationMode: TruncationMode.Elide
                    }
                }
            }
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
    onStatusChanged: resyncSelection()

    function resyncSelection() {
        if (status !== PageStatus.Active)
            return
        Settings.beginReload()
        selectedRegions = Settings.loadSelectedRegions()
        Settings.endReload()
    }
}
