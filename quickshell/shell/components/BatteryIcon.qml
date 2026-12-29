import QtQuick
import Quickshell

import qs.config

Item {
  id: root
  property real iconHeight: Tokens.layout.icon3XL
  readonly property real iconWidth: iconHeight * 0.75
  property bool isSquareIcon: false
  property real percentage: 1

  implicitHeight: iconHeight
  implicitWidth: isSquareIcon ? iconHeight : iconWidth

  StyledIcon {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    size: root.iconHeight
    widthBased: true
    source: Quickshell.iconPath("battery_cell")
  }

  Item {
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    height: root.iconHeight * (Tokens.layout.percentageTopAnchor + Tokens.layout.percentageBottomAnchor * root.percentage) / Tokens.layout.icon3XL
    clip: true

    StyledIcon {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      size: root.iconHeight
      source: Quickshell.iconPath("battery_percentage")
    }
  }
}