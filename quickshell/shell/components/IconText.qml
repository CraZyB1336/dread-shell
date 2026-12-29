import QtQuick
import Quickshell

import qs.components
import qs.config

Item {
  id: root
  property int padding: Tokens.layout.padBase
  property int implicitSize: Tokens.layout.iconXL
  property int fontSize: Tokens.layout.fontXS
  property string text: ""
  property string source: ""

  implicitWidth: implicitSize + padding * 2
  implicitHeight: implicitSize + padding * 2

  StyledIcon {
    id: icon
    anchors.centerIn: parent
    size: root.implicitSize
    source: Quickshell.iconPath(root.source)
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