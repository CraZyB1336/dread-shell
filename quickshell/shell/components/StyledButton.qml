pragma ComponentBehavior: Bound

import QtQuick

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

  color: activeFocus ? '#1affffff' : 'transparent'

  implicitHeight: buttonText.implicitHeight + paddingY * 2
  implicitWidth: buttonText.implicitWidth + paddingX * 2

  border.width: 1
  border.color: activeFocus ? '#8e8e8e' : '#424242' // TODO change to config
  radius: 4

  opacity: disabled ? 0.5 : 1.0

  Keys.onReturnPressed: clicked()
  Keys.onEnterPressed: clicked()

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

  HoverHandler {
    id: hover
    onHoveredChanged: {
      if (hovered) root.forceActiveFocus(true);
      else root.focus = false;
    }
    cursorShape: Qt.PointingHandCursor
  }

  TapHandler {
    onTapped: root.clicked()
  }
}