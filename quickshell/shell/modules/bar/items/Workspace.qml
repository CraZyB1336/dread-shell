pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.components
import qs.config

Rectangle {
  id: root

  required property int index
  required property bool isSelected
  required property real distance
  required property bool hasApps
  readonly property int workspaceId: index + 1
  property bool greyScaleIcons: false

  readonly property color calculatedColor: Qt.rgba(
    Tokens.palette.iconPrimary.r,
    Tokens.palette.iconPrimary.g,
    Tokens.palette.iconPrimary.b,
    root.distance
  )


  implicitWidth: Tokens.layout.workspaceSquareSize
  implicitHeight: Tokens.layout.workspaceSquareSize
  radius: Tokens.layout.radius2XS

  color: hasApps ? "transparent" : isSelected ? root.calculatedColor : "transparent"
  border.width: hasApps ? 0 : 1
  border.color: root.calculatedColor

  Behavior on color { ColorAnim {} }

  StyledIcon {
    anchors.centerIn: parent
    visible: root.hasApps
    source: Quickshell.iconPath("app")
    size: root.isSelected ? Tokens.layout.workspaceIconSizeFocus : Tokens.layout.workspaceIconSize
    opacity: root.distance

    Behavior on size { Anim {} }
  }
}
