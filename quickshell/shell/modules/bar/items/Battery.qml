import QtQuick
import Quickshell.Services.UPower

// TODO: add not laptop battery state.
ItemWrapper {
  id: root

  Rectangle {
    implicitWidth: 12
    implicitHeight: 16
    color: "transparent"
    border.width: 1
    border.color: "#ffffff" // TODO change to config

    Rectangle {
      implicitWidth: 6
      implicitHeight: 2
      anchors.bottom: parent.top
      anchors.horizontalCenter: parent.horizontalCenter
    }

    Rectangle {
      anchors.bottom: parent.bottom
      implicitWidth: parent.implicitWidth
      implicitHeight: parent.implicitHeight * UPower.displayDevice.percentage
    }
  }
}