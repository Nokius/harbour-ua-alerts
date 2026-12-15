import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/API.js" as API
import "../js/SettingsManager.js" as Settings

Page {
    id: regionSelectPage
    allowedOrientations: defaultAllowedOrientations

    property var allRegions: API.getAllRegions()
    property var selectedRegions: Settings.loadSelectedRegions()
    property string filterText: ""

    // ------------------------------------------------------- filtered view
    property var shownRegions: {
        var out = []
        var needle = filterText.toLowerCase()
        for (var i = 0; i < allRegions.length; ++i) {
            var r = allRegions[i]
            if (needle === ""
                    || r.name.toLowerCase().indexOf(needle) >= 0
                    || r.nameEn.toLowerCase().indexOf(needle) >= 0) {
                out.push(r)
            }
        }
        return out
    }

    // ------------------------------------------------------- UI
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
                placeholderText: qsTr("Search regions")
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

        delegate: BackgroundItem {
            id: delegateItem
            width: listView.width
            height: Theme.itemSizeMedium

            property bool isSelected:
                regionSelectPage.selectedRegions.indexOf(modelData.uid) >= 0

            onClicked: regionSelectPage.toggle(modelData.uid)

            Rectangle {
                id: check
                anchors {
                    left: parent.left
                    leftMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                width: Theme.iconSizeSmall
                height: width
                radius: width / 2
                color: delegateItem.isSelected ? Theme.highlightColor : "transparent"
                border.color: Theme.highlightColor
                border.width: Theme.paddingExtraSmall / 2

                Label {
                    anchors.centerIn: parent
                    text: "✓"
                    visible: delegateItem.isSelected
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.primaryColor
                }
            }

            Column {
                anchors {
                    left: check.right
                    leftMargin: Theme.paddingMedium
                    right: parent.right
                    rightMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                spacing: Theme.paddingExtraSmall

                Label {
                    width: parent.width
                    text: modelData.name
                    font.pixelSize: Theme.fontSizeSmall
                    color: delegateItem.highlighted ? Theme.highlightColor
                                                    : Theme.primaryColor
                    truncationMode: TruncationMode.Elide
                }

                Label {
                    width: parent.width
                    text: modelData.nameEn
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.secondaryColor
                    truncationMode: TruncationMode.Elide
                }
            }
        }

        ViewPlaceholder {
            enabled: listView.count === 0
            text: qsTr("No regions match")
            hintText: qsTr("Try a different search term")
        }

        VerticalScrollDecorator {}
    }

    // ------------------------------------------------------- logic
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

    onSelectedRegionsChanged: Settings.saveSelectedRegions(selectedRegions)
}
