import QtQuick
import Quickshell.Services.UPower

// TODO: add not laptop battery state, and isPowering state
ItemWrapper {
  id: root
  popout: "battery"

  Rectangle {
    implicitWidth: 12
    implicitHeight: 16
    radius: 4
    color: "transparent"
    border.width: 1
    border.color: "#ffffff" // TODO change to config
    antialiasing: true
    smooth: true

    Rectangle {
      implicitWidth: 6
      implicitHeight: 1
      anchors.bottom: parent.top
      anchors.horizontalCenter: parent.horizontalCenter
    }

    Rectangle {
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 2
      anchors.horizontalCenter: parent.horizontalCenter
      implicitWidth: parent.implicitWidth - 4
      implicitHeight: (parent.implicitHeight - 4) * UPower.displayDevice.percentage
      radius: 2
      antialiasing: true
      smooth: true
    }
  }
}