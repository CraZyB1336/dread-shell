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
  required property var iconPaths
  readonly property int workspaceId: index + 1
  property bool greyScaleIcons: false

  readonly property color calculatedColor: Qt.rgba(1.0, 1.0, 1.0, root.distance) // change color values to config
  readonly property bool iconsSurpassWidth: icons.implicitWidth > (root.implicitWidth);


  implicitWidth: 24
  implicitHeight: 16

  color: isSelected ? root.calculatedColor : "transparent"
  border.width: 1
  border.color: root.calculatedColor

  Row {
    id: icons
    spacing: -4
    visible: !root.iconsSurpassWidth

    anchors.centerIn: parent

    Repeater {
      model: root.iconPaths

      Item {
        id: imageWrapper

        required property int index
        required property string modelData
        implicitHeight: 10
        implicitWidth: 10

        opacity: 1 - (index * 2) / 10
        z: 100 - index

        IconImage {
          visible: !root.greyScaleIcons
          id: sourceIcon
          implicitSize: 10;
          source: imageWrapper.modelData
        }

        MultiEffect {
          visible: root.greyScaleIcons
          source: sourceIcon
          anchors.fill: sourceIcon
          saturation: -1.0
        }
      }
    }
  }

  StyledText {
    visible: root.iconsSurpassWidth
    anchors.centerIn: parent
    color: root.isSelected ? "#000000" : "#ffffff" // TODO change to config
    font.pixelSize: 10
    text: `+${root.iconPaths.length}`
  }
}