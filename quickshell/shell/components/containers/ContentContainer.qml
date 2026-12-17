pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Rectangle {
  id: root

  color: "#cc000000"
  border.width: 1
  border.color: '#656565'

  property color borderColor: '#656565' // TODO change to config
  property int borderInsetX: 8
  property int borderInsetY: 6
  property int padding: 4

  readonly property Region blurRegion: Region {
    item: root
    radius: root.radius
  }

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea

  Rectangle {
    id: borderWrapper
    anchors.fill: parent
    anchors.leftMargin: root.borderInsetX
    anchors.rightMargin: root.borderInsetX
    anchors.topMargin: root.borderInsetY
    anchors.bottomMargin: root.borderInsetY

    color: "transparent"
    border.width: 1
    border.color: root.borderColor

    Item {
      id: contentArea
      anchors.fill: parent
      anchors.margins: borderWrapper.border.width + root.padding
    }
  }
}