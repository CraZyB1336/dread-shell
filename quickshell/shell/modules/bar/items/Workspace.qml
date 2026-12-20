pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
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


  implicitWidth: 24
  implicitHeight: 16

  color: isSelected ? root.calculatedColor : "transparent"
  border.width: 1
  border.color: root.calculatedColor

  IconImage {
    anchors.centerIn: parent
    visible: root.hasApps
    source: "file://home/crazyb/Projects/dread-shell/assets/icons/app.svg"
    implicitSize: 10
  }
}