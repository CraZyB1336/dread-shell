pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.config

Rectangle {
  id: root

  color: Tokens.palette.background

  property int paddingX: Tokens.layout.padXS
  property int paddingY: Tokens.layout.padXS

  readonly property Region blurRegion: Region {
    item: root
    radius: root.radius
    bottomLeftRadius: root.bottomLeftRadius
    bottomRightRadius: root.bottomRightRadius
    topLeftRadius: root.topLeftRadius
    topRightRadius: root.topRightRadius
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