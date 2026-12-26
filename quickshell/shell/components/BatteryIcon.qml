import QtQuick
import Quickshell

Item {
  id: root
  property real iconHeight: 48
  readonly property real iconWidth: iconHeight * 0.75
  property bool isSquareIcon: false
  property real percentage: 1

  implicitHeight: iconHeight
  implicitWidth: isSquareIcon ? iconHeight : iconWidth

  Image {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: root.iconHeight
    fillMode: Image.PreserveAspectFit
    source: Quickshell.iconPath("battery_cell")
    smooth: true
    mipmap: true
  }

  Item {
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    height: root.iconHeight * (6 + 36 * root.percentage) / 48
    clip: true

    Image {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottom: parent.bottom
      width: root.iconHeight
      smooth: true
      mipmap: true

      fillMode: Image.PreserveAspectFit
      source: Quickshell.iconPath("battery_percentage")
    }
  }
}