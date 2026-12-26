import QtQuick
import QtQuick.Controls
import Quickshell

Slider {
  id: root

  required from
  required to
  required value

  property int backgroundHeight: 12

  background: Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    implicitHeight: root.backgroundHeight
    height: implicitHeight
    color: "#1affffff"

    radius: implicitHeight
    border.width: 1
    border.color: root.activeFocus ? '#8e8e8e' : '#424242' // TODO change to config

    Behavior on border.color { ColorAnim {} }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      x: 1
      width: root.visualPosition * parent.width - 2
      height: parent.height - 2
      radius: root.focus ? 0 : height
      topLeftRadius: height
      bottomLeftRadius: height

      Behavior on radius { Anim {} }
    }
  }

  handle: Item {
    x: root.visualPosition * root.availableWidth - implicitWidth / 2
    anchors.verticalCenter: parent.verticalCenter
    implicitHeight: root.backgroundHeight
    implicitWidth: root.backgroundHeight

    Image {
      anchors.centerIn: parent
      source: Quickshell.iconPath("app")
      sourceSize: Qt.size(root.backgroundHeight * 2, root.backgroundHeight * 2)
      fillMode: Image.PreserveAspectFit
      width: root.backgroundHeight * 2
      height: root.backgroundHeight * 2
      smooth: true
      mipmap: true

      scale: root.focus ? 1 : 0
      visible: scale > 0

      Behavior on scale { Anim {} }
    }

  }

  FocusHoverHandler {
    item: root
  }
}