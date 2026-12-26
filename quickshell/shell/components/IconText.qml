import QtQuick
import Quickshell

import qs.components

Item {
  id: root
  property real padding: 16
  property real implicitSize: 24
  property int fontSize: 12
  property string text: ""
  property string source: ""

  implicitWidth: implicitSize + padding * 2
  implicitHeight: implicitSize + padding * 2

  Image {
    id: icon
    anchors.centerIn: parent
    width: root.implicitSize
    fillMode: Image.PreserveAspectFit
    source: Quickshell.iconPath(root.source)
    smooth: true
    mipmap: true
  }

  Item {
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    implicitWidth: root.implicitSize + root.padding * 4

    StyledText {
      id: iconText
      anchors.left: parent.left
      anchors.right: parent.right
      text: root.text
      font.pixelSize: root.fontSize
      horizontalAlignment: Text.AlignHCenter
      elide: Text.ElideRight
    }
  }
}