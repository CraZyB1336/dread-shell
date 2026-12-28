pragma ComponentBehavior: Bound

import QtQuick

import qs.config

Rectangle {
  id: root

  property int paddingX: 12
  property int paddingY: 8

  default property alias content: contentArea.data
  readonly property alias contentItem: contentArea
  property alias buttonText: styledText
  required property string text
  property bool disabled: false

  signal clicked()

  color: activeFocus ? Tokens.palette.focus : 'transparent'

  implicitHeight: buttonText.implicitHeight + paddingY * 2
  implicitWidth: buttonText.implicitWidth + paddingX * 2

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

    StyledText {
      anchors.centerIn: parent
      id: styledText
      font.pixelSize: 14
      text: root.text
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