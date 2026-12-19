pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Rectangle {
  id: root

  color: "#cc000000" // TODO change to config
  border.width: 1
  border.color: '#656565' // TODO change to config

  property int borderInsetX: 8
  property int borderInsetY: 6
  property int paddingX: 12
  property int paddingY: 12

  readonly property Region blurRegion: Region {
    item: root
    radius: root.radius
  }

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea

  Item {
    id: contentArea
    anchors.fill: parent
    anchors.leftMargin: root.paddingX
    anchors.rightMargin: root.paddingX
    anchors.topMargin: root.paddingY
    anchors.bottomMargin: root.paddingY
  }
}