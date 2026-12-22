import QtQuick
import Quickshell.Widgets

import qs.components

Row {
  Item {
    implicitHeight: powerIcon.implicitHeight + 16 * 2
    implicitWidth: powerIcon.implicitWidth + 32 * 2

    IconImage {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.top: parent.top
      id: powerIcon
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/power.svg"
      implicitSize: 24
      mipmap: true

      StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 12
        text: "POWER OFF"
        font.pixelSize: 12
      }
    }
  }
   
  Item {
    implicitHeight: powerIcon.implicitHeight + 16 * 2
    implicitWidth: powerIcon.implicitWidth + 32 * 2

    IconImage {
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.top: parent.top
      id: rebootIcon
      source: "file://home/crazyb/Projects/dread-shell/assets/icons/reboot.svg"
      implicitSize: 24
      mipmap: true

      StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 12
        text: "REBOOT"
        font.pixelSize: 12
      }
    }
  }
}