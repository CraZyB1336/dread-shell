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


  implicitWidth: 8
  implicitHeight: 8
  radius: 8

  color: hasApps ? "transparent" : isSelected ? root.calculatedColor : "transparent"
  border.width: hasApps ? 0 : 1
  border.color: root.calculatedColor

  IconImage {
    anchors.centerIn: parent
    visible: root.hasApps
    source: "file://home/crazyb/Projects/dread-shell/assets/icons/app.svg"
    implicitSize: root.isSelected ? 12 : 8
    opacity: root.distance // TODO change to config
  }
}