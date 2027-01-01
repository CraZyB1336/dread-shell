import QtQuick
import QtQuick.Controls
import Quickshell

import qs.config

Slider {
  id: root

  required from
  required to
  required value

  property int backgroundHeight: Tokens.layout.sizeXS

  background: Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    implicitHeight: root.backgroundHeight
    height: implicitHeight
    color: Tokens.palette.focus

    radius: implicitHeight
    border.width: Tokens.layout.borderWidth
    border.color: hover.hovered ? Tokens.palette.borderHover : root.activeFocus ? Tokens.palette.borderFocus : Tokens.palette.border

    Behavior on border.color { ColorAnim {} }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      x: Tokens.layout.borderWidth
      width: root.visualPosition * parent.width - Tokens.layout.borderWidth * 2
      height: parent.height - Tokens.layout.borderWidth * 2
      radius: root.focus ? 0 : height
      topLeftRadius: height
      bottomLeftRadius: height
      color: Tokens.palette.textPrimary

      Behavior on radius { Anim {} }
    }
  }

  handle: Item {
    x: root.visualPosition * root.availableWidth - implicitWidth / 2
    anchors.verticalCenter: parent.verticalCenter
    implicitHeight: root.backgroundHeight
    implicitWidth: root.backgroundHeight

    StyledIcon {
      anchors.centerIn: parent
      source: Quickshell.iconPath("app")
      size: root.backgroundHeight * 2
      smooth: true
      mipmap: true

      scale: hover.hovered || root.focus ? 1 : 0
      visible: scale > 0

      Behavior on scale { Anim {} }
    }

  }

  HoverHandler {
    id: hover
    cursorShape: Qt.PointingHandCursor
    blocking: true
  }
}