pragma ComponentBehavior: Bound

import QtQuick

import qs.config

Rectangle {
  id: root

  property int paddingX: Tokens.layout.padXS
  property int paddingY: Tokens.layout.pad2XS

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias buttonText: styledText
  required property string text
  property bool disabled: false

  signal clicked()

  color: activeFocus ? Tokens.palette.focus : 'transparent'

  implicitHeight: buttonText.implicitHeight + paddingY * 2
  implicitWidth: buttonText.implicitWidth + paddingX * 2

  border.width: Tokens.layout.borderWidth
  border.color: activeFocus ? Tokens.palette.borderFocus : Tokens.palette.border
  radius: Tokens.layout.radius3XS

  opacity: disabled ? Tokens.palette.disabledPercentage : hover.hovered ? Tokens.palette.hoverPercentage : 1.0

  Keys.onReturnPressed: if (!disabled) clicked()
  Keys.onEnterPressed: if (!disabled) clicked()

  activeFocusOnTab: true

  Behavior on color { ColorAnim {} }
  Behavior on opacity { Anim {} }

  Item {
    id: contentArea
    anchors.fill: parent

    StyledText {
      anchors.centerIn: parent
      id: styledText
      font.pixelSize: Tokens.layout.fontSM
      text: root.text
    }
  }

  HoverHandler {
    id: hover
    cursorShape: Qt.PointingHandCursor
    blocking: true
  }

  TapHandler {
    enabled: !root.disabled
    onTapped: root.clicked()
  }
}