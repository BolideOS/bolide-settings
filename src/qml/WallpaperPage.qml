/*
 * Copyright (C) 2022 - Timo Könnecke <github.com/eLtMosen>
 *               2022 - Darrel Griët <dgriet@gmail.com>
 *               2015 - Florent Revest <revestflo@gmail.com>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.9
import QtGraphicalEffects 1.0
import Qt.labs.folderlistmodel 2.1
import Nemo.Configuration 1.0
import org.asteroid.controls 1.0
import org.asteroid.utils 1.0
import org.bolide.theme 1.0
import "Wallpaper.js" as Wallpaper


Item {

    property string assetPath: Wallpaper.asteroidRoot
    readonly property var solidChoices: [
        {name: qsTr("Black"), color: "#000000"},
        {name: qsTr("Midnight"), color: "#08101F"},
        {name: qsTr("Navy"), color: "#10284A"},
        {name: qsTr("Forest"), color: "#12382B"},
        {name: qsTr("Plum"), color: "#331933"},
        {name: qsTr("Charcoal"), color: "#252525"}
    ]

    function selectSolid(color) {
        wallpaperSource.value = Wallpaper.solidSource(color)
    }

    ConfigurationValue {
        id: wallpaperSource
        objectName: "wallpaperSource"

        key: "/desktop/bolide/background-filename"
        defaultValue: Wallpaper.defaultSource(assetPath)
    }

    FolderListModel {
        id: qmlWallpapersModel

        folder: assetPath + "full"
        nameFilters: ["*.qml"]
    }

    GridView {
        id: grid

        cellWidth: Dims.w(50)
        cellHeight: Dims.h(40)
        anchors.fill: parent
        visible: true

        model: FolderListModel {
            id: folderModel

            folder: assetPath + "full"
            nameFilters: ["*.jpg", "*.png", "*.svg"]
            onCountChanged: {
                var i = 0
                while (i < folderModel.count){
                    var fileName = folderModel.get(i, "fileName")
                    var fileBaseName = folderModel.get(i, "fileBaseName")
                    if(wallpaperSource.value === folderModel.folder + "/" + fileName |
                       wallpaperSource.value === folderModel.folder + "/" + fileBaseName + ".qml") {
                        grid.positionViewAtIndex(i, GridView.Center)
                    }
                    i = i + 1
                }
            }
        }

        footer: Component {
            Item {
                width: grid.width
                height: solidColumn.implicitHeight + Dims.h(8)

                Column {
                    id: solidColumn
                    width: parent.width
                    anchors.top: parent.top
                    spacing: Dims.h(2)

                    Label {
                        width: parent.width
                        text: qsTr("Solid colors")
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: Dims.l(5)
                        font.family: "Roboto Condensed"
                    }

                    Flow {
                        id: solidPalette
                        objectName: "solidWallpaperChoices"
                        width: parent.width
                        spacing: Dims.w(2)

                        Repeater {
                            model: solidChoices
                            delegate: Item {
                                width: (solidPalette.width - 2 * solidPalette.spacing) / 3
                                height: Dims.h(28)

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: selectSolid(modelData.color)
                                }

                                Rectangle {
                                    id: solidSwatch
                                    width: Dims.w(34)
                                    height: width
                                    radius: width / 2
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    color: modelData.color
                                    border.width:
                                        wallpaperSource.value
                                            === Wallpaper.solidSource(modelData.color)
                                        ? 3 : 1
                                    border.color:
                                        wallpaperSource.value
                                            === Wallpaper.solidSource(modelData.color)
                                        ? "#FFFFFF" : "#80FFFFFF"
                                }

                                Label {
                                    anchors {
                                        top: solidSwatch.bottom
                                        topMargin: Dims.h(1)
                                        horizontalCenter: parent.horizontalCenter
                                    }
                                    width: parent.width
                                    text: modelData.name
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.Wrap
                                    font.pixelSize: Dims.l(3.5)
                                    font.family: "Roboto Condensed"
                                }
                            }
                        }
                    }
                }
            }
        }

        delegate: Component {
            id: fileDelegate

            Item {
                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    color: "transparent"
                    border.color: Theme.menuBorderColor
                    border.width: 1
                    radius: 2

                    Image {
                        id: img

                        anchors.fill: parent
                        anchors.margins: 1
                        fillMode: Image.PreserveAspectCrop
                    // If a pre-scaled thumbnail file exists, use that.
                    source: FileInfo.exists((assetPath + Dims.w(50) + "/" + fileName).slice(7)) ?
                                assetPath + Dims.w(50) + "/" + fileName :
                                // Else use the full resolution wallpaper with negative impact on performance, as failsafe.
                                folderModel.folder + "/" + fileName
                    asynchronous: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if(qmlWallpapersModel.indexOf(folderModel.folder + "/" + fileBaseName + ".qml") !== -1)
                            wallpaperSource.value = folderModel.folder + "/" + fileBaseName + ".qml"
                        else
                            wallpaperSource.value = folderModel.folder + "/" + fileName
                    }
                }

                Rectangle {
                    id: highlightSelection

                    property bool notSelected: wallpaperSource.value !== folderModel.folder + "/" + fileName &
                                               wallpaperSource.value !== folderModel.folder + "/" + fileBaseName + ".qml"

                    anchors.fill: img
                    color: "#30000000"
                    visible: opacity
                    opacity: notSelected ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 100 } }
                }

                Icon {
                    name: "ios-checkmark-circle"
                    anchors {
                        bottom: parent.bottom
                        bottomMargin: parent.height * 0.05
                        horizontalCenter: parent.horizontalCenter
                        horizontalCenterOffset: index % 2 ?
                                                    -parent.height * 0.4 :
                                                    parent.height * 0.38
                    }
                    height: width
                    width: parent.width * 0.3
                    visible: wallpaperSource.value === folderModel.folder + "/" + fileName |
                             wallpaperSource.value === folderModel.folder + "/" + fileBaseName + ".qml"

                    layer.enabled: visible
                    layer.effect: DropShadow {
                        transparentBorder: true
                        horizontalOffset: 2
                        verticalOffset: 2
                        radius: 8.0
                        samples: 17
                        color: "#88000000"
                    }
                }

            }
        }
    }

    Label {
        anchors.centerIn: parent
        visible: folderModel.status === FolderListModel.Ready && folderModel.count === 0
        text: qsTr("Choose a solid color below")
        font.pixelSize: Dims.l(5)
        font.family: "Roboto Condensed"
        opacity: 0.5
        horizontalAlignment: Text.AlignHCenter
    }
}