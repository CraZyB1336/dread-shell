pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets

import qs.components

Rectangle {
  id: root

  required property int index
  required property bool isSelected
  required property real distance
  required property bool hasApps
  readonly property int workspaceId: index + 1
  property bool greyScaleIcons: false

  readonly property color calculatedColor: Qt.rgba(1.0, 1.0, 1.0, root.distance) // change color values to config


  implicitWidth: 8
  implicitHeight: 8
  radius: 8

  color: hasApps ? "transparent" : isSelected ? root.calculatedColor : "transparent"
  border.width: hasApps ? 0 : 1
  border.color: root.calculatedColor

  Behavior on color { ColorAnim {} }

  IconImage {
    anchors.centerIn: parent
    visible: root.hasApps
    source: Quickshell.iconPath("app")
    implicitSize: root.isSelected ? 20 : 16 // TODO change to config
    opacity: root.distance
    backer.smooth: true
    mipmap: true

    Behavior on implicitSize { Anim {} }
  }
}
