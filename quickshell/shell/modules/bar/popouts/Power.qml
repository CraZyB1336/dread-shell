import QtQuick
import Quickshell.Widgets

import qs.components

Row {
  Column {

    IconImage {
      anchors.horizontalCenter: parent.horizontalCenter
      id: powerIcon
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/power.svg"
      implicitSize: 24
      mipmap: true
    }

    StyledText {
      anchors.horizontalCenter: parent.horizontalCenter
      horizontalAlignment: Text.AlignHCenter
      text: "SHUTDOWN"
      font.pixelSize: 12
      wrapMode: Text.Wrap
    }
  }
}