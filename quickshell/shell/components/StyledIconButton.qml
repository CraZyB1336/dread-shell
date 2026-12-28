pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

import qs.config

Rectangle {
  id: root

  property int paddingX: 8
  property int paddingY: 8

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias iconImage: icon
  property real iconSize: 20
  property string source: ""
  property bool disabled: false

  signal clicked()

  color: activeFocus ? Tokens.palette.focus : 'transparent'

  implicitHeight: iconSize + paddingY * 2
  implicitWidth: iconSize + paddingX * 2

  border.width: 1
  border.color: activeFocus ? Tokens.palette.borderFocus : Tokens.palette.border
  radius: 4

  opacity: disabled ? 0.5 : 1.0

  Keys.onReturnPressed: if (!disabled) clicked()
  Keys.onEnterPressed: if (!disabled) clicked()

  activeFocusOnTab: true

  Behavior on color { ColorAnim {} }
  Behavior on opacity { Anim {} }

  Item {
    id: contentArea
    anchors.fill: parent

    StyledIcon {
      id: icon
      anchors.centerIn: parent
      size: root.iconSize
      source: Quickshell.iconPath(root.source)
    }
  }

  FocusHoverHandler {
    item: root
  }

  TapHandler {
    enabled: !root.disabled
    onTapped: root.clicked()
  }
}