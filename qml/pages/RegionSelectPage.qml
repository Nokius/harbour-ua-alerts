import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: regionSelectPage
    allowedOrientations: defaultAllowedOrientations

    // List of all Ukrainian oblasts
    property var oblasts: [
        { uid: "3", name: "Хмельницька область", nameEn: "Khmelnytskyi" },
        { uid: "4", name: "Вінницька область", nameEn: "Vinnytsia" },
        { uid: "5", name: "Рівненська область", nameEn: "Rivne" },
        { uid: "8", name: "Волинська область", nameEn: "Volyn" },
        { uid: "9", name: "Дніпропетровська область", nameEn: "Dnipropetrovsk" },
        { uid: "10", name: "Житомирська область", nameEn: "Zhytomyr" },
        { uid: "11", name: "Закарпатська область", nameEn: "Zakarpattia" },
        { uid: "12", name: "Запорізька область", nameEn: "Zaporizhzhia" },
        { uid: "13", name: "Івано-Франківська область", nameEn: "Ivano-Frankivsk" },
        { uid: "14", name: "Київська область", nameEn: "Kyiv Oblast" },
        { uid: "15", name: "Кіровоградська область", nameEn: "Kirovohrad" },
        { uid: "16", name: "Луганська область", nameEn: "Luhansk" },
        { uid: "17", name: "Миколаївська область", nameEn: "Mykolaiv" },
        { uid: "18", name: "Одеська область", nameEn: "Odesa" },
        { uid: "19", name: "Полтавська область", nameEn: "Poltava" },
        { uid: "20", name: "Сумська область", nameEn: "Sumy" },
        { uid: "21", name: "Тернопільська область", nameEn: "Ternopil" },
        { uid: "22", name: "Харківська область", nameEn: "Kharkiv" },
        { uid: "23", name: "Херсонська область", nameEn: "Kherson" },
        { uid: "24", name: "Черкаська область", nameEn: "Cherkasy" },
        { uid: "25", name: "Чернігівська область", nameEn: "Chernihiv" },
        { uid: "26", name: "Чернівецька область", nameEn: "Chernivtsi" },
        { uid: "27", name: "Львівська область", nameEn: "Lviv" },
        { uid: "28", name: "Донецька область", nameEn: "Donetsk" },
        { uid: "29", name: "АР Крим", nameEn: "Crimea" },
        { uid: "30", name: "м. Севастополь", nameEn: "Sevastopol" },
        { uid: "31", name: "м. Київ", nameEn: "Kyiv" }
    ]

    property var selectedUids: []  // Array of selected region UIDs

    PullDownMenu {
        MenuItem {
            text: qsTr("Select All")
            onClicked: selectAll()
        }
        MenuItem {
            text: qsTr("Deselect All")
            onClicked: deselectAll()
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        VerticalScrollDecorator {}

        Column {
            id: column
            width: parent.width

            PageHeader {
                title: qsTr("Select Regions")
                description: qsTr("Choose regions to monitor")
            }

            // Search field
            SearchBox {
                id: searchBox
                width: parent.width - Theme.paddingLarge * 2
                anchors.horizontalCenter: parent.horizontalCenter
                placeholderText: qsTr("Search regions...")
                onTextChanged: regionModel.invalidateFilter()
            }

            // Info label
            Label {
                width: parent.width
                padding: Theme.paddingLarge
                text: qsTr("%1 region(s) selected").arg(selectedUids.length)
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall
            }

            // Region list
            Repeater {
                id: regionRepeater
                model: SortFilterModel {
                    id: regionModel
                    model: oblasts
                    filters: [
                        ValueFilter {
                            roleName: "name"
                            pattern: searchBox.text
                            patternMatching: PatternMatching.Contains
                        }
                    ]
                }

                delegate: BackgroundItem {
                    id: regionDelegate
                    width: parent.width
                    height: regionColumn.height + Theme.paddingMedium * 2
                    highlighted: ListView.isCurrentItem
                    onClicked: toggleSelection(model.uid)

                    Column {
                        id: regionColumn
                        width: parent.width - Theme.paddingLarge * 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: Theme.paddingSmall

                        Row {
                            width: parent.width
                            spacing: Theme.paddingSmall

                            // Checkbox
                            Rectangle {
                                width: Theme.itemSizeSmall
                                height: Theme.itemSizeSmall
                                radius: Theme.paddingSmall / 2
                                color: selectedUids.indexOf(model.uid) >= 0 ? 
                                    Theme.highlightColor : "transparent"
                                border.color: Theme.highlightColor
                                border.width: 2

                                Label {
                                    anchors.centerIn: parent
                                    text: "✓"
                                    font.pixelSize: Theme.fontSizeSmall
                                    color: Theme.primaryColor
                                    visible: selectedUids.indexOf(model.uid) >= 0
                                }
                            }

                            // Region name
                            Label {
                                width: parent.width - Theme.itemSizeSmall - Theme.paddingSmall
                                text: model.name
                                font.pixelSize: Theme.fontSizeMedium
                                elide: Text.ElideRight
                            }
                        }

                        // English name
                        Label {
                            width: parent.width
                            text: model.nameEn
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        loadSelectedRegions()
    }

    function loadSelectedRegions() {
        // TODO: Load from settings
        // For now, start with empty selection
        selectedUids = []
    }

    function saveSelectedRegions() {
        // TODO: Save to settings
        console.log("Selected regions:", selectedUids)
    }

    function toggleSelection(uid) {
        var index = selectedUids.indexOf(uid)
        if (index >= 0) {
            selectedUids.splice(index, 1)
        } else {
            selectedUids.push(uid)
        }
        saveSelectedRegions()
    }

    function selectAll() {
        selectedUids = []
        for (var i = 0; i < oblasts.length; i++) {
            selectedUids.push(oblasts[i].uid)
        }
        saveSelectedRegions()
    }

    function deselectAll() {
        selectedUids = []
        saveSelectedRegions()
    }
}
